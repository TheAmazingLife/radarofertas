"""Registro e inicio de sesión (RF-14). Sin implementar.

Antes de implementar, leer PRD §5 (RF-14), §6.3 (RNF-S-1) y las preguntas
P-10 (duración del JWT), P-30 y P-31 (verificación de correo, recuperación de
contraseña y baja de cuenta). Solo se guardan el correo y el hash.
"""

from fastapi import APIRouter

router = APIRouter(prefix="/auth", tags=["auth"])
