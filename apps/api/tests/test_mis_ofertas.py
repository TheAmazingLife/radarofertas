"""Mis publicaciones (specs/012-mis-publicaciones, contracts/mis-ofertas.openapi.yaml).

Las pruebas sin base (401 y 503) corren siempre. Las de integración usan la
base PostGIS real (migraciones 0001 a 0004): en local se omiten sin
`docker compose up db` y en el CI corren siempre.
"""

import logging
from uuid import uuid4

import psycopg
import pytest

from app import fotos
from app.identidad import Cuenta, cuenta_actual
from app.main import app
from app.routers import mis_ofertas

PLAZA = {"lat": -36.827, "lon": -73.0503}  # Plaza de la Independencia
RUTA = "/cuenta/ofertas"

CAMPOS = {
    "id",
    "descripcion",
    "categoria",
    "foto_url",
    "lat",
    "lon",
    "estado",
    "en_revision",
    "vigente",
    "created_at",
    "expires_at",
}


@pytest.fixture
def autora(crear_cuenta):
    return crear_cuenta(email="autora@example.com")


@pytest.fixture
def sembrar(bd):
    """Inserta una oferta de `cuenta` creada hace `horas` horas."""

    def _sembrar(
        cuenta: dict,
        estado: str = "aprobada",
        horas: float = 0,
        descripcion: str = "Pan amasado 2x1",
        revision_pendiente: bool = False,
    ) -> dict:
        clave = fotos.nueva_clave("image/jpeg")
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, created_at, expires_at, revision_pendiente) "
            "values (%(desc)s, "
            "ST_SetSRID(ST_MakePoint(%(lon)s, %(lat)s), 4326)::geography, "
            "%(clave)s, %(estado)s, 4, %(user)s, "
            "now() - make_interval(secs => %(seg)s), "
            "now() - make_interval(secs => %(seg)s) + interval '24 hours', "
            "%(revision)s) returning id",
            {
                "desc": descripcion,
                "lon": PLAZA["lon"],
                "lat": PLAZA["lat"],
                "clave": clave,
                "estado": estado,
                "user": cuenta["id"],
                "seg": horas * 3600,
                "revision": revision_pendiente,
            },
        ).fetchone()
        return {"id": str(fila["id"]), "clave": clave}

    return _sembrar


def ids(respuesta) -> list[str]:
    return [oferta["id"] for oferta in respuesta.json()]


# --- Sin base de datos ---------------------------------------------------------


def test_sin_sesion_recibe_401(client):
    respuesta = client.get(RUTA)

    assert respuesta.status_code == 401
    assert respuesta.json() == {"detail": "Inicia sesión para continuar."}


def test_un_token_no_valido_recibe_401(client):
    respuesta = client.get(RUTA, headers={"Authorization": "Bearer no-es-un-token"})

    assert respuesta.status_code == 401


def test_si_la_base_falla_responde_503_sin_datos_de_la_cuenta(
    client, monkeypatch, caplog
):
    cuenta = Cuenta(id=uuid4(), rol="usuario", estado="activo")

    def _base_caida():
        raise psycopg.OperationalError("conexión rechazada")

    monkeypatch.setattr(mis_ofertas, "conexion", _base_caida)
    app.dependency_overrides[cuenta_actual] = lambda: cuenta
    try:
        with caplog.at_level(logging.INFO):
            respuesta = client.get(RUTA)
    finally:
        app.dependency_overrides.pop(cuenta_actual, None)

    assert respuesta.status_code == 503
    assert respuesta.json() == {
        "detail": "No pudimos cargar tus publicaciones. Inténtalo de nuevo."
    }
    assert str(cuenta.id) not in caplog.text


# --- Escenario 1: la cuenta ve sus ofertas en cualquier estado -----------------


def test_devuelve_las_ofertas_propias_en_los_cuatro_estados(client, autora, sembrar):
    creadas = {
        estado: sembrar(autora, estado=estado)["id"]
        for estado in ("pendiente", "aprobada", "rechazada", "oculta")
    }

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert respuesta.status_code == 200
    estados = {oferta["id"]: oferta["estado"] for oferta in respuesta.json()}
    assert estados == {id_: estado for estado, id_ in creadas.items()}


def test_no_devuelve_ofertas_de_otras_cuentas(client, crear_cuenta, autora, sembrar):
    otra = crear_cuenta(email="otra@example.com")
    propia = sembrar(autora)["id"]
    sembrar(otra)
    sembrar(otra, estado="pendiente")

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert ids(respuesta) == [propia]


def test_sin_ofertas_devuelve_una_lista_vacia(client, autora):
    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert respuesta.status_code == 200
    assert respuesta.json() == []


def test_ordena_de_la_mas_reciente_a_la_mas_antigua(client, autora, sembrar):
    antigua = sembrar(autora, horas=5)["id"]
    reciente = sembrar(autora, horas=0)["id"]
    media = sembrar(autora, horas=2)["id"]

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert ids(respuesta) == [reciente, media, antigua]


def test_cada_oferta_trae_los_campos_del_contrato(client, autora, sembrar):
    sembrada = sembrar(autora, descripcion="Leche a $790")

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert respuesta.headers["Cache-Control"] == "no-store"
    [oferta] = respuesta.json()
    assert set(oferta) == CAMPOS
    assert oferta["id"] == sembrada["id"]
    assert oferta["descripcion"] == "Leche a $790"
    assert set(oferta["categoria"]) == {"id", "nombre", "icono_slug"}
    assert oferta["categoria"]["id"] == 4
    assert oferta["foto_url"] == fotos.url_publica(sembrada["clave"])
    assert oferta["lat"] == pytest.approx(PLAZA["lat"])
    assert oferta["lon"] == pytest.approx(PLAZA["lon"])
    assert oferta["vigente"] is True
    assert oferta["en_revision"] is False


def test_no_expone_datos_de_otras_cuentas(client, crear_cuenta, autora, sembrar, bd):
    """Ni quién moderó ni quién reportó (FR-006; constitución II)."""
    moderadora = crear_cuenta(email="moderadora@example.com", rol="moderador")
    quien_reporta = crear_cuenta(email="reporta@example.com")
    oferta = sembrar(autora, estado="oculta")["id"]
    bd.execute(
        "update oferta set revisado_por = %s, revisado_at = now(), n_reportes = 1 "
        "where id = %s",
        (moderadora["id"], oferta),
    )
    bd.execute(
        "insert into reporte (user_id, oferta_id, motivo) values (%s, %s, 'spam')",
        (quien_reporta["id"], oferta),
    )

    texto = client.get(RUTA, headers=autora["cabeceras"]).text

    for dato in (
        str(moderadora["id"]),
        moderadora["email"],
        str(quien_reporta["id"]),
        quien_reporta["email"],
        str(autora["id"]),
        "spam",
    ):
        assert dato not in texto


# --- Escenario 2: oculta y en revisión -----------------------------------------


def test_marca_en_revision_solo_la_oculta_que_espera_al_moderador(
    client, autora, sembrar
):
    en_revision = sembrar(autora, estado="oculta", revision_pendiente=True)["id"]
    oculta = sembrar(autora, estado="oculta")["id"]
    # Restaurada por el moderador: la marca ya no rige aunque quedara en true.
    aprobada = sembrar(autora, estado="aprobada", revision_pendiente=True)["id"]

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    marcas = {oferta["id"]: oferta["en_revision"] for oferta in respuesta.json()}
    assert marcas == {en_revision: True, oculta: False, aprobada: False}


# --- Escenario 3: vencidas y purga ---------------------------------------------


def test_una_vencida_que_la_purga_no_borro_viene_como_no_vigente(
    client, autora, sembrar
):
    vencida = sembrar(autora, horas=24.5)["id"]

    [oferta] = client.get(RUTA, headers=autora["cabeceras"]).json()

    assert oferta["id"] == vencida
    assert oferta["vigente"] is False


def test_no_devuelve_ofertas_de_mas_de_25_horas_aunque_sigan_en_la_base(
    client, autora, sembrar
):
    sembrar(autora, horas=25.5)
    sembrar(autora, estado="rechazada", horas=30)
    reciente = sembrar(autora, horas=1)["id"]

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert ids(respuesta) == [reciente]


def test_una_oferta_purgada_deja_de_aparecer(client, autora, sembrar, bd):
    oferta = sembrar(autora)["id"]
    bd.execute("delete from oferta where id = %s", (oferta,))

    assert client.get(RUTA, headers=autora["cabeceras"]).json() == []


# --- Escenario 4: cuenta suspendida y moderadora -------------------------------


def test_una_cuenta_suspendida_tambien_ve_sus_ofertas(client, crear_cuenta, sembrar):
    suspendida = crear_cuenta(email="suspendida@example.com", estado="suspendido")
    oferta = sembrar(suspendida, estado="pendiente")["id"]

    respuesta = client.get(RUTA, headers=suspendida["cabeceras"])

    assert respuesta.status_code == 200
    assert ids(respuesta) == [oferta]


def test_una_cuenta_suspendida_por_advertencias_tambien_las_ve(
    client, autora, sembrar, bd
):
    bd.execute(
        "insert into evento_emisor (user_id, tipo) values (%s, 'suspension')",
        (autora["id"],),
    )
    oferta = sembrar(autora, estado="oculta")["id"]

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    assert respuesta.status_code == 200
    assert ids(respuesta) == [oferta]


def test_una_moderadora_ve_solo_las_suyas(client, crear_cuenta, autora, sembrar):
    moderadora = crear_cuenta(email="moderadora@example.com", rol="moderador")
    sembrar(autora, estado="pendiente")
    propia = sembrar(moderadora)["id"]

    respuesta = client.get(RUTA, headers=moderadora["cabeceras"])

    assert ids(respuesta) == [propia]


# --- Tope ----------------------------------------------------------------------


def test_respeta_el_tope_de_ofertas_por_respuesta(client, autora, bd):
    bd.execute(
        "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
        "categoria_id, user_id, created_at, expires_at) "
        "select 'Oferta ' || n, "
        "ST_SetSRID(ST_MakePoint(%(lon)s, %(lat)s), 4326)::geography, "
        "'clave' || n || '.jpg', 'aprobada', 4, %(user)s, "
        "now() - make_interval(secs => n), "
        "now() - make_interval(secs => n) + interval '24 hours' "
        "from generate_series(1, %(total)s) as n",
        {
            "lon": PLAZA["lon"],
            "lat": PLAZA["lat"],
            "user": autora["id"],
            "total": mis_ofertas.MAXIMO_MIS_OFERTAS + 1,
        },
    )

    respuesta = client.get(RUTA, headers=autora["cabeceras"])

    ofertas = respuesta.json()
    assert len(ofertas) == mis_ofertas.MAXIMO_MIS_OFERTAS
    # Queda fuera la más antigua.
    assert ofertas[-1]["descripcion"] == f"Oferta {mis_ofertas.MAXIMO_MIS_OFERTAS}"
