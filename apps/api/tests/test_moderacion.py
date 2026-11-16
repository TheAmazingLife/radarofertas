"""Cola de aprobación (specs/004-cola-aprobacion, contracts/moderacion.openapi.yaml).

Usan la base PostGIS real (migraciones 0001 a 0003): en local se omiten sin
`docker compose up db` y en el CI corren siempre.
"""

import logging
from concurrent.futures import ThreadPoolExecutor

import pytest

from app import fotos

PLAZA = {"lat": -36.827, "lon": -73.0503}  # Plaza de la Independencia

CAMPOS_DE_LA_COLA = {
    "id",
    "descripcion",
    "categoria",
    "foto_url",
    "ubicacion",
    "created_at",
    "expires_at",
    "espera_segundos",
}


@pytest.fixture
def moderadora(crear_cuenta):
    return crear_cuenta(email="moderadora@example.com", rol="moderador")


@pytest.fixture
def publicadora(crear_cuenta):
    return crear_cuenta(email="publicadora@example.com")


@pytest.fixture
def sembrar(bd, publicadora):
    """Inserta una oferta publicada hace `minutos` minutos."""

    def _sembrar(
        minutos: float = 0,
        estado: str = "pendiente",
        vencida: bool = False,
        descripcion: str = "Oferta de prueba",
        user_id=None,
    ) -> dict:
        clave = fotos.nueva_clave("image/jpeg")
        vence = (
            "now() - interval '1 hour'"
            if vencida
            else "now() - make_interval(mins => %(min)s) + interval '24 hours'"
        )
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, created_at, expires_at) values "
            "(%(desc)s, ST_SetSRID(ST_MakePoint(%(lon)s, %(lat)s), 4326)::geography, "
            "%(clave)s, %(estado)s, 5, %(user)s, "
            f"now() - make_interval(mins => %(min)s), {vence}) returning id",
            {
                "desc": descripcion,
                "lon": PLAZA["lon"],
                "lat": PLAZA["lat"],
                "clave": clave,
                "estado": estado,
                "user": user_id or publicadora["id"],
                "min": 25 * 60 if vencida else minutos,
            },
        ).fetchone()
        return {"id": str(fila["id"]), "clave": clave}

    return _sembrar


def ver_cola(client, cuenta):
    return client.get("/moderacion/cola", headers=cuenta["cabeceras"])


def aprobar(client, cuenta, oferta_id):
    return client.post(
        f"/moderacion/ofertas/{oferta_id}/aprobar", headers=cuenta["cabeceras"]
    )


def rechazar(client, cuenta, oferta_id):
    return client.post(
        f"/moderacion/ofertas/{oferta_id}/rechazar", headers=cuenta["cabeceras"]
    )


def estado_en_bd(bd, oferta_id) -> dict:
    return bd.execute(
        "select estado, revisado_por, revisado_at from oferta where id = %s",
        (oferta_id,),
    ).fetchone()


def ids_cercanas(client) -> list[str]:
    respuesta = client.post("/ofertas/cercanas", json=PLAZA)
    return [f["properties"]["id"] for f in respuesta.json()["features"]]


# --- Historia 3: solo los moderadores revisan --------------------------------


def test_sin_sesion_no_ve_la_cola_ni_revisa(client, sembrar, bd):
    oferta = sembrar()

    assert client.get("/moderacion/cola").status_code == 401
    assert client.post(f"/moderacion/ofertas/{oferta['id']}/aprobar").status_code == 401
    assert (
        client.post(f"/moderacion/ofertas/{oferta['id']}/rechazar").status_code == 401
    )
    assert estado_en_bd(bd, oferta["id"])["estado"] == "pendiente"


def test_una_cuenta_usuario_no_ve_la_cola_ni_revisa(
    client, publicadora, sembrar, bd
):
    oferta = sembrar()

    assert ver_cola(client, publicadora).status_code == 403
    assert aprobar(client, publicadora, oferta["id"]).status_code == 403
    assert rechazar(client, publicadora, oferta["id"]).status_code == 403
    assert estado_en_bd(bd, oferta["id"])["estado"] == "pendiente"


def test_un_moderador_suspendido_no_puede_revisar(client, crear_cuenta, sembrar, bd):
    suspendido = crear_cuenta(
        email="suspendido@example.com", rol="moderador", estado="suspendido"
    )
    oferta = sembrar()

    assert ver_cola(client, suspendido).status_code == 403
    assert aprobar(client, suspendido, oferta["id"]).status_code == 403
    assert estado_en_bd(bd, oferta["id"])["estado"] == "pendiente"


def test_la_suspension_rige_con_el_mismo_token(client, moderadora, sembrar, bd):
    oferta = sembrar()
    assert ver_cola(client, moderadora).status_code == 200

    bd.execute(
        "update usuario set estado = 'suspendido' where id = %s", (moderadora["id"],)
    )

    assert aprobar(client, moderadora, oferta["id"]).status_code == 403
    assert estado_en_bd(bd, oferta["id"])["estado"] == "pendiente"


# --- Historia 1: revisar la cola y aprobar -----------------------------------


def test_la_cola_va_de_la_mas_antigua_a_la_mas_nueva(client, moderadora, sembrar):
    reciente = sembrar(minutos=5)
    antigua = sembrar(minutos=30)
    media = sembrar(minutos=12)

    respuesta = ver_cola(client, moderadora)

    assert respuesta.status_code == 200
    assert [o["id"] for o in respuesta.json()] == [
        antigua["id"],
        media["id"],
        reciente["id"],
    ]


def test_la_cola_solo_trae_pendientes_vigentes(client, moderadora, sembrar):
    pendiente = sembrar(minutos=3)
    sembrar(minutos=4, estado="aprobada")
    sembrar(minutos=5, estado="rechazada")
    sembrar(vencida=True)

    assert [o["id"] for o in ver_cola(client, moderadora).json()] == [pendiente["id"]]


def test_la_cola_vacia_responde_una_lista_vacia(client, moderadora, bd):
    respuesta = ver_cola(client, moderadora)

    assert respuesta.status_code == 200
    assert respuesta.json() == []


def test_cada_oferta_trae_lo_necesario_para_decidir(client, moderadora, sembrar):
    oferta = sembrar(minutos=10, descripcion="Pan amasado 2x1")

    respuesta = ver_cola(client, moderadora)

    assert respuesta.headers["cache-control"] == "no-store"
    (item,) = respuesta.json()
    assert set(item) == CAMPOS_DE_LA_COLA
    assert item["descripcion"] == "Pan amasado 2x1"
    assert item["categoria"] == {"id": 5, "nombre": "Farmacias y cuidado personal"}
    assert item["foto_url"] == fotos.url_publica(oferta["clave"])
    assert item["ubicacion"] == pytest.approx(PLAZA)
    # Calculado por la base de datos (SC-005): 10 min, con holgura.
    assert item["espera_segundos"] == pytest.approx(600, abs=30)


def test_la_cola_no_muestra_datos_de_quien_publico(
    client, moderadora, publicadora, sembrar
):
    sembrar()

    texto = ver_cola(client, moderadora).text

    assert publicadora["email"] not in texto
    assert str(publicadora["id"]) not in texto
    assert "user_id" not in texto


def test_aprobar_registra_quien_y_cuando_y_la_publica_en_el_mapa(
    client, moderadora, sembrar, bd
):
    oferta = sembrar()
    assert ids_cercanas(client) == []

    respuesta = aprobar(client, moderadora, oferta["id"])

    assert respuesta.status_code == 200
    cuerpo = respuesta.json()
    assert cuerpo["id"] == oferta["id"]
    assert cuerpo["estado"] == "aprobada"
    guardado = estado_en_bd(bd, oferta["id"])
    assert guardado["estado"] == "aprobada"
    assert guardado["revisado_por"] == moderadora["id"]
    assert guardado["revisado_at"] is not None
    # RF-3, escenario 3: la consulta pública ya la devuelve, sin esperas.
    assert ids_cercanas(client) == [oferta["id"]]
    # Y sale de la cola.
    assert ver_cola(client, moderadora).json() == []


# --- Historia 2: rechazar y no revisar dos veces ------------------------------


def test_rechazar_registra_quien_y_cuando_y_nunca_llega_al_mapa(
    client, moderadora, sembrar, bd
):
    oferta = sembrar()

    respuesta = rechazar(client, moderadora, oferta["id"])

    assert respuesta.status_code == 200
    assert respuesta.json()["estado"] == "rechazada"
    guardado = estado_en_bd(bd, oferta["id"])
    assert guardado["estado"] == "rechazada"
    assert guardado["revisado_por"] == moderadora["id"]
    assert guardado["revisado_at"] is not None
    assert ids_cercanas(client) == []
    assert ver_cola(client, moderadora).json() == []


@pytest.mark.parametrize(
    "primera,segunda",
    [
        (aprobar, aprobar),
        (aprobar, rechazar),
        (rechazar, aprobar),
        (rechazar, rechazar),
    ],
)
def test_una_oferta_revisada_no_se_revisa_de_nuevo(
    client, moderadora, crear_cuenta, sembrar, bd, primera, segunda
):
    otro = crear_cuenta(email="otro@example.com", rol="moderador")
    oferta = sembrar()
    assert primera(client, moderadora, oferta["id"]).status_code == 200
    antes = estado_en_bd(bd, oferta["id"])

    respuesta = segunda(client, otro, oferta["id"])

    assert respuesta.status_code == 409
    assert respuesta.json() == {"detail": "Otro moderador ya revisó esta oferta."}
    # Conserva su estado y quién la revisó primero.
    assert estado_en_bd(bd, oferta["id"]) == antes


def test_si_dos_moderadores_deciden_a_la_vez_gana_uno_solo(
    client, moderadora, crear_cuenta, sembrar, bd
):
    otro = crear_cuenta(email="otro@example.com", rol="moderador")
    oferta = sembrar()
    acciones = [(aprobar, moderadora), (rechazar, otro)] * 4

    with ThreadPoolExecutor(max_workers=len(acciones)) as pool:
        respuestas = list(
            pool.map(lambda a: a[0](client, a[1], oferta["id"]), acciones)
        )

    codigos = sorted(r.status_code for r in respuestas)
    assert codigos == [200] + [409] * (len(acciones) - 1)
    # Lo guardado coincide con la única respuesta exitosa.
    ganadora = next(r for r in respuestas if r.status_code == 200)
    assert estado_en_bd(bd, oferta["id"])["estado"] == ganadora.json()["estado"]


def test_una_oferta_que_vencio_no_se_revisa_ni_se_muestra(
    client, moderadora, sembrar, bd
):
    vencida = sembrar(vencida=True)

    assert ver_cola(client, moderadora).json() == []
    respuesta = aprobar(client, moderadora, vencida["id"])

    assert respuesta.status_code == 409
    assert respuesta.json() == {
        "detail": "Esta oferta venció y ya no se puede revisar."
    }
    assert estado_en_bd(bd, vencida["id"])["estado"] == "pendiente"


def test_una_oferta_que_no_existe_responde_404(client, moderadora, bd):
    inexistente = "00000000-0000-4000-8000-000000000000"

    assert aprobar(client, moderadora, inexistente).status_code == 404
    assert rechazar(client, moderadora, inexistente).status_code == 404


def test_un_identificador_mal_formado_responde_422(client, moderadora):
    assert aprobar(client, moderadora, "no-es-un-uuid").status_code == 422


def test_un_moderador_puede_revisar_su_propia_oferta(client, moderadora, sembrar, bd):
    """Caso límite de la especificación: el PRD no lo prohíbe; queda registrado."""
    propia = sembrar(user_id=moderadora["id"])

    assert aprobar(client, moderadora, propia["id"]).status_code == 200
    assert estado_en_bd(bd, propia["id"])["revisado_por"] == moderadora["id"]


def test_si_se_borra_al_moderador_la_oferta_sigue_revisada(
    client, moderadora, sembrar, bd
):
    """`revisado_por` pasa a null (0001, on delete set null); el estado se queda."""
    oferta = sembrar()
    aprobar(client, moderadora, oferta["id"])

    bd.execute("delete from usuario where id = %s", (moderadora["id"],))

    guardado = estado_en_bd(bd, oferta["id"])
    assert guardado["estado"] == "aprobada"
    assert guardado["revisado_por"] is None


def test_revisar_no_deja_datos_personales_en_los_logs(
    client, moderadora, publicadora, sembrar, caplog
):
    oferta = sembrar(descripcion="Texto que no debe ir a los logs")
    caplog.set_level(logging.DEBUG)

    ver_cola(client, moderadora)
    aprobar(client, moderadora, oferta["id"])

    assert caplog.records
    for dato in (
        moderadora["email"],
        publicadora["email"],
        str(moderadora["id"]),
        str(publicadora["id"]),
        "Texto que no debe ir a los logs",
    ):
        assert dato not in caplog.text
