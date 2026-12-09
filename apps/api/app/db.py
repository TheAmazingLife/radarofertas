"""Acceso a PostgreSQL + PostGIS.

La API es serverless y sin estado: se abre una conexión por solicitud.
En Supabase la conexión pasa por el pooler en modo transacción (puerto 6543),
que no admite sentencias preparadas: por eso `prepare_threshold=None`
(ADR-001, consecuencia negativa 2). `connect_timeout` evita que una base que no
responde retenga la función hasta su tiempo máximo (specs/009, purga).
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
    with psycopg.connect(
        get_settings().database_url,
        row_factory=dict_row,
        prepare_threshold=None,
        connect_timeout=10,
    ) as conn:
        yield conn
