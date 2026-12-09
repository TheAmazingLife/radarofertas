"""Ofertas cercanas (specs/005-mapa-lista, contracts/consultas.openapi.yaml).

Las pruebas de validación no tocan la base. Las de integración usan la base
PostGIS real (migraciones 0001 a 0003): en local se omiten sin
`docker compose up db` y en el CI corren siempre.
"""

import logging

import pytest

from app import fotos

PLAZA = {"lat": -36.827, "lon": -73.0503}  # Plaza de la Independencia
# Grados de latitud por metro, aproximado: solo sirve para ubicar las ofertas
# de prueba a distancias conocidas al norte de la plaza. Las comparaciones de
# distancia usan tolerancia.
GRADOS_POR_METRO = 1 / 111_000

CAMPOS_PUBLICOS = {
    "id",
    "descripcion",
    "categoria",
    "foto_url",
    "created_at",
    "expires_at",
    "distancia_m",
}


@pytest.fixture
def sembrar(bd, crear_cuenta):
    """Inserta ofertas al norte de la plaza, a la distancia indicada en metros."""
    cuenta = crear_cuenta()

    def _sembrar(
        metros: float,
        estado: str = "aprobada",
        vencida: bool = False,
        descripcion: str = "Oferta de prueba",
    ) -> dict:
        lat = PLAZA["lat"] + metros * GRADOS_POR_METRO
        creada = "now() - interval '25 hours'" if vencida else "now()"
        vence = (
            "now() - interval '1 hour'" if vencida else "now() + interval '24 hours'"
        )
        clave = fotos.nueva_clave("image/jpeg")
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, created_at, expires_at) values "
            "(%s, ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, %s, %s, "
            f"5, %s, {creada}, {vence}) returning id",
            (descripcion, PLAZA["lon"], lat, clave, estado, cuenta["id"]),
        ).fetchone()
        return {"id": str(fila["id"]), "clave": clave}

    return _sembrar


def consultar(client, **cuerpo):
    return client.post("/ofertas/cercanas", json={**PLAZA, **cuerpo})


def ids(respuesta) -> list[str]:
    return [f["properties"]["id"] for f in respuesta.json()["features"]]


# --- Historia 1: solo lo aprobado y vigente del radio ------------------------


def test_devuelve_solo_las_aprobadas_y_vigentes(client, sembrar):
    aprobada = sembrar(300)
    sembrar(400, estado="pendiente")
    sembrar(500, estado="rechazada")
    sembrar(600, vencida=True)

    respuesta = consultar(client)

    assert respuesta.status_code == 200
    assert ids(respuesta) == [aprobada["id"]]


def test_respeta_el_radio_de_5_km_por_defecto(client, sembrar):
    dentro = sembrar(4_800)
    sembrar(6_000)

    assert ids(consultar(client)) == [dentro["id"]]


def test_un_radio_mayor_incluye_ofertas_mas_lejanas(client, sembrar):
    cerca = sembrar(300)
    lejos = sembrar(8_000)

    assert ids(consultar(client, radio_km=10)) == [cerca["id"], lejos["id"]]
    assert ids(consultar(client, radio_km=1)) == [cerca["id"]]


def test_sin_ofertas_devuelve_una_coleccion_vacia(client, bd):
    respuesta = consultar(client)

    assert respuesta.status_code == 200
    assert respuesta.json() == {"type": "FeatureCollection", "features": []}


# --- Historia 2: orden y distancia -------------------------------------------


def test_ordena_de_la_mas_cercana_a_la_mas_lejana(client, sembrar):
    lejana = sembrar(4_800)
    cercana = sembrar(300)
    media = sembrar(1_200)

    respuesta = consultar(client)

    assert ids(respuesta) == [cercana["id"], media["id"], lejana["id"]]
    distancias = [f["properties"]["distancia_m"] for f in respuesta.json()["features"]]
    assert distancias == pytest.approx([300, 1_200, 4_800], rel=0.01)


# --- Contrato ------------------------------------------------------------------


def test_responde_geojson_sin_datos_de_la_cuenta(client, sembrar):
    oferta = sembrar(300, descripcion="Pan amasado 2x1")

    respuesta = consultar(client)

    assert respuesta.headers["content-type"].startswith("application/geo+json")
    assert respuesta.headers["cache-control"] == "no-store"
    cuerpo = respuesta.json()
    assert cuerpo["type"] == "FeatureCollection"
    (feature,) = cuerpo["features"]
    assert feature["type"] == "Feature"
    assert feature["geometry"]["type"] == "Point"
    lon, lat = feature["geometry"]["coordinates"]
    assert lon == pytest.approx(PLAZA["lon"])
    assert lat == pytest.approx(PLAZA["lat"] + 300 * GRADOS_POR_METRO)
    propiedades = feature["properties"]
    assert set(propiedades) == CAMPOS_PUBLICOS
    assert propiedades["descripcion"] == "Pan amasado 2x1"
    assert propiedades["categoria"] == {
        "id": 5,
        "nombre": "Farmacias y cuidado personal",
        "icono_slug": "farmacia",
    }
    assert propiedades["foto_url"] == fotos.url_publica(oferta["clave"])


def test_la_posicion_no_queda_en_los_logs(client, sembrar, caplog):
    sembrar(300)
    caplog.set_level(logging.DEBUG)

    respuesta = client.post(
        "/ofertas/cercanas", json={"lat": -36.81234, "lon": -73.04567}
    )

    assert respuesta.status_code == 200
    assert caplog.records, "se esperaba al menos la línea de la solicitud"
    assert "36.81234" not in caplog.text
    assert "73.04567" not in caplog.text


# --- Validación (sin base de datos) ------------------------------------------


@pytest.mark.parametrize(
    "cuerpo",
    [
        {"lat": 91, "lon": -73.05},
        {"lat": -36.8, "lon": -181},
        {"lat": -36.8},
        {"lon": -73.05},
        {"lat": "norte", "lon": -73.05},
        {"lat": -36.8, "lon": -73.05, "radio_km": 7},
        {"lat": -36.8, "lon": -73.05, "radio_km": 0},
        {"lat": -36.8, "lon": -73.05, "usuario": "alguien"},
    ],
)
def test_rechaza_una_consulta_invalida(client, cuerpo):
    assert client.post("/ofertas/cercanas", json=cuerpo).status_code == 422


@pytest.mark.parametrize("valor", ["NaN", "Infinity", "-Infinity"])
def test_rechaza_coordenadas_no_finitas(client, valor):
    respuesta = client.post(
        "/ofertas/cercanas",
        content=f'{{"lat": {valor}, "lon": -73.05}}',
        headers={"Content-Type": "application/json"},
    )

    assert respuesta.status_code == 422
    assert respuesta.json() == {"detail": "La ubicación no es válida."}


def test_la_posicion_no_se_acepta_en_la_url(client):
    # Solo existe el POST. Un GET con la posición en la URL no se lee: desde la
    # 007, `/ofertas/cercanas` cae en la ruta del detalle y responde 404.
    respuesta = client.get("/ofertas/cercanas", params=PLAZA)

    assert respuesta.status_code == 404
    assert respuesta.json() == {"detail": "Esta oferta ya no está disponible."}


# --- Detalle de una oferta (007, contracts/detalle.openapi.yaml) -------------


CAMPOS_DETALLE = {
    "id",
    "descripcion",
    "categoria",
    "foto_url",
    "created_at",
    "expires_at",
    "lat",
    "lon",
}


def test_detalle_de_una_oferta_aprobada_y_vigente(client, sembrar):
    oferta = sembrar(300, descripcion="Pan amasado 2x1")

    respuesta = client.get(f"/ofertas/{oferta['id']}")

    assert respuesta.status_code == 200
    assert respuesta.headers["cache-control"] == "no-store"
    cuerpo = respuesta.json()
    assert set(cuerpo) == CAMPOS_DETALLE
    assert cuerpo["id"] == oferta["id"]
    assert cuerpo["descripcion"] == "Pan amasado 2x1"
    assert cuerpo["categoria"] == {
        "id": 5,
        "nombre": "Farmacias y cuidado personal",
        "icono_slug": "farmacia",
    }
    assert cuerpo["foto_url"] == fotos.url_publica(oferta["clave"])
    assert cuerpo["lat"] == pytest.approx(PLAZA["lat"] + 300 * GRADOS_POR_METRO)
    assert cuerpo["lon"] == pytest.approx(PLAZA["lon"])


def test_el_detalle_no_trae_datos_de_la_cuenta(client, sembrar):
    oferta = sembrar(300)

    cuerpo = client.get(f"/ofertas/{oferta['id']}").json()

    # RNF-S-1: ni la cuenta que publicó ni un campo con la clave interna. La
    # foto se sirve por su dirección pública, que incluye la clave; cómo se
    # protege esa dirección sigue abierto en P-9.
    assert "user_id" not in cuerpo
    assert "email" not in cuerpo
    assert "imagen_key" not in cuerpo


@pytest.mark.parametrize("estado", ["pendiente", "rechazada"])
def test_una_oferta_no_aprobada_no_entrega_detalle(client, sembrar, estado):
    oferta = sembrar(300, estado=estado)

    respuesta = client.get(f"/ofertas/{oferta['id']}")

    assert respuesta.status_code == 404
    assert respuesta.json() == {"detail": "Esta oferta ya no está disponible."}


def test_una_oferta_vencida_no_entrega_detalle(client, sembrar):
    oferta = sembrar(300, vencida=True)

    respuesta = client.get(f"/ofertas/{oferta['id']}")

    assert respuesta.status_code == 404
    assert respuesta.json() == {"detail": "Esta oferta ya no está disponible."}


@pytest.mark.parametrize("oferta_id", ["no-es-un-uuid", "12345", "fotos"])
def test_un_id_con_formato_invalido_recibe_404(client, oferta_id):
    # No toca la base: el formato se descarta antes de consultar (research D4).
    respuesta = client.get(f"/ofertas/{oferta_id}")

    assert respuesta.status_code == 404
    assert respuesta.json() == {"detail": "Esta oferta ya no está disponible."}


def test_un_id_inexistente_recibe_el_mismo_404(client, bd):
    respuesta = client.get("/ofertas/00000000-0000-0000-0000-000000000000")

    assert respuesta.status_code == 404
    assert respuesta.json() == {"detail": "Esta oferta ya no está disponible."}
