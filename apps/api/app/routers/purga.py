"""Endpoint de purga (RF-10, especificación 009).

Contrato en specs/009-purga-respaldo/contracts/purga.openapi.yaml. Lo llaman el
workflow `.github/workflows/purga-respaldo.yml` cada 30 min (POST con
`PURGA_TOKEN`) y el cron diario de Vercel (GET con `CRON_SECRET`), research D1
y D7. No usa la sesión de las cuentas: es una llamada de máquina a máquina.
"""

import secrets
from dataclasses import asdict

from fastapi import APIRouter, Depends, Header, HTTPException, Response, status

from app.config import get_settings
from app.db import conexion
from app.fotos import Almacen, almacen
from app.purga import purgar

router = APIRouter(tags=["purga"])


def autorizada(authorization: str | None = Header(default=None)) -> None:
    ajustes = get_settings()
    validos = [t for t in (ajustes.purga_token, ajustes.cron_secret) if t]
    if not validos:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="La purga no está configurada.",
        )
    esquema, _, token = (authorization or "").partition(" ")
    if esquema.lower() != "bearer" or not any(
        secrets.compare_digest(token.encode(), valido.encode()) for valido in validos
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED, detail="Token no válido."
        )


@router.api_route(
    "/purga", methods=["GET", "POST"], dependencies=[Depends(autorizada)]
)
def ejecutar_purga(response: Response, fotos: Almacen = Depends(almacen)) -> dict:
    response.headers["Cache-Control"] = "no-store"
    with conexion() as conn:
        return asdict(purgar(conn, fotos))
