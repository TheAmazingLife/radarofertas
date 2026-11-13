"""Hash de contraseñas y tokens de sesión (RF-14, RNF-S-1, CI-2).

- Contraseñas: Argon2id. Se guarda solo el hash, que incluye su propia sal y
  sus parámetros (specs/001-cuentas-sesion/research.md, D1).
- Sesión: JWT firmado con HS256 que lleva solo el identificador de la cuenta,
  la emisión y el vencimiento (D2). No lleva correo, rol ni estado.

Ninguna función de este módulo escribe contraseñas ni tokens en los logs.
"""

from datetime import datetime, timedelta, timezone
from functools import lru_cache
from uuid import UUID

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerificationError

from app.config import get_settings

ALGORITMO = "HS256"

_hasher = PasswordHasher()


def hash_password(password: str) -> str:
    return _hasher.hash(password)


def verificar_password(password_hash: str, password: str) -> bool:
    try:
        return _hasher.verify(password_hash, password)
    except (VerificationError, InvalidHashError):
        return False


def necesita_rehash(password_hash: str) -> bool:
    """Indica si el hash se creó con parámetros más débiles que los actuales."""
    return _hasher.check_needs_rehash(password_hash)


@lru_cache
def hash_de_relleno() -> str:
    """Hash contra el que se verifica cuando el correo no existe.

    Así el inicio de sesión tarda lo mismo exista o no la cuenta (D7).
    """
    return _hasher.hash("relleno-sin-cuenta-asociada")


def _clave() -> str:
    clave = get_settings().jwt_secret
    if not clave:
        raise RuntimeError("Falta la variable de entorno JWT_SECRET")
    return clave


def emitir_token(
    cuenta_id: UUID, ahora: datetime | None = None
) -> tuple[str, datetime]:
    """Devuelve el token de sesión y su momento de vencimiento."""
    emision = (ahora or datetime.now(timezone.utc)).replace(microsecond=0)
    vencimiento = emision + timedelta(days=get_settings().sesion_dias)
    token = jwt.encode(
        {"sub": str(cuenta_id), "iat": emision, "exp": vencimiento},
        _clave(),
        algorithm=ALGORITMO,
    )
    return token, vencimiento


def leer_token(token: str) -> UUID | None:
    """Devuelve el identificador de la cuenta, o None si el token no sirve.

    No sirve si está vencido, adulterado, firmado con otra clave o mal formado.
    """
    try:
        datos = jwt.decode(
            token,
            _clave(),
            algorithms=[ALGORITMO],
            options={"require": ["sub", "iat", "exp"]},
        )
        return UUID(datos["sub"])
    except (jwt.PyJWTError, ValueError, TypeError):
        return None
