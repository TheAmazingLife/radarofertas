"""Cola de aprobación del moderador (RF-15). Sin implementar.

Antes de implementar, leer PRD §5 (RF-15), RB-9 y las preguntas P-1 (quién
aprueba y cómo se asigna el rol), P-30 y P-33 (motivo de rechazo y retorno a
quien publicó). Solo un usuario con rol 'moderador' aprueba o rechaza; se
registra quién y cuándo (revisado_por, revisado_at).
"""

from fastapi import APIRouter

router = APIRouter(prefix="/moderacion", tags=["moderacion"])
