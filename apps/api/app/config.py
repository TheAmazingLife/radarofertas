"""Configuración leída de variables de entorno (ver .env.example)."""

import tempfile
from functools import lru_cache
from pathlib import Path
from typing import Literal

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str = "postgresql://radar:radar@localhost:5432/radarofertas"
    # Orígenes que pueden llamar a la API desde el navegador, separados por coma.
    cors_origins: str = "http://localhost:5173"
    # Clave con que se firman los tokens de sesión. Sin valor por defecto a
    # propósito: si falta, la API se niega a emitir o validar sesiones.
    jwt_secret: str = ""
    # Duración de la sesión (PRD P-10, decidida el 12-11-2026).
    sesion_dias: int = 7
    # Fotos de las ofertas (especificación 003, contracts/fotos.md).
    # `local`: disco, para desarrollo y CI. `r2`: Cloudflare R2, en producción.
    fotos_backend: Literal["local", "r2"] = "local"
    # Solo con `local`. Las ofertas viven 24 h: basta el directorio temporal.
    fotos_dir: str = str(Path(tempfile.gettempdir()) / "radarofertas-fotos")
    # Prefijo de la dirección pública de cada foto (url_publica). En producción,
    # la dirección pública del bucket de R2.
    fotos_url_base: str = "http://localhost:8000/ofertas/fotos"
    # Solo con `r2`. Las claves son secretas: nunca en el repositorio.
    r2_endpoint_url: str = ""
    r2_bucket: str = ""
    r2_access_key_id: str = ""
    r2_secret_access_key: str = ""
    # Purga (especificación 009). Token con que el workflow de GitHub Actions
    # llama a /purga, y el que Vercel envía en su cron diario. Sin valor por
    # defecto: si faltan los dos, /purga responde 503.
    purga_token: str = ""
    cron_secret: str = ""

    @property
    def cors_origins_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
