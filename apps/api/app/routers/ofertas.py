"""Publicación de ofertas (RF-3).

Especificación 003 (specs/003-publicar-oferta). Contrato en
contracts/publicar.openapi.yaml; decisiones en research.md. Este archivo es de
esa especificación; las consultas públicas del mapa y la lista (005) viven en
`consultas.py`, para que las dos ramas no editen el mismo archivo. Como
`main.py` registra este router antes que el de consultas, `/ofertas/categorias`
y `/ofertas/fotos/{clave}` tienen prioridad sobre un `/ofertas/{id}` de la 005.

Quien publica se identifica con `cuenta_activa` (app/identidad.py). La oferta
nace 'pendiente' y vence 24 h después de su creación (RB-1, P-2).

Límite por cuenta (RF-11, especificación 008, research D6): 3 publicaciones en
10 min deslizantes. Se comprueba antes de guardar la foto y otra vez con la
cuenta bloqueada al insertar; la cuarta recibe 429 con `Retry-After`.

Los errores llevan `detail` como texto listo para mostrar (research.md D11).
Nada de la descripción, las coordenadas ni el id de la cuenta va a los logs
(constitución II).
"""

import logging
from dataclasses import dataclass
from datetime import datetime
from typing import Literal
from uuid import UUID, uuid4

import psycopg
from fastapi import (
    APIRouter,
    Depends,
    File,
    Form,
    HTTPException,
    Response,
    UploadFile,
    status,
)
from fastapi.responses import FileResponse
from pydantic import BaseModel

from app import control_cuenta
from app.db import conexion
from app.fotos import (
    PESO_MAXIMO,
    TIPOS_POR_EXTENSION,
    Almacen,
    AlmacenLocal,
    almacen,
    clave_valida,
    nueva_clave,
    tipo_de,
)
from app.identidad import Cuenta, cuenta_activa

logger = logging.getLogger("radarofertas.ofertas")

router = APIRouter(prefix="/ofertas", tags=["ofertas"])


@dataclass(frozen=True)
class Rectangulo:
    lat_min: float
    lat_max: float
    lon_min: float
    lon_max: float

    def contiene(self, lat: float, lon: float) -> bool:
        # Escrito como contención: NaN e infinito quedan fuera (D7).
        return (
            self.lat_min <= lat <= self.lat_max and self.lon_min <= lon <= self.lon_max
        )


# PROVISIONAL (P-24): rectángulo de Tomé a Lota, con límites APROXIMADOS.
# Comprobarlos sobre OpenStreetMap antes de integrar (research.md D7). Es la
# misma constante que apps/web/src/publicar/areaServicio.ts: cambiar las dos.
AREA_SERVICIO = Rectangulo(
    lat_min=-37.15, lat_max=-36.50, lon_min=-73.25, lon_max=-72.85
)

# Descripción o precio (RF-3). Se cuenta en caracteres, como char_length.
LARGO_MAXIMO = 140


class OfertaExistente(Exception):
    """Un reintento con el mismo id llegó mientras se creaba la oferta (D9)."""

    def __init__(self, fila: dict) -> None:
        super().__init__(fila["id"])
        self.fila = fila


class LimiteAlcanzado(Exception):
    """La cuenta ya tiene 3 publicaciones en la ventana (RF-11)."""

    def __init__(self, espera_segundos: int) -> None:
        super().__init__(espera_segundos)
        self.espera_segundos = espera_segundos


def _limite(espera_segundos: int) -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_429_TOO_MANY_REQUESTS,
        detail=control_cuenta.mensaje_limite(espera_segundos),
        headers={"Retry-After": str(espera_segundos)},
    )


class Categoria(BaseModel):
    id: int
    nombre: str
    icono_slug: str
    orden_ui: int


class OfertaPublicada(BaseModel):
    id: UUID
    # `oculta`: un reintento de una oferta que ya ocultaron los reportes (008).
    estado: Literal["pendiente", "aprobada", "rechazada", "oculta"]
    created_at: datetime
    expires_at: datetime


def _invalido(mensaje: str) -> HTTPException:
    # 422 como número: el nombre de la constante cambió entre versiones.
    return HTTPException(status_code=422, detail=mensaje)


def _descripcion(texto: str) -> str:
    texto = texto.strip()
    if not texto:
        raise _invalido("Escribe una descripción o un precio.")
    if len(texto) > LARGO_MAXIMO:
        raise _invalido(f"La descripción puede tener hasta {LARGO_MAXIMO} caracteres.")
    return texto


def _categoria(valor: str) -> int:
    try:
        return int(valor)
    except ValueError:
        raise _invalido("Elige una categoría.") from None


def _ubicacion(lat: str, lon: str) -> tuple[float, float]:
    try:
        punto = float(lat), float(lon)
    except ValueError:
        raise _invalido("Falta la ubicación del local.") from None
    if not AREA_SERVICIO.contiene(*punto):
        raise _invalido(
            "La ubicación está fuera del área de servicio (Gran Concepción). "
            "Mueve el pin al local."
        )
    return punto


def _id_oferta(valor: str) -> UUID:
    if not valor:
        return uuid4()
    try:
        return UUID(valor)
    except ValueError:
        raise _invalido("El identificador de la oferta no es válido.") from None


def _leer_foto(foto: UploadFile | None) -> tuple[bytes, str]:
    if foto is None:
        raise _invalido("Falta la foto.")
    # No se lee más de lo necesario para saber que sobra (D6).
    datos = foto.file.read(PESO_MAXIMO + 1)
    if len(datos) > PESO_MAXIMO:
        raise HTTPException(
            status_code=413,  # como número, igual que el 422
            detail="La foto pesa más de 500 KB. Vuelve a tomarla.",
        )
    tipo = tipo_de(datos)
    if tipo is None:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail="La foto debe ser WebP o JPEG. Vuelve a tomarla.",
        )
    return datos, tipo


def _buscar(conn: psycopg.Connection, oferta_id: UUID) -> dict | None:
    return conn.execute(
        "select id, user_id, estado, created_at, expires_at from oferta where id = %s",
        (oferta_id,),
    ).fetchone()


def _ya_publicada(
    existente: dict, cuenta: Cuenta, response: Response
) -> OfertaPublicada:
    """Reintento con un id que ya existe (D9)."""
    if existente["user_id"] != cuenta.id:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="No pudimos publicar la oferta. Vuelve a empezar.",
        )
    response.status_code = status.HTTP_200_OK
    return OfertaPublicada(**existente)


def _insertar(
    oferta_id: UUID,
    cuenta_id: UUID,
    descripcion: str,
    lat: float,
    lon: float,
    imagen_key: str,
    categoria_id: int,
) -> dict:
    """Crea la oferta y su evento de publicación en una sola transacción (D4).

    `now()` es el mismo en toda la transacción: `expires_at` queda exactamente
    24 h después de `created_at`.

    Con la cuenta bloqueada se vuelve a contar la ventana de RF-11: así una
    ráfaga concurrente no se salta el tope (research D6 de la 008).
    """
    with conexion() as conn:
        control_cuenta.bloquear_cuenta(conn, cuenta_id)
        # Con la cuenta bloqueada, un reintento simultáneo de la misma oferta
        # ya ve la fila creada: debe recibir la oferta, no un 429.
        existente = _buscar(conn, oferta_id)
        if existente is not None:
            raise OfertaExistente(existente)
        espera = control_cuenta.espera_para_publicar(conn, cuenta_id)
        if espera is not None:
            raise LimiteAlcanzado(espera)
        fila = conn.execute(
            "insert into oferta (id, descripcion, ubicacion, imagen_key, "
            "categoria_id, user_id, created_at, expires_at) values "
            "(%s, %s, ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, %s, "
            "%s, %s, now(), now() + interval '24 hours') "
            "returning id, estado, created_at, expires_at",
            (oferta_id, descripcion, lon, lat, imagen_key, categoria_id, cuenta_id),
        ).fetchone()
        control_cuenta.registrar_publicacion(conn, cuenta_id)
    return fila


def _borrar_sin_fallar(fotos: Almacen, clave: str) -> None:
    """Compensación: que una falla al borrar no tape el error original."""
    try:
        fotos.borrar(clave)
    except Exception:
        # Solo la clave, que no es un dato personal. La purga debe barrerla.
        logger.error("No se pudo borrar la foto huérfana %s", clave)


@router.get("/categorias", response_model=list[Categoria])
def categorias() -> list[dict]:
    """Catálogo provisional (migración 0003, P-25), en el orden de la interfaz."""
    with conexion() as conn:
        return conn.execute(
            "select id, nombre, icono_slug, orden_ui from categoria order by orden_ui"
        ).fetchall()


@router.get(
    "/fotos/{clave}",
    response_class=FileResponse,
    responses={404: {"description": "No existe o el almacenamiento no es local"}},
)
def foto_local(clave: str, fotos: Almacen = Depends(almacen)) -> FileResponse:
    """Sirve la foto solo con FOTOS_BACKEND=local (desarrollo y CI)."""
    no_existe = HTTPException(status_code=404, detail="No existe.")
    if not isinstance(fotos, AlmacenLocal) or not clave_valida(clave):
        raise no_existe
    ruta = fotos.ruta(clave)
    if not ruta.is_file():
        raise no_existe
    extension = clave.rsplit(".", 1)[1]
    return FileResponse(ruta, media_type=TIPOS_POR_EXTENSION[extension])


@router.post(
    "",
    status_code=status.HTTP_201_CREATED,
    response_model=OfertaPublicada,
    responses={
        200: {"description": "Reintento: la misma cuenta ya publicó ese id"},
        403: {"description": "Cuenta suspendida, aunque la sesión siga vigente"},
        409: {"description": "El id es de una oferta de otra cuenta"},
        413: {"description": "La foto pesa más de 500 KB"},
        415: {"description": "La foto no es WebP ni JPEG"},
        429: {"description": "3 publicaciones en los últimos 10 min (RF-11)"},
        503: {"description": "No se pudo guardar; se puede reintentar"},
    },
)
def publicar(
    response: Response,
    cuenta: Cuenta = Depends(cuenta_activa),
    fotos: Almacen = Depends(almacen),
    foto: UploadFile | None = File(None),
    descripcion: str = Form(""),
    categoria_id: str = Form(""),
    lat: str = Form(""),
    lon: str = Form(""),
    oferta_id: str = Form("", alias="id"),
) -> OfertaPublicada:
    # 1. Validar todo antes de tocar el almacenamiento (FR-007).
    texto = _descripcion(descripcion)
    categoria = _categoria(categoria_id)
    lat_ok, lon_ok = _ubicacion(lat, lon)
    nuevo_id = _id_oferta(oferta_id)
    datos, tipo = _leer_foto(foto)

    with conexion() as conn:
        # 2. Un reintento no crea otra oferta (D9).
        existente = _buscar(conn, nuevo_id)
        if existente is not None:
            return _ya_publicada(existente, cuenta, response)
        hay_categoria = conn.execute(
            "select 1 from categoria where id = %s", (categoria,)
        ).fetchone()
        if hay_categoria is None:
            raise _invalido("Elige una categoría de la lista.")
        # RF-11: sin subir nada a R2 si ya alcanzó el límite.
        espera = control_cuenta.espera_para_publicar(conn, cuenta.id)
        if espera is not None:
            # Un reintento cuya oferta se creó recién cuenta en la ventana:
            # se vuelve a buscar antes de responder 429.
            existente = _buscar(conn, nuevo_id)
            if existente is not None:
                return _ya_publicada(existente, cuenta, response)
            raise _limite(espera)

    # 3. Primero la foto: una oferta nunca apunta a una foto que no existe (D4).
    clave = nueva_clave(tipo)
    try:
        fotos.guardar(clave, datos, tipo)
    except Exception as error:
        # El tipo ayuda a diagnosticar R2; el mensaje no hace falta.
        logger.error("No se pudo guardar una foto: %s", type(error).__name__)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No pudimos guardar la foto. Inténtalo de nuevo.",
        ) from None

    # 4. La oferta y su evento; si fallan, se borra la foto (FR-012).
    try:
        fila = _insertar(nuevo_id, cuenta.id, texto, lat_ok, lon_ok, clave, categoria)
    except OfertaExistente as ya:
        _borrar_sin_fallar(fotos, clave)
        return _ya_publicada(ya.fila, cuenta, response)
    except LimiteAlcanzado as limite:
        _borrar_sin_fallar(fotos, clave)
        raise _limite(limite.espera_segundos) from None
    except psycopg.errors.UniqueViolation:
        # Dos solicitudes con el mismo id a la vez: gana la primera.
        _borrar_sin_fallar(fotos, clave)
        with conexion() as conn:
            existente = _buscar(conn, nuevo_id)
        if existente is None:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="No pudimos guardar tu oferta. Inténtalo de nuevo.",
            ) from None
        return _ya_publicada(existente, cuenta, response)
    except psycopg.Error as error:
        # Solo el tipo de error: el mensaje de la base puede traer la fila.
        logger.error("No se pudo guardar una oferta: %s", type(error).__name__)
        _borrar_sin_fallar(fotos, clave)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="No pudimos guardar tu oferta. Inténtalo de nuevo.",
        ) from None

    return OfertaPublicada(**fila)
