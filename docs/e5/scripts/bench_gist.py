"""CI-1: tiempo de la consulta de ofertas cercanas con y sin índice GiST.

Usa la misma consulta que apps/api/app/routers/consultas.py (_CONSULTA), con
ofertas sintéticas aprobadas y vigentes repartidas al azar (semilla fija) en el
rectángulo de servicio (AREA_SERVICIO). Solo contra la base local.
"""

import json
import random
import statistics
import sys
import time

import psycopg

sys.path.insert(0, sys.argv[1])  # apps/api
from app.routers.consultas import _CONSULTA, MAXIMO_OFERTAS  # noqa: E402

DSN = "postgresql://radar:radar@127.0.0.1:5432/radarofertas"
PUNTO = {"lon": -73.0503, "lat": -36.8270}  # Plaza de la Independencia
RADIO_M = 5000
REPETICIONES = 200
CALENTAMIENTO = 20


def pct(datos, p):
    datos = sorted(datos)
    k = (len(datos) - 1) * p
    i = int(k)
    j = min(i + 1, len(datos) - 1)
    return datos[i] + (datos[j] - datos[i]) * (k - i)


def medir(cur, params):
    for _ in range(CALENTAMIENTO):
        cur.execute(_CONSULTA, params)
        cur.fetchall()
    tiempos = []
    for _ in range(REPETICIONES):
        t0 = time.perf_counter()
        cur.execute(_CONSULTA, params)
        filas = cur.fetchall()
        tiempos.append((time.perf_counter() - t0) * 1000)
    cur.execute("explain (analyze, format json) " + _CONSULTA, params)
    plan = cur.fetchone()[0][0]
    texto = json.dumps(plan["Plan"])
    nodo = "Index Scan (GiST)" if "oferta_ubicacion_gist" in texto else "Seq Scan"
    return {
        "filas": len(filas),
        "p50_ms": round(statistics.median(tiempos), 3),
        "p95_ms": round(pct(tiempos, 0.95), 3),
        "plan": nodo,
        "exec_ms_explain": round(plan["Execution Time"], 3),
    }


def main():
    rnd = random.Random(20261209)
    params = {**PUNTO, "radio_m": RADIO_M, "limite": MAXIMO_OFERTAS}
    resultados = []
    with psycopg.connect(DSN, autocommit=True) as con, con.cursor() as cur:
        cur.execute(
            "insert into usuario (email, password_hash) values "
            "('bench@example.com', 'x') on conflict do nothing"
        )
        cur.execute("select id from usuario where email = 'bench@example.com'")
        uid = cur.fetchone()[0]
        cur.execute("select min(id) from categoria")
        cat = cur.fetchone()[0]
        for n in (100, 1000, 10000):
            cur.execute("delete from oferta")
            filas = [
                (
                    f"oferta sintética {i}",
                    rnd.uniform(-73.25, -72.85),
                    rnd.uniform(-37.15, -36.50),
                )
                for i in range(n)
            ]
            with cur.copy(
                "copy oferta (descripcion, ubicacion, imagen_key, estado, "
                "categoria_id, user_id, expires_at) from stdin"
            ) as cp:
                for d, lon, lat in filas:
                    cp.write_row(
                        (d, f"SRID=4326;POINT({lon} {lat})", "bench.jpg",
                         "aprobada", cat, uid, "2099-01-01T00:00:00Z")
                    )
            cur.execute("analyze oferta")
            con_idx = medir(cur, params)
            cur.execute("drop index oferta_ubicacion_gist")
            cur.execute("analyze oferta")
            sin_idx = medir(cur, params)
            cur.execute(
                "create index oferta_ubicacion_gist on oferta using gist (ubicacion)"
            )
            resultados.append({"n": n, "con_gist": con_idx, "sin_gist": sin_idx})
            print(json.dumps(resultados[-1]), flush=True)
        cur.execute("delete from oferta")
        cur.execute("delete from usuario where email = 'bench@example.com'")
    cur_version = psycopg.connect(DSN).execute("select version()").fetchone()[0]
    print(json.dumps({"postgres": cur_version}))


if __name__ == "__main__":
    main()
