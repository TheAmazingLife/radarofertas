"""Registro, inicio de sesión y cuenta propia (RF-14).

Contrato en specs/001-cuentas-sesion/contracts/auth.openapi.yaml.
De una cuenta solo se guardan el correo y el hash de la contraseña (RNF-S-1).
Cerrar sesión no tiene endpoint: el cliente descarta el token.

La cuenta propia trae además el aviso de P-33 (especificación 008, research
D9): el estado efectivo, las advertencias de las últimas 24 h y hasta cuándo
rige una suspensión.
"""

from datetime import datetime
from typing import Annotated, Literal
from uuid import UUID

import psycopg
from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, EmailStr, Field, field_validator

from app import control_cuenta
from app.db import conexion
from app.identidad import Cuenta, cuenta_actual
from app.seguridad import (
    emitir_token,
    hash_de_relleno,
    hash_password,
    necesita_rehash,
    verificar_password,
)

router = APIRouter(prefix="/auth", tags=["auth"])

Password = Annotated[str, Field(min_length=8, max_length=128)]


def _normalizar(email: object) -> object:
    """Sin espacios alrededor y en minúsculas (data-model.md)."""
    return email.strip().lower() if isinstance(email, str) else email


class SolicitudRegistro(BaseModel):
    email: Annotated[EmailStr, Field(max_length=254)]
    password: Password
    # Debe venir en verdadero. No se guarda: la existencia de la cuenta y su
    # fecha de creación acreditan la aceptación.
    acepta_terminos: Literal[True]

    _email = field_validator("email", mode="before")(_normalizar)


class SolicitudSesion(BaseModel):
    email: Annotated[str, Field(max_length=254)]
    password: Annotated[str, Field(max_length=128)]

    _email = field_validator("email", mode="before")(_normalizar)


class CuentaPropia(BaseModel):
    id: UUID
    email: str
    rol: Literal["usuario", "moderador"]
    estado: Literal["activo", "suspendido"]
    advertencias: int = 0
    suspendida_hasta: datetime | None = None


class SesionAbierta(BaseModel):
    token: str
    expira_en: datetime
    cuenta: CuentaPropia


def _cuenta_propia(conn, fila: dict) -> CuentaPropia:
    """La fila de `usuario` más el aviso de la cuenta (P-33)."""
    return CuentaPropia(
        id=fila["id"],
        email=fila["email"],
        rol=fila["rol"],
        **{"estado": fila["estado"], **control_cuenta.aviso(conn, fila["id"])},
    )


def _abrir_sesion(cuenta: CuentaPropia) -> SesionAbierta:
    token, expira_en = emitir_token(cuenta.id)
    return SesionAbierta(token=token, expira_en=expira_en, cuenta=cuenta)


@router.post(
    "/registro", status_code=status.HTTP_201_CREATED, response_model=SesionAbierta
)
def registrar(datos: SolicitudRegistro) -> SesionAbierta:
    password_hash = hash_password(datos.password)
    try:
        with conexion() as conn:
            fila = conn.execute(
                "insert into usuario (email, password_hash) values (%s, %s) "
                "returning id, email, rol, estado",
                (datos.email.lower(), password_hash),
            ).fetchone()
            cuenta = _cuenta_propia(conn, fila)
    except psycopg.errors.UniqueViolation:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ya existe una cuenta con ese correo. Inicia sesión.",
        ) from None
    return _abrir_sesion(cuenta)


@router.post("/sesion", response_model=SesionAbierta)
def iniciar_sesion(datos: SolicitudSesion) -> SesionAbierta:
    with conexion() as conn:
        fila = conn.execute(
            "select id, email, password_hash, rol, estado from usuario "
            "where lower(email) = %s",
            (datos.email,),
        ).fetchone()

        # Si el correo no existe se verifica igual contra un hash de relleno,
        # para que la respuesta tarde lo mismo y no delate qué correos existen.
        hash_guardado = fila["password_hash"] if fila else hash_de_relleno()
        coincide = verificar_password(hash_guardado, datos.password)

        if fila is None or not coincide:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="El correo o la contraseña no son correctos.",
            )

        if necesita_rehash(hash_guardado):
            conn.execute(
                "update usuario set password_hash = %s where id = %s",
                (hash_password(datos.password), fila["id"]),
            )
        cuenta = _cuenta_propia(conn, fila)
    return _abrir_sesion(cuenta)


@router.get("/yo", response_model=CuentaPropia)
def cuenta_propia(cuenta: Cuenta = Depends(cuenta_actual)) -> CuentaPropia:
    with conexion() as conn:
        fila = conn.execute(
            "select id, email, rol, estado from usuario where id = %s", (cuenta.id,)
        ).fetchone()
        if fila is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Inicia sesión para continuar.",
            )
        return _cuenta_propia(conn, fila)
