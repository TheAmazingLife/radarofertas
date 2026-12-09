"""Quién hace la solicitud: dependencias de FastAPI para el resto de la API.

Contrato en specs/001-cuentas-sesion/contracts/identidad.md.

    @router.post("/ofertas")
    def publicar(cuenta: Cuenta = Depends(cuenta_activa)): ...

Las tres dependencias devuelven la cuenta leída de la base de datos en esa
misma solicitud, nunca datos del token: así una suspensión o un cambio de rol
rigen de inmediato aunque la sesión siga abierta (PRD §6.3).

El `estado` es el efectivo (especificación 008, research D7): también vale
'suspendido' mientras rija una suspensión de 7 días por advertencias (RF-13).
"""

from typing import Literal
from uuid import UUID

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel

from app.control_cuenta import estado_efectivo
from app.db import conexion
from app.seguridad import leer_token

_esquema = HTTPBearer(auto_error=False)


class Cuenta(BaseModel):
    """La cuenta que hace la solicitud. No incluye el correo ni el hash."""

    id: UUID
    rol: Literal["usuario", "moderador"]
    estado: Literal["activo", "suspendido"]


def _sin_sesion() -> HTTPException:
    return HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Inicia sesión para continuar.",
        headers={"WWW-Authenticate": "Bearer"},
    )


def cuenta_actual(
    credenciales: HTTPAuthorizationCredentials | None = Depends(_esquema),
) -> Cuenta:
    """Exige un token válido de una cuenta que existe. Si no, 401."""
    if credenciales is None:
        raise _sin_sesion()
    cuenta_id = leer_token(credenciales.credentials)
    if cuenta_id is None:
        raise _sin_sesion()
    with conexion() as conn:
        fila = estado_efectivo(conn, cuenta_id)
    if fila is None:
        raise _sin_sesion()
    return Cuenta(id=fila["id"], rol=fila["rol"], estado=fila["estado"])


def cuenta_activa(cuenta: Cuenta = Depends(cuenta_actual)) -> Cuenta:
    """Exige además que la cuenta esté activa. Si está suspendida, 403."""
    if cuenta.estado != "activo":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Tu cuenta está suspendida y no puede realizar esta acción.",
        )
    return cuenta


def moderador(cuenta: Cuenta = Depends(cuenta_activa)) -> Cuenta:
    """Exige además el rol de moderador. Si no lo tiene, 403."""
    if cuenta.rol != "moderador":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Esta acción está reservada a los moderadores.",
        )
    return cuenta
