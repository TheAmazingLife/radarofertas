"""API de RadarOfertas (FastAPI, serverless en Vercel)."""

import logging

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import get_settings
from app.registro import RegistroSolicitudes
from app.routers import (
    auth,
    confirmaciones,
    consultas,
    cuenta,
    mis_ofertas,
    moderacion,
    ofertas,
    purga,
    reportes,
)

logging.basicConfig(level=logging.INFO, format="%(message)s")

app = FastAPI(title="RadarOfertas API", version="0.1.0")

app.add_middleware(RegistroSolicitudes)
app.add_middleware(
    CORSMiddleware,
    allow_origins=get_settings().cors_origins_list,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(cuenta.router)
app.include_router(ofertas.router)
app.include_router(consultas.router)
app.include_router(moderacion.router)
app.include_router(reportes.router)
app.include_router(reportes.router_moderacion)
app.include_router(confirmaciones.router)
app.include_router(purga.router)
app.include_router(mis_ofertas.router)


@app.get("/health")
def health() -> dict[str, str]:
    """Para el monitoreo externo (RNF-D-1). No consulta la base de datos."""
    return {"status": "ok"}
