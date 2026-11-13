"""Consultas públicas de ofertas: mapa y lista (RF-4, RF-5). Sin implementar.

Especificación 005 (specs/005-mapa-lista). Este archivo es de esa
especificación; la publicación (003) vive en `ofertas.py`, para que las dos
ramas no editen el mismo archivo.

Antes de implementar, leer PRD §5 (RF-4, RF-5), RB-8 y las decisiones de §13.3:
P-9 (fotos), P-36 (refresco sin caché de borde) y P-40 (Haversine en el
cliente). La posición de quien consulta no va en la URL ni en los logs (P-37).

Estas rutas no piden cuenta (ADR-003) y devuelven solo ofertas con estado
'aprobada' y expires_at > now().
"""

from fastapi import APIRouter

router = APIRouter(prefix="/ofertas", tags=["consultas"])
