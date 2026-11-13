"""Fixtures compartidos.

Las pruebas de integración usan una base PostGIS real con las migraciones
aplicadas: la de `docker compose` en local y un contenedor de servicio en CI.
Si la base no responde, en local se omiten y en CI fallan.
"""

import os

# Antes de importar la aplicación: la configuración se lee una sola vez.
os.environ.setdefault("JWT_SECRET", "clave-solo-para-pruebas-con-mas-de-32-caracteres")
os.environ.setdefault(
    "DATABASE_URL", "postgresql://radar:radar@localhost:5432/radarofertas"
)

import psycopg  # noqa: E402
import pytest  # noqa: E402
from fastapi.testclient import TestClient  # noqa: E402
from psycopg.rows import dict_row  # noqa: E402

from app.config import get_settings  # noqa: E402
from app.main import app  # noqa: E402
from app.seguridad import emitir_token, hash_password  # noqa: E402

PASSWORD = "clave-de-prueba"


@pytest.fixture
def client() -> TestClient:
    return TestClient(app)


HOSTS_DE_PRUEBA = {"localhost", "127.0.0.1", "db"}


def _conectar() -> psycopg.Connection:
    # Las pruebas vacían la tabla `usuario`: nunca deben correr contra una base
    # que no sea la local o la del CI.
    host = psycopg.conninfo.conninfo_to_dict(get_settings().database_url).get("host")
    if host not in HOSTS_DE_PRUEBA:
        pytest.exit(
            f"DATABASE_URL apunta a '{host}'. Las pruebas borran datos y solo "
            "corren contra la base local o la del CI.",
            returncode=2,
        )
    return psycopg.connect(
        get_settings().database_url,
        autocommit=True,
        row_factory=dict_row,
        connect_timeout=3,
    )


@pytest.fixture(scope="session")
def _error_de_bd() -> str | None:
    """Se comprueba una sola vez por ejecución si la base responde."""
    try:
        _conectar().close()
    except psycopg.OperationalError as error:
        return str(error)
    return None


@pytest.fixture
def bd(_error_de_bd):
    """Conexión a la base de pruebas con la tabla `usuario` vacía."""
    if _error_de_bd is not None:
        if os.environ.get("CI"):
            pytest.fail(f"La base de datos de pruebas no responde: {_error_de_bd}")
        pytest.skip("Sin base de datos: levanta `docker compose up db`")
    with _conectar() as conn:
        conn.execute("truncate table usuario cascade")
        yield conn


@pytest.fixture
def crear_cuenta(bd):
    """Crea una cuenta directamente en la base y devuelve su id y un token."""

    def _crear(
        email: str = "persona@example.com",
        rol: str = "usuario",
        estado: str = "activo",
        password: str = PASSWORD,
    ) -> dict:
        fila = bd.execute(
            "insert into usuario (email, password_hash, rol, estado) "
            "values (%s, %s, %s, %s) returning id",
            (email, hash_password(password), rol, estado),
        ).fetchone()
        token, _ = emitir_token(fila["id"])
        return {
            "id": fila["id"],
            "email": email,
            "token": token,
            "cabeceras": {"Authorization": f"Bearer {token}"},
        }

    return _crear
