import json
import logging

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_responde_ok():
    respuesta = client.get("/health")
    assert respuesta.status_code == 200
    assert respuesta.json() == {"status": "ok"}
    assert respuesta.headers["X-Request-Id"]


def test_el_log_no_incluye_la_cadena_de_consulta(caplog):
    """RNF-M-3 y P-37: la posición de quien consulta no llega a los logs."""
    with caplog.at_level(logging.INFO, logger="radarofertas.solicitudes"):
        client.get("/health?lat=-36.827&lon=-73.050")

    linea = json.loads(caplog.records[-1].getMessage())
    assert set(linea) == {"id", "metodo", "ruta", "codigo", "latencia_ms"}
    assert linea["ruta"] == "/health"
    assert linea["codigo"] == 200
    assert "-36.827" not in caplog.text
