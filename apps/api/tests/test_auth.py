"""Integración de registro, sesión y cuenta propia (RF-14).

Contrato en specs/001-cuentas-sesion/contracts/auth.openapi.yaml.
"""

import logging
from datetime import datetime, timedelta, timezone

from app.seguridad import emitir_token

from .conftest import PASSWORD

REGISTRO = {
    "email": "nueva@example.com",
    "password": "una-clave-larga",
    "acepta_terminos": True,
}


# --- POST /auth/registro (historia 1) ---------------------------------------


def test_registro_crea_la_cuenta_y_abre_la_sesion(client, bd):
    respuesta = client.post("/auth/registro", json=REGISTRO)

    assert respuesta.status_code == 201
    cuerpo = respuesta.json()
    assert cuerpo["token"]
    assert cuerpo["cuenta"]["email"] == "nueva@example.com"
    assert cuerpo["cuenta"]["rol"] == "usuario"
    assert cuerpo["cuenta"]["estado"] == "activo"

    expira = datetime.fromisoformat(cuerpo["expira_en"])
    en_siete_dias = datetime.now(timezone.utc) + timedelta(days=7)
    assert abs(expira - en_siete_dias) < timedelta(minutes=1)


def test_registro_guarda_solo_correo_y_hash(client, bd):
    client.post("/auth/registro", json={**REGISTRO, "email": "  Nueva@Example.com "})

    filas = bd.execute("select * from usuario").fetchall()
    assert len(filas) == 1
    fila = filas[0]
    assert set(fila) == {"id", "email", "password_hash", "rol", "estado", "created_at"}
    assert fila["email"] == "nueva@example.com"
    assert fila["password_hash"].startswith("$argon2id$")
    assert REGISTRO["password"] not in fila["password_hash"]


def test_registro_con_el_mismo_correo_en_mayusculas_responde_409(client, bd):
    assert client.post("/auth/registro", json=REGISTRO).status_code == 201

    respuesta = client.post(
        "/auth/registro", json={**REGISTRO, "email": "NUEVA@EXAMPLE.COM"}
    )

    assert respuesta.status_code == 409
    assert "Inicia sesión" in respuesta.json()["detail"]
    assert bd.execute("select count(*) as n from usuario").fetchone()["n"] == 1


def test_registro_sin_aceptar_los_terminos_responde_422(client, bd):
    datos = {**REGISTRO, "acepta_terminos": False}
    respuesta = client.post("/auth/registro", json=datos)

    assert respuesta.status_code == 422
    assert bd.execute("select count(*) as n from usuario").fetchone()["n"] == 0


def test_registro_con_password_de_7_caracteres_responde_422(client, bd):
    respuesta = client.post("/auth/registro", json={**REGISTRO, "password": "1234567"})
    assert respuesta.status_code == 422


def test_registro_con_password_de_129_caracteres_responde_422(client, bd):
    respuesta = client.post("/auth/registro", json={**REGISTRO, "password": "x" * 129})
    assert respuesta.status_code == 422


def test_registro_con_correo_mal_formado_responde_422(client, bd):
    respuesta = client.post("/auth/registro", json={**REGISTRO, "email": "sin-arroba"})
    assert respuesta.status_code == 422


# --- POST /auth/sesion (historia 2) -----------------------------------------


def test_sesion_con_credenciales_correctas(client, crear_cuenta):
    cuenta = crear_cuenta()

    respuesta = client.post(
        "/auth/sesion", json={"email": cuenta["email"], "password": PASSWORD}
    )

    assert respuesta.status_code == 200
    assert respuesta.json()["token"]
    assert respuesta.json()["cuenta"]["id"] == str(cuenta["id"])


def test_sesion_acepta_el_correo_con_mayusculas_y_espacios(client, crear_cuenta):
    crear_cuenta(email="persona@example.com")

    respuesta = client.post(
        "/auth/sesion", json={"email": "  Persona@Example.COM ", "password": PASSWORD}
    )

    assert respuesta.status_code == 200


def test_sesion_responde_igual_si_falla_el_correo_o_la_password(client, crear_cuenta):
    cuenta = crear_cuenta()

    mala_password = client.post(
        "/auth/sesion", json={"email": cuenta["email"], "password": "otra-clave"}
    )
    correo_inexistente = client.post(
        "/auth/sesion", json={"email": "nadie@example.com", "password": PASSWORD}
    )

    assert mala_password.status_code == 401
    assert correo_inexistente.status_code == 401
    assert mala_password.json() == correo_inexistente.json()


def test_una_cuenta_suspendida_puede_iniciar_sesion(client, crear_cuenta):
    """La suspensión impide publicar (RF-13), no mirar ni entrar."""
    cuenta = crear_cuenta(estado="suspendido")

    respuesta = client.post(
        "/auth/sesion", json={"email": cuenta["email"], "password": PASSWORD}
    )

    assert respuesta.status_code == 200
    assert respuesta.json()["cuenta"]["estado"] == "suspendido"


# --- GET /auth/yo (historia 3) ----------------------------------------------


def test_yo_devuelve_la_cuenta_de_la_sesion(client, crear_cuenta):
    cuenta = crear_cuenta(rol="moderador")

    respuesta = client.get("/auth/yo", headers=cuenta["cabeceras"])

    assert respuesta.status_code == 200
    assert respuesta.json() == {
        "id": str(cuenta["id"]),
        "email": cuenta["email"],
        "rol": "moderador",
        "estado": "activo",
        "advertencias": 0,
        "suspendida_hasta": None,
    }


def test_yo_sin_cabecera_responde_401(client, bd):
    assert client.get("/auth/yo").status_code == 401


def test_yo_con_token_adulterado_responde_401(client, crear_cuenta):
    cuenta = crear_cuenta()
    token = cuenta["token"]
    adulterado = token[:-1] + ("A" if token[-1] != "A" else "B")

    cabeceras = {"Authorization": f"Bearer {adulterado}"}
    respuesta = client.get("/auth/yo", headers=cabeceras)

    assert respuesta.status_code == 401


def test_yo_con_token_vencido_responde_401(client, crear_cuenta):
    cuenta = crear_cuenta()
    hace_ocho_dias = datetime.now(timezone.utc) - timedelta(days=8)
    vencido, _ = emitir_token(cuenta["id"], ahora=hace_ocho_dias)

    respuesta = client.get("/auth/yo", headers={"Authorization": f"Bearer {vencido}"})

    assert respuesta.status_code == 401


def test_lo_publico_no_pide_cuenta(client):
    assert client.get("/health").status_code == 200


# --- Logs (constitución II; RNF-M-3) ----------------------------------------


def test_los_logs_no_contienen_correo_password_ni_token(client, bd, caplog):
    with caplog.at_level(logging.DEBUG):
        registro = client.post("/auth/registro", json=REGISTRO)
        token = registro.json()["token"]
        client.post(
            "/auth/sesion",
            json={"email": REGISTRO["email"], "password": REGISTRO["password"]},
        )
        client.post(
            "/auth/sesion", json={"email": REGISTRO["email"], "password": "otra-clave"}
        )
        client.get("/auth/yo", headers={"Authorization": f"Bearer {token}"})

    assert caplog.text
    assert REGISTRO["email"] not in caplog.text
    assert REGISTRO["password"] not in caplog.text
    assert "otra-clave" not in caplog.text
    assert token not in caplog.text
