"""Confirmación "Sigue disponible" (RF-8).

Especificación 010, Historia 2. Contrato en
specs/010-should-sprint-3/contracts/confirmaciones.openapi.yaml; decisiones en
research.md (D1 a D6). Este archivo es de la 010: no se toca `consultas.py`
(005/007), así que el contador se pide aparte de la ficha (D2).

No hay migración: `confirmacion` existe desde la `0001`, con PK
(`user_id`, `oferta_id`) para un voto por cuenta y `on delete cascade` para
que la purga (009) la borre con la oferta. El contador es `count(*)` (D1).

Ninguna respuesta ni log identifica a quien confirmó (constitución II).
"""

import logging
from uuid import UUID

import psycopg
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.encoders import jsonable_encoder
from fastapi.responses import JSONResponse
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel

from app.db import conexion
from app.identidad import Cuenta, cuenta_actual
from app.seguridad import leer_token

logger = logging.getLogger("radarofertas.confirmaciones")

router = APIRouter(prefix="/ofertas", tags=["confirmaciones"])

# El mismo texto de la ficha (007 D4): no revela si la oferta existió.
NO_DISPONIBLE = "Esta oferta ya no está disponible."

_token_opcional = HTTPBearer(auto_error=False)


class Confirmaciones(BaseModel):
    n_confirmaciones: int
    # Si la cuenta de la sesión ya confirmó; None sin sesión (research D2).
    confirmada: bool | None


# Una sola lectura: la oferta debe estar aprobada y vigente, y el contador
# sale de la misma consulta (data-model, "Contador").
_CONSULTA = """
    select o.user_id,
           (select count(*) from confirmacion c where c.oferta_id = o.id)
               as n_confirmaciones,
           exists(select 1 from confirmacion c
                   where c.oferta_id = o.id and c.user_id = %(cuenta)s)
               as confirmada
    from oferta o
    where o.id = %(id)s
      and o.estado = 'aprobada'
      and o.expires_at > now()
"""


def _no_disponible() -> HTTPException:
    return HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=NO_DISPONIBLE)


def _id_oferta(oferta_id: str) -> UUID:
    try:
        return UUID(oferta_id)
    except ValueError:
        raise _no_disponible() from None


def _error_de_bd(accion: str, error: psycopg.Error) -> HTTPException:
    # Solo el tipo: el mensaje de la base podría traer datos de la fila.
    logger.error("No se pudo %s: %s", accion, type(error).__name__)
    return HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="No pudimos completar la acción. Inténtalo de nuevo.",
    )


def _sin_cache(datos: Confirmaciones, codigo: int = 200) -> JSONResponse:
    # El contador cambia con cada voto: sin caché de borde (ADR-006).
    return JSONResponse(
        content=jsonable_encoder(datos),
        status_code=codigo,
        headers={"Cache-Control": "no-store"},
    )


def _registrar(conn: psycopg.Connection, oferta_id: UUID, cuenta: Cuenta) -> int:
    """Inserta el voto y devuelve el contador nuevo (research D3).

    La oferta se lee con `for share` en la misma transacción que inserta. El
    bloqueo choca con el UPDATE que la oculta (reporte o moderador, 008) y con
    el DELETE de la purga, pero no con otros votos: si la oferta se oculta,
    vence o se borra antes, no recibe el voto; si cambia mientras se espera el
    bloqueo, PostgreSQL vuelve a evaluar el WHERE con la fila nueva y responde
    404. Los contadores se leen aparte, sin bloqueo.
    """
    oferta = conn.execute(
        "select user_id from oferta "
        "where id = %s and estado = 'aprobada' and expires_at > now() "
        "for share",
        (oferta_id,),
    ).fetchone()
    if oferta is None:
        raise _no_disponible()
    if oferta["user_id"] == cuenta.id:
        # Supuesto de la 010 (research D4), como el autorreporte de la 008.
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No puedes confirmar tu propia oferta.",
        )

    try:
        conn.execute(
            "insert into confirmacion (user_id, oferta_id) values (%s, %s)",
            (cuenta.id, oferta_id),
        )
    except psycopg.errors.UniqueViolation:
        # PK (user_id, oferta_id): el segundo voto no suma (RF-8; FR-004).
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ya confirmaste esta oferta.",
        ) from None

    return conn.execute(
        "select count(*) as n from confirmacion where oferta_id = %s", (oferta_id,)
    ).fetchone()["n"]


@router.post(
    "/{oferta_id}/confirmaciones",
    status_code=status.HTTP_201_CREATED,
    response_model=Confirmaciones,
    responses={
        401: {"description": "Sin sesión"},
        403: {"description": "La oferta es de la misma cuenta"},
        404: {"description": "No existe, no está aprobada o ya venció"},
        409: {"description": "La cuenta ya confirmó esta oferta"},
        503: {"description": "No se pudo guardar; se puede reintentar"},
    },
)
def confirmar(
    oferta_id: str, cuenta: Cuenta = Depends(cuenta_actual)
) -> JSONResponse:
    """Confirma que una oferta aprobada y vigente sigue disponible (RF-8).

    Pide sesión (ADR-003), pero no cuenta activa: la suspensión es de la
    capacidad de publicar (RF-13), igual que en el reporte (research D4).
    """
    id_oferta = _id_oferta(oferta_id)
    try:
        with conexion() as conn:
            n = _registrar(conn, id_oferta, cuenta)
    except psycopg.Error as error:
        raise _error_de_bd("registrar una confirmación", error) from None
    return _sin_cache(
        Confirmaciones(n_confirmaciones=n, confirmada=True),
        codigo=status.HTTP_201_CREATED,
    )


@router.get(
    "/{oferta_id}/confirmaciones",
    response_model=Confirmaciones,
    responses={
        404: {"description": "No existe, no está aprobada o ya venció"},
        503: {"description": "No se pudo consultar; se puede reintentar"},
    },
)
def contar(
    oferta_id: str,
    credenciales: HTTPAuthorizationCredentials | None = Depends(_token_opcional),
) -> JSONResponse:
    """Contador de una oferta aprobada y vigente. No pide cuenta (ADR-003).

    Con un token válido dice además si esa cuenta ya confirmó; un token que no
    sirve se trata como sin sesión, no como 401 (research D2).
    """
    id_oferta = _id_oferta(oferta_id)
    cuenta_id = leer_token(credenciales.credentials) if credenciales else None
    try:
        with conexion() as conn:
            fila = conn.execute(
                _CONSULTA, {"id": id_oferta, "cuenta": cuenta_id}
            ).fetchone()
    except psycopg.Error as error:
        raise _error_de_bd("leer las confirmaciones", error) from None
    if fila is None:
        raise _no_disponible()
    return _sin_cache(
        Confirmaciones(
            n_confirmaciones=fila["n_confirmaciones"],
            confirmada=fila["confirmada"] if cuenta_id is not None else None,
        )
    )
