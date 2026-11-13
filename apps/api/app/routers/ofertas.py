"""Publicación de ofertas (RF-3). Sin implementar.

Especificación 003 (specs/003-publicar-oferta). Este archivo es de esa
especificación; las consultas públicas del mapa y la lista (005) viven en
`consultas.py`, para que las dos ramas no editen el mismo archivo.

Antes de implementar, leer PRD §5 (RF-3), §9.3 (secuencia publicar y aprobar)
y las decisiones de §13.3: P-2 (las 24 h corren desde la creación) y P-24
(área de servicio). Sigue abierta P-25 (las 7 categorías).

Quien publica se identifica con la dependencia `cuenta_activa` de
`app/identidad.py`. La oferta nace 'pendiente'.
"""

from fastapi import APIRouter

router = APIRouter(prefix="/ofertas", tags=["ofertas"])
