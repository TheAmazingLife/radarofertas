"""Reportes de ofertas (RF-9) y revisión del moderador (RB-5, P-34).

Especificación 008. Contrato en contracts/reportes.openapi.yaml; decisiones en
research.md (D2 a D5 y D8). Este archivo es de la 008: no se toca
`consultas.py` (005/007) ni `moderacion.py` (004).

Una oferta reportada por tres cuentas distintas, o una vez por contenido
inapropiado, pasa a `oculta` (P-4). Las consultas públicas solo devuelven
`aprobada`, así que deja de verse en el mapa, la lista y la ficha.

Ninguna respuesta ni log identifica a quien reportó (constitución II).
"""

import logging
from datetime import datetime
from typing import Literal
from uuid import UUID

import psycopg
from fastapi import APIRouter, Depends, HTTPException, Response, status
from pydantic import BaseModel

from app import control_cuenta
from app.db import conexion
from app.fotos import url_publica
from app.identidad import Cuenta, cuenta_actual, moderador

logger = logging.getLogger("radarofertas.reportes")

router = APIRouter(tags=["reportes"])
router_moderacion = APIRouter(prefix="/moderacion", tags=["moderacion"])

# El mismo texto de la ficha (007 D4): no revela si la oferta existió.
NO_DISPONIBLE = "Esta oferta ya no está disponible."
MAXIMO_REVISIONES = 50

Motivo = Literal["agotada", "precio_falso", "spam", "contenido_inapropiado"]


class SolicitudReporte(BaseModel):
    motivo: Motivo


class ReporteRegistrado(BaseModel):
    oculta: bool


class OfertaEnRevision(BaseModel):
    id: UUID
    descripcion: str
    categoria: str
    foto_url: str
    created_at: datetime
    expires_at: datetime
    reportes: dict[str, int]


class Suspension(BaseModel):
    suspendida_hasta: datetime


class Restauracion(BaseModel):
    estado: Literal["aprobada", "oculta"]


def _no_disponible() -> HTTPException:
    return HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=NO_DISPONIBLE)


def _error_de_bd(accion: str, error: psycopg.Error) -> HTTPException:
    # Solo el tipo: el mensaje de la base podría traer datos de la fila.
    logger.error("No se pudo %s: %s", accion, type(error).__name__)
    return HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="No pudimos completar la acción. Inténtalo de nuevo.",
    )


def _registrar_reporte(
    conn: psycopg.Connection, oferta_id: UUID, cuenta: Cuenta, motivo: str
) -> bool:
    """Todo en una transacción, con la oferta bloqueada (research D3).

    Devuelve True si la oferta quedó oculta con este reporte.
    """
    oferta = conn.execute(
        "select user_id, estado, expires_at > now() as vigente "
        "from oferta where id = %s for update",
        (oferta_id,),
    ).fetchone()
    # Una oferta vencida entre reportes no se reabre ni se resucita.
    if oferta is None or oferta["estado"] != "aprobada" or not oferta["vigente"]:
        raise _no_disponible()
    if oferta["user_id"] == cuenta.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No puedes reportar tu propia oferta.",
        )

    try:
        conn.execute(
            "insert into reporte (user_id, oferta_id, motivo) values (%s, %s, %s)",
            (cuenta.id, oferta_id, motivo),
        )
    except psycopg.errors.UniqueViolation:
        # PK (user_id, oferta_id): el duplicado no suma (RF-9 EX-1).
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ya reportaste esta oferta.",
        ) from None

    # Un solo UPDATE: incremento atómico y ocultamiento juntos (PRD §5.1). Dos
    # UPDATE seguidos de la misma fila hacían que el segundo volviera a revisar
    # la FK `user_id` y bloqueara la cuenta del autor (research D3).
    inapropiado = motivo == "contenido_inapropiado"
    fila = conn.execute(
        "update oferta set n_reportes = n_reportes + 1, "
        "  estado = case when %(inapropiado)s or n_reportes + 1 >= %(umbral)s "
        "    then 'oculta' else estado end, "
        "  revision_pendiente = revision_pendiente or %(inapropiado)s "
        "where id = %(id)s returning n_reportes, estado",
        {
            "id": oferta_id,
            "inapropiado": inapropiado,
            "umbral": control_cuenta.REPORTES_PARA_OCULTAR,
        },
    ).fetchone()
    if fila["estado"] != "oculta":
        return False
    # RB-5/P-34: el contenido inapropiado oculta de inmediato y espera al
    # moderador; RB-2: tres reportes independientes ocultan.
    por_cantidad = fila["n_reportes"] >= control_cuenta.REPORTES_PARA_OCULTAR

    if por_cantidad:
        # RB-7: advierte salvo que todos los reportes sean "agotada". Un
        # reporte inapropiado que el moderador desestimó no cuenta (D5).
        advierte = conn.execute(
            "select bool_or(r.motivo <> 'agotada' and not "
            "  (r.motivo = 'contenido_inapropiado' and o.inapropiado_desestimado)) "
            "  as advierte "
            "from reporte r join oferta o on o.id = r.oferta_id "
            "where r.oferta_id = %s",
            (oferta_id,),
        ).fetchone()["advierte"]
        if advierte:
            control_cuenta.registrar_advertencia(conn, oferta["user_id"])
    return True


@router.post(
    "/ofertas/{oferta_id}/reportes",
    status_code=status.HTTP_201_CREATED,
    response_model=ReporteRegistrado,
    responses={
        401: {"description": "Sin sesión"},
        403: {"description": "La oferta es de la misma cuenta"},
        404: {"description": "No existe, no está aprobada o ya venció"},
        409: {"description": "La cuenta ya reportó esta oferta"},
        503: {"description": "No se pudo guardar; se puede reintentar"},
    },
)
def reportar(
    oferta_id: str,
    datos: SolicitudReporte,
    cuenta: Cuenta = Depends(cuenta_actual),
) -> ReporteRegistrado:
    """Reporta una oferta aprobada y vigente (RF-9).

    Pide sesión (ADR-003), pero no cuenta activa: la suspensión es de la
    capacidad de publicar (RF-13), no de reportar (research D2).
    """
    try:
        id_oferta = UUID(oferta_id)
    except ValueError:
        raise _no_disponible() from None

    try:
        with conexion() as conn:
            oculta = _registrar_reporte(conn, id_oferta, cuenta, datos.motivo)
    except psycopg.Error as error:
        raise _error_de_bd("registrar un reporte", error) from None
    return ReporteRegistrado(oculta=oculta)


# --- Revisión del moderador (P-34) -------------------------------------------

_REVISIONES = """
    select o.id, o.descripcion, o.imagen_key, o.created_at, o.expires_at,
           c.nombre as categoria,
           (select coalesce(jsonb_object_agg(m.motivo, m.n), '{}'::jsonb)
              from (select motivo, count(*) as n from reporte r
                     where r.oferta_id = o.id group by motivo) m) as reportes
    from oferta o
    join categoria c on c.id = o.categoria_id
    where o.estado = 'oculta'
      and o.revision_pendiente
      and o.expires_at > now()
    order by o.created_at, o.id
    limit %s
"""


# Un solo UPDATE: recuenta sin los reportes inapropiados y decide el estado.
_RESTAURAR = """
    with cuenta as (
        select count(*) filter (where motivo <> 'contenido_inapropiado') as n
        from reporte where oferta_id = %(id)s
    )
    update oferta o
       set revision_pendiente = false,
           inapropiado_desestimado = true,
           n_reportes = c.n,
           estado = case when c.n < %(umbral)s then 'aprobada' else o.estado end
      from cuenta c
     where o.id = %(id)s and o.revision_pendiente and o.estado = 'oculta'
    returning o.estado
"""


def _sin_revision() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_404_NOT_FOUND,
        detail="Esta oferta ya no tiene una revisión pendiente.",
    )


_ERRORES_MODERACION = {
    401: {"description": "Sin sesión"},
    403: {"description": "No es moderador, o la cuenta está suspendida"},
    503: {"description": "No se pudo completar; se puede reintentar"},
}


@router_moderacion.get(
    "/revisiones",
    response_model=list[OfertaEnRevision],
    responses=_ERRORES_MODERACION,
)
def revisiones(
    response: Response, _cuenta: Cuenta = Depends(moderador)
) -> list[OfertaEnRevision]:
    """Ofertas ocultas por contenido inapropiado que esperan decisión."""
    try:
        with conexion() as conn:
            filas = conn.execute(_REVISIONES, (MAXIMO_REVISIONES,)).fetchall()
    except psycopg.Error as error:
        raise _error_de_bd("leer las revisiones", error) from None
    response.headers["Cache-Control"] = "no-store"
    return [
        OfertaEnRevision(
            id=fila["id"],
            descripcion=fila["descripcion"],
            categoria=fila["categoria"],
            foto_url=url_publica(fila["imagen_key"]),
            created_at=fila["created_at"],
            expires_at=fila["expires_at"],
            reportes=fila["reportes"],
        )
        for fila in filas
    ]


@router_moderacion.post(
    "/revisiones/{oferta_id}/suspender",
    response_model=Suspension,
    responses={**_ERRORES_MODERACION, 404: {"description": "Sin revisión pendiente"}},
)
def suspender_autor(
    oferta_id: UUID, _cuenta: Cuenta = Depends(moderador)
) -> Suspension:
    """Confirma el reporte: suspende 7 días a quien publicó (RB-5, P-34)."""
    try:
        with conexion() as conn:
            fila = conn.execute(
                "update oferta set revision_pendiente = false "
                "where id = %s and revision_pendiente and estado = 'oculta' "
                "returning user_id",
                (oferta_id,),
            ).fetchone()
            if fila is None:
                raise _sin_revision()
            hasta = control_cuenta.suspender(conn, fila["user_id"])
    except psycopg.Error as error:
        raise _error_de_bd("suspender una cuenta", error) from None
    return Suspension(suspendida_hasta=hasta)


@router_moderacion.post(
    "/revisiones/{oferta_id}/restaurar",
    response_model=Restauracion,
    responses={**_ERRORES_MODERACION, 404: {"description": "Sin revisión pendiente"}},
)
def restaurar(oferta_id: UUID, _cuenta: Cuenta = Depends(moderador)) -> Restauracion:
    """Desestima el reporte: la cuenta sigue habilitada y la oferta vuelve al
    mapa, salvo que tenga tres reportes que cuentan (RB-2).

    Los reportes de contenido inapropiado desestimados dejan de contar para el
    umbral y para la advertencia (research D5): `n_reportes` se recalcula sin
    ellos y la fila de `reporte` se conserva, para que la misma cuenta no pueda
    volver a reportar y ocultar la oferta otra vez.
    """
    try:
        with conexion() as conn:
            fila = conn.execute(
                _RESTAURAR,
                {"id": oferta_id, "umbral": control_cuenta.REPORTES_PARA_OCULTAR},
            ).fetchone()
    except psycopg.Error as error:
        raise _error_de_bd("restaurar una oferta", error) from None
    if fila is None:
        raise _sin_revision()
    return Restauracion(estado=fila["estado"])
