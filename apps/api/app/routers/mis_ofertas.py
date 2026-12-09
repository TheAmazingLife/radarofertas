"""Mis publicaciones: las ofertas de la cuenta de la sesión (especificación 012).

Contrato en specs/012-mis-publicaciones/contracts/mis-ofertas.openapi.yaml;
decisiones en research.md (D1 a D7). Este archivo es de la 012: no se tocan
`consultas.py` (005/007), `ofertas.py` (003), `moderacion.py` (004) ni
`reportes.py` (008). `routers/cuenta.py` es de la 011 (baja de la cuenta).

- La exige `cuenta_actual`, que acepta cuentas suspendidas: la suspensión es
  de la capacidad de publicar (RF-13), no de ver lo propio (research D3).
- Devuelve las ofertas de la cuenta en cualquier estado, creadas hace menos de
  25 h: las que la purga todavía no borró, y nunca más allá del límite de la
  constitución IV aunque la purga se atrase (research D2).
- Nada de otras cuentas: ni quién reportó ni quién moderó (constitución II,
  research D4). Tampoco el id de la cuenta va a los logs.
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
from app.identidad import Cuenta, cuenta_actual

logger = logging.getLogger("radarofertas.mis_ofertas")

router = APIRouter(prefix="/cuenta", tags=["cuenta"])

# Tope de ofertas por respuesta (research D5). Valor propuesto, no medido: con
# el límite de RF-11 una cuenta no llega a este número en un uso normal.
MAXIMO_MIS_OFERTAS = 100

EstadoOferta = Literal["pendiente", "aprobada", "rechazada", "oculta"]


class Categoria(BaseModel):
    id: int
    nombre: str
    icono_slug: str


class MiOferta(BaseModel):
    id: UUID
    descripcion: str
    categoria: Categoria
    foto_url: str
    lat: float
    lon: float
    estado: EstadoOferta
    # Oculta por contenido inapropiado y a la espera de un moderador (P-34).
    en_revision: bool
    # Calculado por la base: no depende del reloj del teléfono (research D6).
    vigente: bool
    created_at: datetime
    expires_at: datetime


_MIS_OFERTAS = """
    select o.id, o.descripcion, o.imagen_key, o.estado, o.created_at,
           o.expires_at,
           (o.estado = 'oculta' and o.revision_pendiente) as en_revision,
           (o.expires_at > now()) as vigente,
           ST_Y(o.ubicacion::geometry) as lat,
           ST_X(o.ubicacion::geometry) as lon,
           c.id as categoria_id, c.nombre as categoria_nombre, c.icono_slug
    from oferta o
    join categoria c on c.id = o.categoria_id
    where o.user_id = %(cuenta)s
      and o.created_at > now() - interval '25 hours'
    order by o.created_at desc, o.id desc
    limit %(limite)s
"""


def _mi_oferta(fila: dict) -> MiOferta:
    return MiOferta(
        id=fila["id"],
        descripcion=fila["descripcion"],
        categoria=Categoria(
            id=fila["categoria_id"],
            nombre=fila["categoria_nombre"],
            icono_slug=fila["icono_slug"],
        ),
        foto_url=url_publica(fila["imagen_key"]),
        lat=fila["lat"],
        lon=fila["lon"],
        estado=fila["estado"],
        en_revision=fila["en_revision"],
        vigente=fila["vigente"],
        created_at=fila["created_at"],
        expires_at=fila["expires_at"],
    )


@router.get(
    "/ofertas",
    response_model=list[MiOferta],
    responses={
        401: {"description": "Sin sesión"},
        503: {"description": "No se pudo consultar; se puede reintentar"},
    },
)
def mis_ofertas(
    response: Response, cuenta: Cuenta = Depends(cuenta_actual)
) -> list[MiOferta]:
    """Ofertas propias aún no purgadas, de la más reciente a la más antigua."""
    try:
        with conexion() as conn:
            filas = conn.execute(
                _MIS_OFERTAS, {"cuenta": cuenta.id, "limite": MAXIMO_MIS_OFERTAS}
            ).fetchall()
    except psycopg.Error as error:
        # Solo el tipo: el mensaje de la base podría traer los parámetros.
        logger.error(
            "No se pudieron leer las ofertas propias: %s", type(error).__name__
        )
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No pudimos cargar tus publicaciones. Inténtalo de nuevo.",
        ) from None

    response.headers["Cache-Control"] = "no-store"
    return [_mi_oferta(fila) for fila in filas]
