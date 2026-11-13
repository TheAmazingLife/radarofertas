"""Acceso a PostgreSQL + PostGIS.

La API es serverless y sin estado: se abre una conexión por solicitud.
Las consultas van siempre parametrizadas (RNF-S-5); nunca se concatena texto
del usuario en el SQL.

    with conexion() as conn:
        fila = conn.execute(
            "select id from usuario where lower(email) = lower(%s)", (email,)
        ).fetchone()
"""

from collections.abc import Iterator
from contextlib import contextmanager

import psycopg
from psycopg.rows import dict_row

from app.config import get_settings


@contextmanager
def conexion() -> Iterator[psycopg.Connection]:
    with psycopg.connect(get_settings().database_url, row_factory=dict_row) as conn:
        yield conn
