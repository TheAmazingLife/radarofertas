"""Baja voluntaria de la cuenta propia (especificación 011).

Contrato en specs/011-baja-cuenta/contracts/cuenta.openapi.yaml; decisiones en
research.md (D1 a D3). Comparte el prefijo `/auth` con `routers/auth.py`.

- La exige `cuenta_actual`, que acepta cuentas suspendidas: el derecho de
  supresión no depende del estado (FR-007).
- Una contraseña errada responde 401 con su propio texto y no borra nada; el
  token sigue sirviendo. El cliente de la PWA no debe tratar ese 401 como
  sesión perdida (research D2).
- La contraseña viaja en el cuerpo, nunca en la URL, que sí se registra.
"""

import logging
from typing import Annotated

import psycopg
from fastapi import APIRouter, Depends, HTTPException, Response, status
from pydantic import BaseModel, Field

from app import baja
from app.db import conexion
from app.fotos import Almacen, almacen
from app.identidad import Cuenta, cuenta_actual
from app.seguridad import verificar_password

router = APIRouter(prefix="/auth", tags=["auth"])

logger = logging.getLogger("radarofertas.cuenta")

NO_DISPONIBLE = "No podemos eliminar tu cuenta en este momento. Inténtalo más tarde."


class SolicitudBaja(BaseModel):
    password: Annotated[str, Field(min_length=1, max_length=128)]


def _sin_sesion() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Inicia sesión para continuar.",
    )


def almacen_de_baja() -> Almacen:
    """El almacén de fotos, con un mensaje propio si no está configurado."""
    try:
        return almacen()
    except HTTPException:
        raise _no_disponible() from None


def _no_disponible() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE, detail=NO_DISPONIBLE
    )


@router.delete("/cuenta", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_cuenta(
    datos: SolicitudBaja,
    cuenta: Cuenta = Depends(cuenta_actual),
    fotos: Almacen = Depends(almacen_de_baja),
) -> Response:
    try:
        with conexion() as conn:
            fila = conn.execute(
                "select password_hash from usuario where id = %s", (cuenta.id,)
            ).fetchone()
            if fila is None:
                raise _sin_sesion()
            if not verificar_password(fila["password_hash"], datos.password):
                raise HTTPException(
                    status_code=status.HTTP_401_UNAUTHORIZED,
                    detail="La contraseña no es correcta.",
                )
            resultado = baja.dar_de_baja(conn, fotos, cuenta.id)
    except psycopg.Error as error:
        # Solo el tipo: el mensaje de la base podría traer datos de la fila.
        # Si falló después de borrar fotos, la cuenta sigue y se puede
        # reintentar: borrar una foto que ya no existe no falla.
        logger.error("No se pudo eliminar una cuenta: %s", type(error).__name__)
        raise _no_disponible() from None
    if resultado is None:
        raise _sin_sesion()
    return Response(status_code=status.HTTP_204_NO_CONTENT)
