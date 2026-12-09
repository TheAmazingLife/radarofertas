"""Control por cuenta: límite de publicaciones y advertencias (RF-11, RF-13).

Especificación 008 (specs/008-reportes-control-cuenta). Decisiones en
research.md: D6 (límite), D7 (suspensión como evento) y D8 (advertencias).

Todo se apoya en `evento_emisor`, que guarda el evento y no el contenido
(PRD §8). Las ventanas son deslizantes sobre marcas de tiempo: no dependen de
la zona horaria ni se reinician a medianoche (PRD §13.4, §13.5).

Las decisiones que cuentan eventos se toman con la fila de la cuenta bloqueada
(`bloquear_cuenta`), para que dos solicitudes simultáneas no vean el mismo
conteo y se salten el tope. Los eventos se insertan con `clock_timestamp()`:
dos eventos de la misma cuenta en una transacción no chocan con la PK
(`user_id`, `created_at`).
"""

from datetime import datetime
from typing import Any
from uuid import UUID

import psycopg

# RF-11; RB-6; RNF-S-2; PRD §13.4.
LIMITE_PUBLICACIONES = 3
VENTANA_PUBLICACIONES = "10 minutes"

# RF-9; RB-2.
REPORTES_PARA_OCULTAR = 3

# RF-13; RB-7; PRD §13.5 (P-12 y P-13).
ADVERTENCIAS_PARA_AVISAR = 2
ADVERTENCIAS_PARA_SUSPENDER = 3
VENTANA_ADVERTENCIAS = "24 hours"
DURACION_SUSPENSION = "7 days"

# Estado efectivo de una cuenta (research D7): suspendida si lo está a mano
# (`usuario.estado`) o si tiene una suspensión de los últimos 7 días. Esta
# última se levanta sola: no hay tarea que la quite.
ESTADO_EFECTIVO = """
    select u.id, u.rol,
           case when u.estado = 'suspendido' or s.ultima is not null
                then 'suspendido' else 'activo' end as estado,
           s.ultima + %(duracion)s::interval as suspendida_hasta
    from usuario u
    left join lateral (
        select max(e.created_at) as ultima
        from evento_emisor e
        where e.user_id = u.id
          and e.tipo = 'suspension'
          and e.created_at > now() - %(duracion)s::interval
    ) s on true
    where u.id = %(id)s
"""


def estado_efectivo(conn: psycopg.Connection, cuenta_id: UUID) -> dict | None:
    """`id`, `rol`, `estado` efectivo y `suspendida_hasta` (o None)."""
    return conn.execute(
        ESTADO_EFECTIVO, {"id": cuenta_id, "duracion": DURACION_SUSPENSION}
    ).fetchone()


def bloquear_cuenta(conn: psycopg.Connection, cuenta_id: UUID) -> None:
    """Serializa las decisiones sobre una cuenta hasta el fin de la transacción.

    `for no key update` y no `for update`: no choca con el `for key share` que
    toma la revisión de la FK `oferta.user_id` al escribir una oferta de esa
    cuenta. Con `for update` dos reportes concurrentes se interbloqueaban
    (research D3).
    """
    conn.execute(
        "select 1 from usuario where id = %s for no key update", (cuenta_id,)
    )


def _registrar(conn: psycopg.Connection, cuenta_id: UUID, tipo: str) -> datetime:
    return conn.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, clock_timestamp(), %s) returning created_at",
        (cuenta_id, tipo),
    ).fetchone()["created_at"]


# --- RF-11 -------------------------------------------------------------------


def espera_para_publicar(conn: psycopg.Connection, cuenta_id: UUID) -> int | None:
    """Segundos que faltan para poder publicar, o None si puede publicar ya.

    Con 3 publicaciones en la ventana, la tercera más reciente es la que sale
    primero de ella; cuando sale, quedan 2 y se puede publicar.
    """
    fila = conn.execute(
        "select ceil(extract(epoch from "
        "created_at + %(ventana)s::interval - now()))::int as espera "
        "from evento_emisor "
        "where user_id = %(id)s and tipo = 'publicacion' "
        "  and created_at > now() - %(ventana)s::interval "
        "order by created_at desc offset %(desde)s limit 1",
        {
            "id": cuenta_id,
            "ventana": VENTANA_PUBLICACIONES,
            "desde": LIMITE_PUBLICACIONES - 1,
        },
    ).fetchone()
    if fila is None:
        return None
    return max(1, fila["espera"])


def registrar_publicacion(conn: psycopg.Connection, cuenta_id: UUID) -> None:
    _registrar(conn, cuenta_id, "publicacion")


def mensaje_limite(espera_segundos: int) -> str:
    minutos = max(1, -(-espera_segundos // 60))  # hacia arriba
    unidad = "minuto" if minutos == 1 else "minutos"
    return (
        f"Llegaste al límite de {LIMITE_PUBLICACIONES} publicaciones en 10 "
        f"minutos. Podrás publicar de nuevo en {minutos} {unidad}."
    )


# --- RF-13 -------------------------------------------------------------------


def advertencias_recientes(conn: psycopg.Connection, cuenta_id: UUID) -> int:
    return conn.execute(
        "select count(*) as n from evento_emisor "
        "where user_id = %s and tipo = 'advertencia' "
        "  and created_at > now() - %s::interval",
        (cuenta_id, VENTANA_ADVERTENCIAS),
    ).fetchone()["n"]


def suspender(conn: psycopg.Connection, cuenta_id: UUID) -> datetime:
    """Suspende la capacidad de publicar por 7 días desde ahora (P-13)."""
    bloquear_cuenta(conn, cuenta_id)
    _registrar(conn, cuenta_id, "suspension")
    return estado_efectivo(conn, cuenta_id)["suspendida_hasta"]


def registrar_advertencia(conn: psycopg.Connection, cuenta_id: UUID) -> bool:
    """Suma una advertencia; con la tercera en 24 h, suspende. True si suspendió.

    Con la cuenta bloqueada, la tercera advertencia siempre ve las dos
    anteriores aunque lleguen por ofertas distintas al mismo tiempo.
    """
    bloquear_cuenta(conn, cuenta_id)
    _registrar(conn, cuenta_id, "advertencia")
    if advertencias_recientes(conn, cuenta_id) < ADVERTENCIAS_PARA_SUSPENDER:
        return False
    if estado_efectivo(conn, cuenta_id)["estado"] == "suspendido":
        return False  # ya suspendida: no se alarga
    _registrar(conn, cuenta_id, "suspension")
    return True


def aviso(conn: psycopg.Connection, cuenta_id: UUID) -> dict[str, Any]:
    """Lo que la PWA muestra a quien publica (P-33): estado, advertencias y plazo."""
    estado = estado_efectivo(conn, cuenta_id)
    return {
        "estado": estado["estado"] if estado else "activo",
        "advertencias": advertencias_recientes(conn, cuenta_id),
        "suspendida_hasta": estado["suspendida_hasta"] if estado else None,
    }
