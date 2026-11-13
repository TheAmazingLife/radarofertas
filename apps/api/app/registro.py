"""Registro estructurado de solicitudes (RNF-M-3).

Cada solicitud deja una línea JSON con identificador, ruta, código y latencia.
Se registra solo la ruta, sin la cadena de consulta: ahí puede viajar la
posición de quien consulta el mapa, que no se persiste (PRD P-37). Tampoco se
registran cuerpos, cabeceras ni correos.
"""

import json
import logging
import time
import uuid

from starlette.middleware.base import BaseHTTPMiddleware
from starlette.requests import Request

logger = logging.getLogger("radarofertas.solicitudes")


class RegistroSolicitudes(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        solicitud_id = uuid.uuid4().hex
        inicio = time.perf_counter()
        codigo = 500
        try:
            response = await call_next(request)
            codigo = response.status_code
            response.headers["X-Request-Id"] = solicitud_id
            return response
        finally:
            logger.info(
                json.dumps(
                    {
                        "id": solicitud_id,
                        "metodo": request.method,
                        "ruta": request.url.path,
                        "codigo": codigo,
                        "latencia_ms": round(
                            (time.perf_counter() - inicio) * 1000, 1
                        ),
                    }
                )
            )
