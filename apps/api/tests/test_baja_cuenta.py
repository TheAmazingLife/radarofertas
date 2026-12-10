"""Baja voluntaria de cuenta (specs/011-baja-cuenta, contracts/cuenta.openapi.yaml).

Las de integración usan la base PostGIS real (migraciones 0001 a 0004): en
local se omiten sin base y en el CI corren siempre. Las fotos van a un
directorio temporal. Las unitarias de `baja.py` usan una conexión falsa.
"""

import logging
import threading
import time
import uuid

import psycopg
import pytest
from psycopg.rows import dict_row

from app import baja, control_cuenta, fotos
from app.config import get_settings
from app.db import conexion
from app.identidad import Cuenta, cuenta_actual
from app.main import app
from app.routers import cuenta as ruta_cuenta

from .conftest import PASSWORD

PLAZA = (-73.0503, -36.827)
SIN_SESION = {"detail": "Inicia sesión para continuar."}


@pytest.fixture
def almacen(tmp_path):
    reemplazo = fotos.AlmacenLocal(tmp_path / "fotos")
    app.dependency_overrides[ruta_cuenta.almacen_de_baja] = lambda: reemplazo
    yield reemplazo
    app.dependency_overrides.pop(ruta_cuenta.almacen_de_baja, None)


@pytest.fixture
def sembrar(bd, almacen):
    """Inserta una oferta de `autor`, con su foto en el almacén."""

    def _sembrar(autor: dict, estado: str = "aprobada", revisor=None) -> dict:
        clave = fotos.nueva_clave("image/jpeg")
        almacen.guardar(clave, b"\xff\xd8\xff", "image/jpeg")
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, expires_at, revisado_por, revisado_at) values "
            "('Yogur a 300', ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, "
            "%s, %s, 5, %s, now() + interval '24 hours', %s, "
            "case when %s::uuid is null then null else now() end) returning id",
            (*PLAZA, clave, estado, autor["id"], revisor, revisor),
        ).fetchone()
        return {"id": fila["id"], "clave": clave}

    return _sembrar


def dar_de_baja(client, cuenta: dict, password: str = PASSWORD):
    return client.request(
        "DELETE",
        "/auth/cuenta",
        json={"password": password},
        headers=cuenta["cabeceras"],
    )


def contar(bd, tabla: str, user_id=None) -> int:
    if user_id is None:
        return bd.execute(f"select count(*) as n from {tabla}").fetchone()["n"]
    return bd.execute(
        f"select count(*) as n from {tabla} where user_id = %s", (user_id,)
    ).fetchone()["n"]


def foto_existe(almacen, oferta) -> bool:
    return (almacen.directorio / oferta["clave"]).exists()


def votar(bd, cuenta: dict, oferta: dict) -> None:
    bd.execute(
        "insert into reporte (user_id, oferta_id, motivo) values (%s, %s, 'spam')",
        (cuenta["id"], oferta["id"]),
    )
    bd.execute(
        "insert into confirmacion (user_id, oferta_id) values (%s, %s)",
        (cuenta["id"], oferta["id"]),
    )


def evento(bd, cuenta: dict, tipo: str) -> None:
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, clock_timestamp(), %s)",
        (cuenta["id"], tipo),
    )


# --- Historia 1: eliminar mi cuenta -----------------------------------------


def test_la_baja_borra_la_cuenta_y_todo_lo_suyo(
    client, bd, crear_cuenta, almacen, sembrar
):
    persona = crear_cuenta()
    otra = crear_cuenta(email="otra@example.com")
    suyas = [
        sembrar(persona, estado)
        for estado in ("pendiente", "aprobada", "rechazada", "oculta")
    ]
    ajena = sembrar(otra)
    votar(bd, persona, ajena)  # sus votos sobre una oferta ajena
    votar(bd, otra, suyas[1])  # votos ajenos sobre una oferta suya
    evento(bd, persona, "publicacion")
    evento(bd, persona, "advertencia")

    respuesta = dar_de_baja(client, persona)

    assert respuesta.status_code == 204
    assert respuesta.content == b""
    assert bd.execute(
        "select 1 from usuario where id = %s", (persona["id"],)
    ).fetchone() is None
    for tabla in ("oferta", "reporte", "confirmacion", "evento_emisor"):
        assert contar(bd, tabla, persona["id"]) == 0, tabla
    assert not any(foto_existe(almacen, oferta) for oferta in suyas)
    # Los votos ajenos sobre sus ofertas caen con la oferta.
    assert contar(bd, "reporte") == 0
    assert contar(bd, "confirmacion") == 0


def test_la_baja_no_toca_lo_ajeno(client, bd, crear_cuenta, almacen, sembrar):
    persona = crear_cuenta()
    otra = crear_cuenta(email="otra@example.com")
    sembrar(persona)
    ajena = sembrar(otra)
    evento(bd, otra, "publicacion")

    assert dar_de_baja(client, persona).status_code == 204

    assert contar(bd, "usuario") == 1
    assert contar(bd, "oferta", otra["id"]) == 1
    assert contar(bd, "evento_emisor", otra["id"]) == 1
    assert foto_existe(almacen, ajena)


def test_la_baja_quita_la_oferta_de_las_consultas_publicas(
    client, bd, crear_cuenta, almacen, sembrar
):
    persona = crear_cuenta()
    oferta = sembrar(persona)
    assert client.get(f"/ofertas/{oferta['id']}").status_code == 200

    dar_de_baja(client, persona)

    assert client.get(f"/ofertas/{oferta['id']}").status_code == 404


def test_tras_la_baja_el_token_anterior_no_sirve(client, bd, crear_cuenta, almacen):
    persona = crear_cuenta()
    assert dar_de_baja(client, persona).status_code == 204

    assert client.get("/auth/yo", headers=persona["cabeceras"]).status_code == 401
    datos = {"descripcion": "x", "categoria_id": "5", "lat": PLAZA[1], "lon": PLAZA[0]}
    publicar = client.post(
        "/ofertas",
        data=datos,
        files={"foto": ("f.jpg", b"\xff\xd8\xff" + b"\x00" * 64, "image/jpeg")},
        headers=persona["cabeceras"],
    )
    assert publicar.status_code == 401
    otra_vez = dar_de_baja(client, persona)
    assert otra_vez.status_code == 401
    assert otra_vez.json() == SIN_SESION


def test_tras_la_baja_el_correo_queda_libre(client, bd, crear_cuenta, almacen):
    persona = crear_cuenta()
    dar_de_baja(client, persona)

    sesion = client.post(
        "/auth/sesion", json={"email": persona["email"], "password": PASSWORD}
    )
    assert sesion.status_code == 401
    assert sesion.json() == {"detail": "El correo o la contraseña no son correctos."}

    registro = client.post(
        "/auth/registro",
        json={"email": persona["email"], "password": PASSWORD, "acepta_terminos": True},
    )
    assert registro.status_code == 201
    nueva = registro.json()["cuenta"]
    assert nueva["id"] != str(persona["id"])
    assert nueva["advertencias"] == 0
    # El token viejo lleva el id anterior: sigue sin servir.
    assert client.get("/auth/yo", headers=persona["cabeceras"]).status_code == 401


def test_el_log_de_la_baja_no_identifica_la_cuenta(
    client, bd, crear_cuenta, almacen, sembrar, caplog
):
    persona = crear_cuenta(email="secreta@example.com")
    sembrar(persona)

    with caplog.at_level(logging.DEBUG):
        assert dar_de_baja(client, persona).status_code == 204

    assert '"evento": "baja_cuenta"' in caplog.text
    assert '"ofertas": 1' in caplog.text
    for dato in (persona["email"], str(persona["id"]), persona["token"], PASSWORD):
        assert dato not in caplog.text


# --- Historia 2: confirmar con la contraseña ---------------------------------


def test_con_password_errada_responde_401_y_no_borra_nada(
    client, bd, crear_cuenta, almacen, sembrar
):
    persona = crear_cuenta()
    oferta = sembrar(persona)
    evento(bd, persona, "publicacion")

    respuesta = dar_de_baja(client, persona, password="otra-clave-cualquiera")

    assert respuesta.status_code == 401
    assert respuesta.json() == {"detail": "La contraseña no es correcta."}
    assert contar(bd, "usuario") == 1
    assert contar(bd, "oferta", persona["id"]) == 1
    assert contar(bd, "evento_emisor", persona["id"]) == 1
    assert foto_existe(almacen, oferta)
    # La sesión sigue sirviendo.
    assert client.get("/auth/yo", headers=persona["cabeceras"]).status_code == 200


def test_sin_sesion_responde_401(client, bd, crear_cuenta, almacen):
    crear_cuenta()
    respuesta = client.request("DELETE", "/auth/cuenta", json={"password": PASSWORD})

    assert respuesta.status_code == 401
    assert contar(bd, "usuario") == 1


@pytest.mark.parametrize("cuerpo", [{}, {"password": ""}, {"password": "x" * 129}])
def test_sin_password_valida_responde_422(client, bd, crear_cuenta, almacen, cuerpo):
    persona = crear_cuenta()
    respuesta = client.request(
        "DELETE", "/auth/cuenta", json=cuerpo, headers=persona["cabeceras"]
    )

    assert respuesta.status_code == 422
    assert contar(bd, "usuario") == 1


def test_si_el_almacen_no_esta_configurado_responde_503_sin_borrar(
    client, bd, crear_cuenta, monkeypatch
):
    persona = crear_cuenta()
    monkeypatch.setattr(get_settings(), "fotos_backend", "r2")
    monkeypatch.setattr(get_settings(), "r2_bucket", "")

    respuesta = dar_de_baja(client, persona)

    assert respuesta.status_code == 503
    assert "No podemos eliminar tu cuenta" in respuesta.json()["detail"]
    assert contar(bd, "usuario") == 1


# --- Casos borde: el almacén falla -------------------------------------------


class AlmacenCaido(fotos.AlmacenLocal):
    def borrar_varias(self, claves):
        raise OSError("R2 caído (simulado)")


def test_si_el_almacen_falla_la_cuenta_se_borra_igual(
    client, bd, crear_cuenta, sembrar, almacen, caplog
):
    persona = crear_cuenta()
    oferta = sembrar(persona)
    caido = AlmacenCaido(almacen.directorio)
    app.dependency_overrides[ruta_cuenta.almacen_de_baja] = lambda: caido

    with caplog.at_level(logging.INFO):
        respuesta = dar_de_baja(client, persona)

    assert respuesta.status_code == 204
    assert contar(bd, "usuario") == 0
    assert contar(bd, "oferta") == 0
    # La foto queda huérfana: la recoge el barrido de la purga (009, D5).
    assert foto_existe(almacen, oferta)
    assert '"fotos_fallidas": 1' in caplog.text
    assert "OSError" in caplog.text


# --- Historia 3: cuentas suspendidas y moderadoras ----------------------------


def test_una_cuenta_suspendida_a_mano_puede_darse_de_baja(
    client, bd, crear_cuenta, almacen
):
    persona = crear_cuenta(estado="suspendido")

    assert dar_de_baja(client, persona).status_code == 204
    assert contar(bd, "usuario") == 0


def test_una_cuenta_suspendida_por_advertencias_puede_darse_de_baja(
    client, bd, crear_cuenta, almacen
):
    persona = crear_cuenta()
    evento(bd, persona, "suspension")
    yo = client.get("/auth/yo", headers=persona["cabeceras"]).json()
    assert yo["estado"] == "suspendido"

    assert dar_de_baja(client, persona).status_code == 204
    assert contar(bd, "usuario") == 0
    assert contar(bd, "evento_emisor") == 0


def test_la_unica_moderadora_puede_darse_de_baja_y_lo_revisado_se_conserva(
    client, bd, crear_cuenta, almacen, sembrar
):
    moderadora = crear_cuenta(email="mod@example.com", rol="moderador")
    autora = crear_cuenta(email="autora@example.com")
    revisada = sembrar(autora, "aprobada", revisor=moderadora["id"])

    assert dar_de_baja(client, moderadora).status_code == 204

    fila = bd.execute(
        "select revisado_por, revisado_at from oferta where id = %s",
        (revisada["id"],),
    ).fetchone()
    assert fila["revisado_por"] is None
    assert fila["revisado_at"] is not None
    assert foto_existe(almacen, revisada)
    assert contar(bd, "usuario", None) == 1


# --- Carrera con una publicación de la misma cuenta ---------------------------


def test_una_publicacion_en_curso_no_deja_su_foto(bd, crear_cuenta, almacen):
    """La baja espera a la publicación que tiene la cuenta bloqueada y borra su foto.

    Sin el `for update` de la baja, la oferta caía por cascada al borrar la
    cuenta y su foto quedaba en el almacén hasta el barrido de huérfanas.
    """
    persona = crear_cuenta()
    clave = fotos.nueva_clave("image/jpeg")
    almacen.guardar(clave, b"\xff\xd8\xff", "image/jpeg")

    # Una publicación a medio camino, como `_insertar` de ofertas.py.
    publicacion = psycopg.connect(get_settings().database_url, row_factory=dict_row)
    control_cuenta.bloquear_cuenta(publicacion, persona["id"])
    publicacion.execute(
        "insert into oferta (descripcion, ubicacion, imagen_key, categoria_id, "
        "user_id, expires_at) values ('Queso a 2 lucas', "
        "ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, %s, 5, %s, "
        "now() + interval '24 hours')",
        (*PLAZA, clave, persona["id"]),
    )

    resultados = []

    def dar_baja():
        with conexion() as conn:
            resultados.append(baja.dar_de_baja(conn, almacen, persona["id"]))

    hilo = threading.Thread(target=dar_baja)
    hilo.start()
    try:
        time.sleep(0.5)
        assert hilo.is_alive()  # espera el bloqueo de la cuenta
        publicacion.commit()
    finally:
        publicacion.close()  # si algo falló, deshace y suelta el bloqueo
        hilo.join(timeout=10)

    assert resultados == [baja.Resultado(ofertas=1, fotos_fallidas=0)]
    assert contar(bd, "oferta") == 0
    assert contar(bd, "usuario") == 0
    assert not (almacen.directorio / clave).exists()


# --- Base caída (sin base: se reemplazan la sesión y la conexión) ------------


def test_si_la_base_falla_responde_503_y_el_log_solo_trae_el_tipo(
    client, monkeypatch, tmp_path, caplog
):
    def _base_caida(*args, **kwargs):
        raise psycopg.OperationalError("base caída con datos (simulada)")

    cuenta = Cuenta(id=uuid.uuid4(), rol="usuario", estado="activo")
    app.dependency_overrides[cuenta_actual] = lambda: cuenta
    app.dependency_overrides[ruta_cuenta.almacen_de_baja] = (
        lambda: fotos.AlmacenLocal(tmp_path)
    )
    monkeypatch.setattr(ruta_cuenta, "conexion", _base_caida)
    try:
        with caplog.at_level(logging.INFO):
            respuesta = client.request(
                "DELETE", "/auth/cuenta", json={"password": PASSWORD}
            )
    finally:
        app.dependency_overrides.pop(cuenta_actual, None)
        app.dependency_overrides.pop(ruta_cuenta.almacen_de_baja, None)

    assert respuesta.status_code == 503
    assert respuesta.json() == {"detail": ruta_cuenta.NO_DISPONIBLE}
    assert "OperationalError" in caplog.text
    assert "datos (simulada)" not in caplog.text
    assert str(cuenta.id) not in caplog.text


# --- Unitarias de baja.py (sin base) -----------------------------------------


class ConexionFalsa:
    """Imita lo que `dar_de_baja` usa de psycopg: execute, commit y rollback.

    `borradas` es lo que ve el `delete … returning` una vez bloqueada la cuenta:
    incluye lo que otra transacción publicó mientras la baja esperaba el bloqueo.
    """

    def __init__(self, leidas, borradas, cuenta_existe=True):
        self.leidas = leidas
        self.borradas = borradas
        self.cuenta_existe = cuenta_existe
        self.commits = 0
        self.rollbacks = 0
        self.sentencias = []

    def execute(self, sql, parametros=None):
        self.sentencias.append(sql)
        if sql.startswith("select imagen_key"):
            filas = [{"imagen_key": c} for c in self.leidas]
        elif sql.startswith("delete from oferta"):
            filas = [{"imagen_key": c} for c in self.borradas]
        elif sql.startswith("select 1 from usuario"):
            assert sql.endswith("for update")
            filas = [{"?column?": 1}] if self.cuenta_existe else []
        else:
            filas = []
        return _Cursor(filas)

    def commit(self):
        self.commits += 1

    def rollback(self):
        self.rollbacks += 1


class _Cursor(list):
    def fetchone(self):
        return self[0] if self else None


class AlmacenFalso:
    def __init__(self, fallidas=(), cae=False):
        self.fallidas = set(fallidas)
        self.cae = cae
        self.llamadas = []

    def borrar_varias(self, claves):
        claves = list(claves)
        self.llamadas.append(claves)
        if self.cae:
            raise ConnectionError("sin red (simulado)")
        return self.fallidas & set(claves)


def test_borra_fotos_antes_que_filas_y_sin_transaccion_abierta():
    conn = ConexionFalsa(leidas=["a.jpg", "b.jpg"], borradas=["a.jpg", "b.jpg"])
    almacen = AlmacenFalso()

    resultado = baja.dar_de_baja(conn, almacen, uuid.uuid4())

    assert resultado == baja.Resultado(ofertas=2, fotos_fallidas=0)
    assert almacen.llamadas == [["a.jpg", "b.jpg"]]
    # Se confirmó la lectura antes de llamar al almacén, y el borrado al final.
    assert conn.commits == 2
    # La cuenta se bloquea antes de borrar sus ofertas (carrera con publicar).
    assert conn.sentencias[1].startswith("select 1 from usuario")
    assert conn.sentencias[2].startswith("delete from oferta")
    assert conn.sentencias[3].startswith("delete from usuario")


def test_borra_las_fotos_de_lo_que_aparece_tras_bloquear_la_cuenta():
    conn = ConexionFalsa(leidas=["a.jpg"], borradas=["a.jpg", "nueva.jpg"])
    almacen = AlmacenFalso()

    resultado = baja.dar_de_baja(conn, almacen, uuid.uuid4())

    assert almacen.llamadas == [["a.jpg"], ["nueva.jpg"]]
    assert resultado.ofertas == 2


def test_si_el_almacen_cae_todas_cuentan_como_fallidas_y_la_baja_sigue():
    conn = ConexionFalsa(leidas=["a.jpg", "b.jpg"], borradas=["a.jpg", "b.jpg"])

    resultado = baja.dar_de_baja(conn, AlmacenFalso(cae=True), uuid.uuid4())

    assert resultado == baja.Resultado(ofertas=2, fotos_fallidas=2)
    assert any(s.startswith("delete from usuario") for s in conn.sentencias)


def test_cuenta_las_fotos_que_el_almacen_no_pudo_borrar():
    conn = ConexionFalsa(leidas=["a.jpg", "b.jpg"], borradas=["a.jpg", "b.jpg"])

    resultado = baja.dar_de_baja(conn, AlmacenFalso(fallidas=["b.jpg"]), uuid.uuid4())

    assert resultado.fotos_fallidas == 1


def test_sin_ofertas_no_llama_al_almacen():
    almacen = AlmacenFalso()

    resultado = baja.dar_de_baja(ConexionFalsa([], []), almacen, uuid.uuid4())

    assert resultado == baja.Resultado()
    assert almacen.llamadas == []


def test_si_otra_solicitud_ya_borro_la_cuenta_devuelve_none():
    conn = ConexionFalsa(leidas=[], borradas=[], cuenta_existe=False)

    assert baja.dar_de_baja(conn, AlmacenFalso(), uuid.uuid4()) is None
    assert conn.rollbacks == 1
    assert not any(s.startswith("delete") for s in conn.sentencias)
