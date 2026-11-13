"""Integración de las dependencias de identidad (contracts/identidad.md).

Usa dos rutas montadas solo aquí: una exige cuenta activa y otra, moderador.
"""

import pytest
from fastapi import Depends, FastAPI
from fastapi.testclient import TestClient

from app.identidad import Cuenta, cuenta_activa, moderador

app_de_prueba = FastAPI()


@app_de_prueba.get("/solo-activas")
def solo_activas(cuenta: Cuenta = Depends(cuenta_activa)) -> dict:
    return {"id": str(cuenta.id), "rol": cuenta.rol, "estado": cuenta.estado}


@app_de_prueba.get("/solo-moderadores")
def solo_moderadores(cuenta: Cuenta = Depends(moderador)) -> dict:
    return {"id": str(cuenta.id)}


@pytest.fixture
def cliente() -> TestClient:
    return TestClient(app_de_prueba)


def test_sin_token_responde_401(cliente):
    assert cliente.get("/solo-activas").status_code == 401
    assert cliente.get("/solo-moderadores").status_code == 401


def test_con_token_invalido_responde_401(cliente):
    respuesta = cliente.get(
        "/solo-activas", headers={"Authorization": "Bearer no-es-un-token"}
    )
    assert respuesta.status_code == 401


def test_cuenta_activa_pasa_y_recibe_sus_datos(cliente, crear_cuenta):
    cuenta = crear_cuenta()
    respuesta = cliente.get("/solo-activas", headers=cuenta["cabeceras"])
    assert respuesta.status_code == 200
    assert respuesta.json() == {
        "id": str(cuenta["id"]),
        "rol": "usuario",
        "estado": "activo",
    }


def test_rol_usuario_no_entra_a_la_ruta_de_moderador(cliente, crear_cuenta):
    cuenta = crear_cuenta()
    respuesta = cliente.get("/solo-moderadores", headers=cuenta["cabeceras"])
    assert respuesta.status_code == 403


def test_moderador_entra_a_la_ruta_de_moderador(cliente, crear_cuenta):
    cuenta = crear_cuenta(rol="moderador")
    respuesta = cliente.get("/solo-moderadores", headers=cuenta["cabeceras"])
    assert respuesta.status_code == 200


def test_la_suspension_rige_con_el_mismo_token(cliente, crear_cuenta, bd):
    """FR-008: el estado se consulta en cada solicitud (quickstart, paso 10)."""
    cuenta = crear_cuenta()
    assert cliente.get("/solo-activas", headers=cuenta["cabeceras"]).status_code == 200

    bd.execute(
        "update usuario set estado = 'suspendido' where id = %s", (cuenta["id"],)
    )

    assert cliente.get("/solo-activas", headers=cuenta["cabeceras"]).status_code == 403


def test_el_cambio_de_rol_rige_con_el_mismo_token(cliente, crear_cuenta, bd):
    """Quickstart, paso 11."""
    cuenta = crear_cuenta()
    assert (
        cliente.get("/solo-moderadores", headers=cuenta["cabeceras"]).status_code == 403
    )

    bd.execute("update usuario set rol = 'moderador' where id = %s", (cuenta["id"],))

    assert (
        cliente.get("/solo-moderadores", headers=cuenta["cabeceras"]).status_code == 200
    )


def test_moderador_suspendido_no_puede_revisar(cliente, crear_cuenta):
    cuenta = crear_cuenta(rol="moderador", estado="suspendido")
    respuesta = cliente.get("/solo-moderadores", headers=cuenta["cabeceras"])
    assert respuesta.status_code == 403


def test_cuenta_borrada_con_token_vigente_responde_401(cliente, crear_cuenta, bd):
    cuenta = crear_cuenta()
    bd.execute("delete from usuario where id = %s", (cuenta["id"],))
    assert cliente.get("/solo-activas", headers=cuenta["cabeceras"]).status_code == 401
