"""Consultas públicas de ofertas: mapa, lista y ficha (RF-4, RF-5, RF-7).

Especificaciones 005 (specs/005-mapa-lista) y 007 (specs/007-ficha-detalle-ruta).
El contrato del mapa y la lista está en
specs/005-mapa-lista/contracts/consultas.openapi.yaml (decisiones en su
research.md); el del detalle, en
specs/007-ficha-detalle-ruta/contracts/detalle.openapi.yaml. La publicación
(003) vive en `ofertas.py`, para que las ramas no editen el mismo archivo.

Estas rutas no piden cuenta (ADR-003) y devuelven solo ofertas con estado
'aprobada' y expires_at > now() (RB-9, RB-1; constitución IV).

La posición de quien consulta viaja en el cuerpo, no en la URL, y no se guarda
ni se registra (FR-008, P-37; research D1). Las respuestas no pasan por caché
de borde (ADR-006).
"""

import logging
from datetime import datetime
from typing import Literal
from uuid import UUID

import psycopg
from fastapi import APIRouter, HTTPException, status
from fastapi.encoders import jsonable_encoder
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict

from app.db import conexion
from app.fotos import url_publica

logger = logging.getLogger("radarofertas.consultas")

router = APIRouter(prefix="/ofertas", tags=["consultas"])

# Tope de ofertas por respuesta (research D3). El pico esperado es 150 (PRD §2.3).
MAXIMO_OFERTAS = 500

TIPO_GEOJSON = "application/geo+json"


class ConsultaCercanas(BaseModel):
    """Punto y radio de la consulta (research D4). Nunca se persiste.

    El rango de las coordenadas se valida en `_punto` y no aquí: el 422 de
    FastAPI repite el valor recibido, y un NaN o un infinito no se puede
    escribir en JSON (la API respondería 500).
    """

    model_config = ConfigDict(extra="forbid")

    lat: float
    lon: float
    # RB-8: 1, 3, 5 o 10 km; 5 por defecto.
    radio_km: Literal[1, 3, 5, 10] = 5


class Categoria(BaseModel):
    id: int
    nombre: str
    icono_slug: str


class Punto(BaseModel):
    type: Literal["Point"] = "Point"
    # [lon, lat] en WGS 84 (RFC 7946).
    coordinates: tuple[float, float]


class Propiedades(BaseModel):
    id: UUID
    descripcion: str
    categoria: Categoria
    foto_url: str
    created_at: datetime
    expires_at: datetime
    # Geodésica de PostGIS: la referencia de CI-1 (P-40, research D2).
    distancia_m: float


class OfertaCercana(BaseModel):
    type: Literal["Feature"] = "Feature"
    geometry: Punto
    properties: Propiedades


class OfertasCercanas(BaseModel):
    type: Literal["FeatureCollection"] = "FeatureCollection"
    features: list[OfertaCercana]


class DetalleOferta(BaseModel):
    """Respuesta de la ficha (007, research D3). Sin datos de la cuenta."""

    id: UUID
    descripcion: str
    categoria: Categoria
    foto_url: str
    created_at: datetime
    expires_at: datetime
    lat: float
    lon: float


# Un solo texto para todos los casos: no revela si la oferta existió (FR-002).
NO_DISPONIBLE = "Esta oferta ya no está disponible."


_CONSULTA = """
    select o.id, o.descripcion, o.imagen_key, o.created_at, o.expires_at,
           ST_X(o.ubicacion::geometry) as lon,
           ST_Y(o.ubicacion::geometry) as lat,
           ST_Distance(o.ubicacion, p.punto) as distancia_m,
           c.id as categoria_id, c.nombre as categoria_nombre, c.icono_slug
    from oferta o
    join categoria c on c.id = o.categoria_id
    cross join (
        select ST_SetSRID(ST_MakePoint(%(lon)s, %(lat)s), 4326)::geography as punto
    ) p
    where o.estado = 'aprobada'
      and o.expires_at > now()
      and ST_DWithin(o.ubicacion, p.punto, %(radio_m)s)
    order by distancia_m, o.id
    limit %(limite)s
"""


_CONSULTA_DETALLE = """
    select o.id, o.descripcion, o.imagen_key, o.created_at, o.expires_at,
           ST_X(o.ubicacion::geometry) as lon,
           ST_Y(o.ubicacion::geometry) as lat,
           c.id as categoria_id, c.nombre as categoria_nombre, c.icono_slug
    from oferta o
    join categoria c on c.id = o.categoria_id
    where o.id = %(id)s
      and o.estado = 'aprobada'
      and o.expires_at > now()
"""


def _punto(consulta: ConsultaCercanas) -> tuple[float, float]:
    """Latitud y longitud finitas y en rango; si no, 422 sin repetir el valor."""
    lat, lon = consulta.lat, consulta.lon
    # Escrito como contención: NaN e infinito quedan fuera.
    if not (-90 <= lat <= 90 and -180 <= lon <= 180):
        raise HTTPException(
            status_code=422,  # como número, igual que en ofertas.py
            detail="La ubicación no es válida.",
        )
    return lat, lon


def _feature(fila: dict) -> OfertaCercana:
    return OfertaCercana(
        geometry=Punto(coordinates=(fila["lon"], fila["lat"])),
        properties=Propiedades(
            id=fila["id"],
            descripcion=fila["descripcion"],
            categoria=Categoria(
                id=fila["categoria_id"],
                nombre=fila["categoria_nombre"],
                icono_slug=fila["icono_slug"],
            ),
            foto_url=url_publica(fila["imagen_key"]),
            created_at=fila["created_at"],
            expires_at=fila["expires_at"],
            distancia_m=fila["distancia_m"],
        ),
    )


def _detalle(fila: dict) -> DetalleOferta:
    return DetalleOferta(
        id=fila["id"],
        descripcion=fila["descripcion"],
        categoria=Categoria(
            id=fila["categoria_id"],
            nombre=fila["categoria_nombre"],
            icono_slug=fila["icono_slug"],
        ),
        foto_url=url_publica(fila["imagen_key"]),
        created_at=fila["created_at"],
        expires_at=fila["expires_at"],
        lat=fila["lat"],
        lon=fila["lon"],
    )


@router.post(
    "/cercanas",
    response_model=OfertasCercanas,
    responses={
        200: {"content": {TIPO_GEOJSON: {}}},
        503: {"description": "No se pudo consultar; se puede reintentar"},
    },
)
def cercanas(consulta: ConsultaCercanas) -> JSONResponse:
    """Ofertas aprobadas y vigentes del radio, de la más cercana a la más lejana."""
    lat, lon = _punto(consulta)
    try:
        with conexion() as conn:
            filas = conn.execute(
                _CONSULTA,
                {
                    "lat": lat,
                    "lon": lon,
                    "radio_m": consulta.radio_km * 1000,
                    "limite": MAXIMO_OFERTAS,
                },
            ).fetchall()
    except psycopg.Error as error:
        # Solo el tipo: el mensaje de la base podría traer los parámetros.
        logger.error("No se pudieron consultar las ofertas: %s", type(error).__name__)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No pudimos cargar las ofertas. Inténtalo de nuevo.",
        ) from None

    coleccion = OfertasCercanas(features=[_feature(fila) for fila in filas])
    return JSONResponse(
        content=jsonable_encoder(coleccion),
        media_type=TIPO_GEOJSON,
        headers={"Cache-Control": "no-store"},
    )


@router.get(
    "/{oferta_id}",
    response_model=DetalleOferta,
    responses={
        404: {"description": "No existe, no está aprobada o ya venció"},
        503: {"description": "No se pudo consultar; se puede reintentar"},
    },
)
def detalle(oferta_id: str) -> JSONResponse:
    """Detalle público de una oferta aprobada y vigente (RF-7).

    Id inválido, id inexistente, oferta pendiente, rechazada o vencida: todos
    reciben el mismo 404, para no revelar si la oferta existió (FR-002,
    research D4). Se registra `/ofertas/categorias` y `/ofertas/fotos/{clave}`
    antes que esta ruta, así que esos caminos no caen aquí.
    """
    try:
        id_oferta = UUID(oferta_id)
    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail=NO_DISPONIBLE
        ) from None

    try:
        with conexion() as conn:
            fila = conn.execute(_CONSULTA_DETALLE, {"id": id_oferta}).fetchone()
    except psycopg.Error as error:
        # Solo el tipo: el mensaje de la base podría traer los parámetros.
        logger.error("No se pudo consultar la oferta: %s", type(error).__name__)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No pudimos cargar la oferta. Inténtalo de nuevo.",
        ) from None

    if fila is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail=NO_DISPONIBLE
        )

    return JSONResponse(
        content=jsonable_encoder(_detalle(fila)),
        headers={"Cache-Control": "no-store"},
    )
