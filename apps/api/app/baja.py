"""Baja voluntaria de una cuenta (especificación 011; PRD §8.4 y §11).

Decisiones en specs/011-baja-cuenta/research.md (D3 a D5 y D8).

`dar_de_baja` borra físicamente la cuenta y todo lo asociado:

1. Lee las claves de las fotos de sus ofertas y confirma: ninguna transacción
   queda abierta mientras se llama a R2 (igual que la purga, 009).
2. Borra esas fotos. Si el almacén falla, la baja sigue: la foto queda sin
   oferta y el barrido de huérfanas de la purga la borra al cumplir 24 h desde
   su subida (009, D5), la misma cota que la de una oferta vencida.
3. Borra las ofertas y la cuenta en una transacción. `reporte`,
   `confirmacion` y `evento_emisor` caen por `on delete cascade`;
   `oferta.revisado_por` de lo que revisó como moderadora queda en nulo (0001).
4. Si en el paso 3 aparecieron ofertas publicadas entre medio, intenta borrar
   también sus fotos.

El log lleva solo conteos: ni el id, ni el correo, ni nada que identifique la
cuenta (constitución II).
"""

import json
import logging
from dataclasses import asdict, dataclass
from uuid import UUID

import psycopg

from app.fotos import Almacen

logger = logging.getLogger("radarofertas.baja")


@dataclass
class Resultado:
    ofertas: int = 0
    fotos_fallidas: int = 0


def dar_de_baja(
    conn: psycopg.Connection, almacen: Almacen, cuenta_id: UUID
) -> Resultado | None:
    """Borra la cuenta y lo asociado. None si la cuenta ya no existía."""
    claves = [
        fila["imagen_key"]
        for fila in conn.execute(
            "select imagen_key from oferta where user_id = %s", (cuenta_id,)
        )
    ]
    conn.commit()  # sin transacción abierta mientras se llama a R2

    fallidas = _borrar(almacen, claves)

    borradas = [
        fila["imagen_key"]
        for fila in conn.execute(
            "delete from oferta where user_id = %s returning imagen_key",
            (cuenta_id,),
        )
    ]
    cuenta = conn.execute(
        "delete from usuario where id = %s returning id", (cuenta_id,)
    ).fetchone()
    conn.commit()
    if cuenta is None:
        # Otra solicitud la borró primero. No se borró ninguna oferta suya
        # ahora: si la hubiera, la otra transacción la habría borrado antes.
        return None

    # Ofertas publicadas entre la lectura y el borrado (research D3).
    leidas = set(claves)
    nuevas = [clave for clave in borradas if clave not in leidas]
    fallidas |= _borrar(almacen, nuevas)

    resultado = Resultado(ofertas=len(borradas), fotos_fallidas=len(fallidas))
    registro = logger.error if resultado.fotos_fallidas else logger.info
    registro(json.dumps({"evento": "baja_cuenta", **asdict(resultado)}))
    return resultado


def _borrar(almacen: Almacen, claves: list[str]) -> set[str]:
    """Borra las fotos; si el almacén entero falla, todas cuentan como fallidas."""
    if not claves:
        return set()
    try:
        return almacen.borrar_varias(claves)
    except Exception as error:  # R2 caído, credenciales, red
        logger.error(
            json.dumps(
                {"evento": "baja_cuenta_fotos_error", "tipo": type(error).__name__}
            )
        )
        return set(claves)
