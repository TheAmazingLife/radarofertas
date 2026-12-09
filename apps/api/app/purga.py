"""Purga de ofertas vencidas y de eventos antiguos (RF-10, especificación 009).

Decisiones en specs/009-purga-respaldo/research.md (D2 a D5, D8 y D11).

Cada ejecución:

1. Lee hasta `lote` ofertas vencidas, en cualquier estado (P-3): `expires_at`
   pasado o 24 h desde la creación, lo que ocurra primero (constitución IV).
2. Borra sus fotos en un lote. Si R2 falla, esas ofertas quedan en la base y
   la siguiente ejecución lo reintenta: la fila es la cola de reintentos (D3).
3. Borra las filas cuya foto se borró; `reporte` y `confirmacion` caen por
   `on delete cascade`. Borra los `evento_emisor` de más de 90 días (P-14).
4. Barre las fotos huérfanas: más de 24 h en el almacén y sin oferta (D5).
5. Calcula cuántas vencidas quedan y si alguna lleva más de 40 min vencida:
   eso es la alerta (D8), antes de llegar a las 25 h.

Ninguna transacción queda abierta mientras se llama a R2: se confirma después
de cada lectura, para no retener la conexión del pooler.

Es idempotente: borrar una foto que no existe no falla y borrar filas ya
borradas no hace nada (FR-004). El log solo lleva conteos (FR-014).
"""

import json
import logging
from dataclasses import asdict, dataclass
from datetime import datetime, timedelta, timezone

import psycopg

from app.fotos import Almacen

logger = logging.getLogger("radarofertas.purga")

# Ofertas por llamada (research D4). Valor propuesto, no medido.
LOTE = 500

# Atraso desde el vencimiento que levanta la alerta (research D8). Con 40 min,
# una oferta creada hace 24 h 40 min todavía está a 20 min de las 25 h.
ATRASO_ALERTA = "40 minutes"

# Vencida: lo que ocurra primero entre `expires_at` y 24 h desde la creación.
# No se filtra por `estado`: entran pendiente, aprobada, rechazada y oculta.
VENCIDA = (
    "(o.expires_at <= now() or o.created_at <= now() - interval '24 hours')"
)


@dataclass
class Resultado:
    ofertas: int = 0
    fotos: int = 0
    fotos_fallidas: int = 0
    huerfanas: int = 0
    eventos: int = 0
    quedan: int = 0
    alerta: bool = False
    huerfanas_error: bool = False


def purgar(conn: psycopg.Connection, almacen: Almacen, lote: int = LOTE) -> Resultado:
    resultado = Resultado()

    vencidas = conn.execute(
        f"select o.id, o.imagen_key from oferta o where {VENCIDA} "
        "order by o.created_at limit %s",
        (lote,),
    ).fetchall()
    conn.commit()  # sin transacción abierta mientras se llama a R2
    claves = [fila["imagen_key"] for fila in vencidas]

    fallidas = _borrar(almacen, claves)
    borrables = [fila["id"] for fila in vencidas if fila["imagen_key"] not in fallidas]
    resultado.fotos = len(borrables)
    resultado.fotos_fallidas = len(vencidas) - len(borrables)

    if borrables:
        resultado.ofertas = conn.execute(
            "delete from oferta where id = any(%s)", (borrables,)
        ).rowcount
    resultado.eventos = conn.execute(
        "delete from evento_emisor where created_at < now() - interval '90 days'"
    ).rowcount
    conn.commit()

    resultado.huerfanas, resultado.huerfanas_error = _barrer_huerfanas(conn, almacen)

    resumen = conn.execute(
        "select count(*) as quedan, count(*) filter (where "
        "least(o.expires_at, o.created_at + interval '24 hours') "
        "< now() - %s::interval) as atrasadas "
        f"from oferta o where {VENCIDA}",
        (ATRASO_ALERTA,),
    ).fetchone()
    conn.commit()
    resultado.quedan = resumen["quedan"]
    resultado.alerta = resumen["atrasadas"] > 0

    registro = logger.error if resultado.alerta else logger.info
    registro(json.dumps({"evento": "purga", **asdict(resultado)}))
    return resultado


def _borrar(almacen: Almacen, claves: list[str]) -> set[str]:
    """Borra las fotos; si el almacén entero falla, todas cuentan como fallidas."""
    if not claves:
        return set()
    try:
        return almacen.borrar_varias(claves)
    except Exception as error:  # R2 caído, credenciales, red
        logger.error(
            json.dumps({"evento": "purga_fotos_error", "tipo": type(error).__name__})
        )
        return set(claves)


def _barrer_huerfanas(conn: psycopg.Connection, almacen: Almacen) -> tuple[int, bool]:
    """Devuelve cuántas huérfanas borró y si el barrido falló."""
    try:
        limite = datetime.now(timezone.utc) - timedelta(hours=24)
        candidatas = almacen.anteriores_a(limite)
        if not candidatas:
            return 0, False
        con_oferta = {
            fila["imagen_key"]
            for fila in conn.execute(
                "select imagen_key from oferta where imagen_key = any(%s)",
                (candidatas,),
            )
        }
        conn.commit()
        huerfanas = [clave for clave in candidatas if clave not in con_oferta]
        if not huerfanas:
            return 0, False
        fallidas = almacen.borrar_varias(huerfanas)
        return len(huerfanas) - len(fallidas), bool(fallidas)
    except Exception as error:
        logger.error(
            json.dumps(
                {"evento": "purga_huerfanas_error", "tipo": type(error).__name__}
            )
        )
        return 0, True
