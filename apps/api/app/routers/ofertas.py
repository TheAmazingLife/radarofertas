"""Publicación y consulta de ofertas (RF-3, RF-4, RF-5). Sin implementar.

Antes de implementar, leer PRD §5, §9.3 (secuencia publicar y aprobar) y las
preguntas P-2 (desde cuándo corre expires_at), P-9 (cómo se sirven las fotos),
P-24 (polígono del área de servicio) y P-37 (la posición de quien consulta no
debe quedar en la URL ni en los logs).

Las consultas públicas devuelven solo ofertas con estado 'aprobada' y
expires_at > now().
"""

from fastapi import APIRouter

router = APIRouter(prefix="/ofertas", tags=["ofertas"])
