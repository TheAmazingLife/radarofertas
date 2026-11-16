"""Cola de aprobación del moderador (RF-15).

Especificación 004 (specs/004-cola-aprobacion). Contrato en
contracts/moderacion.openapi.yaml; decisiones en research.md. Este archivo es
de esa especificación.

Todas las rutas exigen la dependencia `moderador` (app/identidad.py): cuenta
con rol 'moderador' y estado 'activo', leída de la base en cada solicitud, así
que una suspensión o un cambio de rol rigen de inmediato (FR-001, RB-9).

Una oferta se revisa una sola vez: la revisión es un único UPDATE condicionado
a `estado = 'pendiente'`, de modo que si dos moderadores deciden a la vez gana
el primero y el segundo recibe un 409 (FR-007, research D3).

Nada de la cuenta que publicó (correo, id) sale en las respuestas (FR-008), ni
el id del moderador va a los logs (constitución II).
"""

import logging
from datetime import datetime
from typing import Literal
from uuid import UUID

import psycopg
from fastapi import APIRouter, Depends, HTTPException, Response, status
from pydantic import BaseModel

from app.db import conexion
from app.fotos import url_publica
from app.identidad import Cuenta, moderador

logger = logging.getLogger("radarofertas.moderacion")

router = APIRouter(prefix="/moderacion", tags=["moderacion"])

# Tope de ofertas por respuesta (research D2). La cola va de la más antigua a la
# más nueva: si hubiera más, las demás aparecen al ir resolviendo.
MAXIMO_COLA = 100


class Categoria(BaseModel):
    id: int
    nombre: str


class Ubicacion(BaseModel):
    lat: float
    lon: float


class OfertaPendiente(BaseModel):
    id: UUID
    descripcion: str
    categoria: Categoria
    foto_url: str
    ubicacion: Ubicacion
    created_at: datetime
    expires_at: datetime
    # Calculado por la base: no depende del reloj del teléfono (FR-003, SC-005).
    espera_segundos: int


class Revision(BaseModel):
    id: UUID
    estado: Literal["aprobada", "rechazada"]
    revisado_at: datetime


_COLA = """
    select o.id, o.descripcion, o.imagen_key, o.created_at, o.expires_at,
           floor(extract(epoch from now() - o.created_at))::int as espera_segundos,
           ST_Y(o.ubicacion::geometry) as lat,
           ST_X(o.ubicacion::geometry) as lon,
           c.id as categoria_id, c.nombre as categoria_nombre
    from oferta o
    join categoria c on c.id = o.categoria_id
    where o.estado = 'pendiente'
      and o.expires_at > now()
    order by o.created_at, o.id
    limit %s
"""

# Un solo UPDATE: decide quién gana si dos moderadores revisan a la vez.
_REVISAR = """
    update oferta
       set estado = %s, revisado_por = %s, revisado_at = now()
     where id = %s
       and estado = 'pendiente'
       and expires_at > now()
    returning id, estado, revisado_at
"""


def _no_disponible() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="No pudimos completar la acción. Inténtalo de nuevo.",
    )


def _pendiente(fila: dict) -> OfertaPendiente:
    return OfertaPendiente(
        id=fila["id"],
        descripcion=fila["descripcion"],
        categoria=Categoria(id=fila["categoria_id"], nombre=fila["categoria_nombre"]),
        foto_url=url_publica(fila["imagen_key"]),
        ubicacion=Ubicacion(lat=fila["lat"], lon=fila["lon"]),
        created_at=fila["created_at"],
        expires_at=fila["expires_at"],
        espera_segundos=fila["espera_segundos"],
    )


@router.get(
    "/cola",
    response_model=list[OfertaPendiente],
    responses={
        401: {"description": "Sin sesión"},
        403: {"description": "No es moderador, o la cuenta está suspendida"},
        503: {"description": "No se pudo consultar; se puede reintentar"},
    },
)
def cola(
    response: Response, _cuenta: Cuenta = Depends(moderador)
) -> list[OfertaPendiente]:
    """Ofertas pendientes y vigentes, de la más antigua a la más nueva (RF-15)."""
    try:
        with conexion() as conn:
            filas = conn.execute(_COLA, (MAXIMO_COLA,)).fetchall()
    except psycopg.Error as error:
        # Solo el tipo: el mensaje de la base podría traer datos de la fila.
        logger.error("No se pudo leer la cola: %s", type(error).__name__)
        raise _no_disponible() from None
    # Lo que ve el moderador cambia cada minuto y no se comparte (ADR-006).
    response.headers["Cache-Control"] = "no-store"
    return [_pendiente(fila) for fila in filas]


def _revisar(oferta_id: UUID, cuenta: Cuenta, estado: str) -> Revision:
    try:
        with conexion() as conn:
            fila = conn.execute(_REVISAR, (estado, cuenta.id, oferta_id)).fetchone()
            if fila is not None:
                return Revision(**fila)
            # No se actualizó nada: se averigua por qué para avisar bien.
            actual = conn.execute(
                "select estado from oferta where id = %s", (oferta_id,)
            ).fetchone()
    except psycopg.Error as error:
        logger.error("No se pudo revisar una oferta: %s", type(error).__name__)
        raise _no_disponible() from None

    if actual is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="La oferta no existe o ya fue borrada.",
        )
    if actual["estado"] != "pendiente":
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Otro moderador ya revisó esta oferta.",
        )
    raise HTTPException(
        status_code=status.HTTP_409_CONFLICT,
        detail="Esta oferta venció y ya no se puede revisar.",
    )


_ERRORES_DE_REVISION = {
    401: {"description": "Sin sesión"},
    403: {"description": "No es moderador, o la cuenta está suspendida"},
    404: {"description": "La oferta no existe"},
    409: {"description": "Ya la revisó otro moderador, o venció"},
    503: {"description": "No se pudo guardar; se puede reintentar"},
}


@router.post(
    "/ofertas/{oferta_id}/aprobar",
    response_model=Revision,
    responses=_ERRORES_DE_REVISION,
)
def aprobar(oferta_id: UUID, cuenta: Cuenta = Depends(moderador)) -> Revision:
    """Pasa la oferta a 'aprobada': desde aquí la devuelven el mapa y la lista."""
    return _revisar(oferta_id, cuenta, "aprobada")


@router.post(
    "/ofertas/{oferta_id}/rechazar",
    response_model=Revision,
    responses=_ERRORES_DE_REVISION,
)
def rechazar(oferta_id: UUID, cuenta: Cuenta = Depends(moderador)) -> Revision:
    """Pasa la oferta a 'rechazada'. Sin motivo ni aviso a quien publicó (FR-010)."""
    return _revisar(oferta_id, cuenta, "rechazada")
