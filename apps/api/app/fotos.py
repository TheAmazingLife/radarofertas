"""Almacenamiento de las fotos de las ofertas (especificación 003).

Contrato para la 004, la 005 y la purga en
specs/003-publicar-oferta/contracts/fotos.md. Decisiones en research.md (D2 a
D6).

Las fotos nunca van a la base de datos (constitución I): en `oferta.imagen_key`
queda solo la clave del objeto. Dos backends con la misma interfaz, elegidos
por `FOTOS_BACKEND`:

- `local`: un directorio del disco. Desarrollo y CI, sin cuentas en la nube.
- `r2`: Cloudflare R2 por su API compatible con S3. Producción.
  **Por confirmar** contra el bucket real (todavía no existe; lo crea la 006).

    @router.get("/...")
    def ruta(fotos: Almacen = Depends(almacen)):
        fotos.borrar(oferta["imagen_key"])
"""

import os
import re
import secrets
from collections.abc import Iterable
from datetime import datetime, timezone
from functools import lru_cache
from pathlib import Path
from typing import Any, Protocol

from fastapi import HTTPException, status

from app.config import get_settings

# Igual a PESO_MAXIMO de apps/web/src/captura/comprimir.ts (RF-1, RNF-R-2).
PESO_MAXIMO = 500 * 1024

EXTENSIONES = {"image/webp": "webp", "image/jpeg": "jpg"}
TIPOS_POR_EXTENSION = {ext: tipo for tipo, ext in EXTENSIONES.items()}

# token_urlsafe(16) da 22 caracteres del alfabeto base64 para URL.
_CLAVE = re.compile(r"^[A-Za-z0-9_-]{22}\.(webp|jpg)$")


def tipo_de(datos: bytes) -> str | None:
    """Tipo real de la foto según sus primeros bytes; None si no es WebP ni JPEG.

    No se confía en el Content-Type que manda el cliente (FR-006).
    """
    if datos[:3] == b"\xff\xd8\xff":
        return "image/jpeg"
    if len(datos) >= 12 and datos[:4] == b"RIFF" and datos[8:12] == b"WEBP":
        return "image/webp"
    return None


def nueva_clave(tipo: str) -> str:
    """Clave no adivinable e independiente del id de la oferta (P-9, D5)."""
    return f"{secrets.token_urlsafe(16)}.{EXTENSIONES[tipo]}"


def clave_valida(clave: str) -> bool:
    """Evita recorrer directorios o pedir objetos que no son fotos."""
    return bool(_CLAVE.fullmatch(clave))


def url_publica(clave: str) -> str:
    """Dirección pública de la foto. La usan la 004 y la 005 para mostrarla."""
    return f"{get_settings().fotos_url_base.rstrip('/')}/{clave}"


class Almacen(Protocol):
    def guardar(self, clave: str, datos: bytes, tipo: str) -> None: ...

    def borrar(self, clave: str) -> None: ...

    # Purga (especificación 009, research D3 a D5).
    def borrar_varias(self, claves: Iterable[str]) -> set[str]:
        """Borra varias fotos; devuelve las que no se pudieron borrar."""
        ...

    def anteriores_a(self, limite: datetime) -> list[str]:
        """Claves válidas guardadas antes de `limite` (barrido de huérfanas)."""
        ...


class AlmacenLocal:
    """Fotos en un directorio del disco. La API las sirve en /ofertas/fotos."""

    def __init__(self, directorio: Path) -> None:
        self.directorio = directorio

    def ruta(self, clave: str) -> Path:
        if not clave_valida(clave):
            raise ValueError("Clave de foto no válida")
        return self.directorio / clave

    def guardar(self, clave: str, datos: bytes, tipo: str) -> None:
        ruta = self.ruta(clave)
        self.directorio.mkdir(parents=True, exist_ok=True)
        ruta.write_bytes(datos)

    def borrar(self, clave: str) -> None:
        self.ruta(clave).unlink(missing_ok=True)

    def borrar_varias(self, claves: Iterable[str]) -> set[str]:
        fallidas = set()
        for clave in claves:
            # Una clave con otro formato no puede estar en el directorio.
            if not clave_valida(clave):
                continue
            try:
                self.borrar(clave)
            except OSError:
                fallidas.add(clave)
        return fallidas

    def anteriores_a(self, limite: datetime) -> list[str]:
        if not self.directorio.is_dir():
            return []
        return [
            ruta.name
            for ruta in self.directorio.iterdir()
            if clave_valida(ruta.name)
            and datetime.fromtimestamp(ruta.stat().st_mtime, timezone.utc) < limite
        ]


class AlmacenR2:
    """Fotos en Cloudflare R2. Por confirmar contra el bucket real (006)."""

    def __init__(self, cliente: Any, bucket: str) -> None:
        self.cliente = cliente
        self.bucket = bucket

    def guardar(self, clave: str, datos: bytes, tipo: str) -> None:
        self.cliente.put_object(
            Bucket=self.bucket, Key=clave, Body=datos, ContentType=tipo
        )

    def borrar(self, clave: str) -> None:
        # S3 y R2 responden igual si el objeto ya no existe.
        self.cliente.delete_object(Bucket=self.bucket, Key=clave)

    def borrar_varias(self, claves: Iterable[str]) -> set[str]:
        # DeleteObjects acepta hasta 1.000 claves por llamada. Si R2 no
        # responde, la excepción sube: la purga trata todas como fallidas.
        pendientes = list(dict.fromkeys(claves))
        fallidas = set()
        for inicio in range(0, len(pendientes), 1000):
            lote = pendientes[inicio:inicio + 1000]
            respuesta = self.cliente.delete_objects(
                Bucket=self.bucket,
                Delete={"Objects": [{"Key": c} for c in lote], "Quiet": True},
            )
            fallidas.update(e["Key"] for e in respuesta.get("Errors", []))
        return fallidas

    def anteriores_a(self, limite: datetime) -> list[str]:
        paginas = self.cliente.get_paginator("list_objects_v2").paginate(
            Bucket=self.bucket
        )
        return [
            objeto["Key"]
            for pagina in paginas
            for objeto in pagina.get("Contents", [])
            if clave_valida(objeto["Key"]) and objeto["LastModified"] < limite
        ]


@lru_cache
def _cliente_r2(endpoint_url: str, access_key_id: str, secret_access_key: str):
    # Importación diferida: boto3 es pesado y las consultas públicas (005)
    # comparten el proceso (research.md D3).
    import boto3
    from botocore.config import Config

    return boto3.client(
        "s3",
        endpoint_url=endpoint_url,
        aws_access_key_id=access_key_id,
        aws_secret_access_key=secret_access_key,
        region_name="auto",
        # Sumas de verificación solo cuando se exigen (boto3 >= 1.36). Puesto
        # de memoria, no lo pide la página de Cloudflare: por confirmar (D3).
        # Tiempos acotados: una llamada colgada a R2 no debe retener la
        # función serverless ni el job de la purga (specs/009, research D1).
        config=Config(
            request_checksum_calculation="when_required",
            response_checksum_validation="when_required",
            connect_timeout=5,
            read_timeout=20,
            # Dos intentos en total. En botocore `max_attempts` cuenta solo los
            # reintentos (2 serían 3 intentos); `total_max_attempts` incluye el
            # primero.
            retries={"total_max_attempts": 2, "mode": "standard"},
        ),
    )


def _no_disponible() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="No podemos guardar fotos en este momento. Inténtalo más tarde.",
    )


def almacen() -> Almacen:
    """Dependencia de FastAPI: el backend que indica FOTOS_BACKEND."""
    ajustes = get_settings()
    if ajustes.fotos_backend == "r2":
        if not (
            ajustes.r2_endpoint_url
            and ajustes.r2_bucket
            and ajustes.r2_access_key_id
            and ajustes.r2_secret_access_key
        ):
            raise _no_disponible()
        cliente = _cliente_r2(
            ajustes.r2_endpoint_url,
            ajustes.r2_access_key_id,
            ajustes.r2_secret_access_key,
        )
        return AlmacenR2(cliente, ajustes.r2_bucket)
    # En Vercel el disco es temporal: las fotos se perderían sin aviso (D2).
    # VERCEL=1 solo llega si el proyecto expone las variables de sistema.
    if os.environ.get("VERCEL"):
        raise _no_disponible()
    return AlmacenLocal(Path(ajustes.fotos_dir))
