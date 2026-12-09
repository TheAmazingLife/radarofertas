"""Reportar una oferta (specs/008-reportes-control-cuenta, historia 1; RF-9).

Integración contra la base PostGIS real (migraciones 0001 a 0004).
"""

import logging
from concurrent.futures import ThreadPoolExecutor

import pytest

from app import fotos

PLAZA = {"lat": -36.827, "lon": -73.0503}  # Plaza de la Independencia
NO_DISPONIBLE = "Esta oferta ya no está disponible."


@pytest.fixture
def sembrar_oferta(bd):
    """Inserta una oferta de `autor` con el estado indicado."""

    def _sembrar(autor: dict, estado: str = "aprobada", vencida: bool = False) -> str:
        creada = "now() - interval '25 hours'" if vencida else "now()"
        vence = (
            "now() - interval '1 hour'" if vencida else "now() + interval '24 hours'"
        )
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, created_at, expires_at) values "
            "('Pan amasado 2x1', ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography, "
            f"%s, %s, 4, %s, {creada}, {vence}) returning id",
            (
                PLAZA["lon"],
                PLAZA["lat"],
                fotos.nueva_clave("image/jpeg"),
                estado,
                autor["id"],
            ),
        ).fetchone()
        return str(fila["id"])

    return _sembrar


@pytest.fixture
def cuentas(crear_cuenta):
    """Crea cuentas numeradas: cuentas(3) → [c1, c2, c3]."""
    creadas = []

    def _crear(n: int) -> list[dict]:
        nuevas = [
            crear_cuenta(email=f"cuenta{len(creadas) + i}@example.com")
            for i in range(n)
        ]
        creadas.extend(nuevas)
        return nuevas

    return _crear


def reportar(client, cuenta, oferta_id: str, motivo: str = "spam"):
    cabeceras = cuenta["cabeceras"] if cuenta else {}
    return client.post(
        f"/ofertas/{oferta_id}/reportes", json={"motivo": motivo}, headers=cabeceras
    )


def oferta_en_bd(bd, oferta_id: str) -> dict:
    return bd.execute(
        "select estado, n_reportes, revision_pendiente from oferta where id = %s",
        (oferta_id,),
    ).fetchone()


def visible(client, oferta_id: str) -> bool:
    """¿Aparece en la ficha y en la consulta del mapa y la lista?"""
    ficha = client.get(f"/ofertas/{oferta_id}").status_code == 200
    cercanas = client.post("/ofertas/cercanas", json=PLAZA).json()["features"]
    en_mapa = any(f["properties"]["id"] == oferta_id for f in cercanas)
    assert ficha == en_mapa
    return ficha


# --- Escenario 1: el reporte queda registrado ----------------------------------


@pytest.mark.parametrize(
    "motivo", ["agotada", "precio_falso", "spam", "contenido_inapropiado"]
)
def test_un_reporte_queda_registrado_con_su_motivo(
    client, bd, cuentas, sembrar_oferta, motivo
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    respuesta = reportar(client, quien, oferta_id, motivo)

    assert respuesta.status_code == 201
    fila = bd.execute(
        "select user_id, motivo from reporte where oferta_id = %s", (oferta_id,)
    ).fetchone()
    assert fila == {"user_id": quien["id"], "motivo": motivo}
    assert oferta_en_bd(bd, oferta_id)["n_reportes"] == 1


def test_un_reporte_que_no_es_inapropiado_no_oculta(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    respuesta = reportar(client, quien, oferta_id, "spam")

    assert respuesta.json() == {"oculta": False}
    assert oferta_en_bd(bd, oferta_id)["estado"] == "aprobada"
    assert visible(client, oferta_id)


def test_el_motivo_debe_ser_de_la_lista(client, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    assert reportar(client, quien, oferta_id, "otro").status_code == 422


def test_reportar_exige_sesion(client, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    assert reportar(client, None, oferta_id).status_code == 401


# --- Escenario 2: tres cuentas distintas ocultan ------------------------------


def test_tres_reportes_de_cuentas_distintas_ocultan_la_oferta(
    client, bd, cuentas, sembrar_oferta
):
    autor, *quienes = cuentas(4)
    oferta_id = sembrar_oferta(autor)

    primeras = [reportar(client, q, oferta_id, "spam") for q in quienes[:2]]
    assert [r.json() for r in primeras] == [{"oculta": False}] * 2
    assert visible(client, oferta_id)

    tercera = reportar(client, quienes[2], oferta_id, "precio_falso")

    assert tercera.status_code == 201
    assert tercera.json() == {"oculta": True}
    fila = oferta_en_bd(bd, oferta_id)
    assert fila["estado"] == "oculta"
    assert fila["n_reportes"] == 3
    assert fila["revision_pendiente"] is False
    assert not visible(client, oferta_id)


# --- Escenario 3: duplicado ---------------------------------------------------


def test_un_reporte_duplicado_se_rechaza_y_no_suma(client, bd, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)
    reportar(client, quien, oferta_id, "spam")

    segunda = reportar(client, quien, oferta_id, "agotada")

    assert segunda.status_code == 409
    assert segunda.json()["detail"] == "Ya reportaste esta oferta."
    assert oferta_en_bd(bd, oferta_id)["n_reportes"] == 1
    motivos = bd.execute(
        "select motivo from reporte where oferta_id = %s", (oferta_id,)
    ).fetchall()
    assert motivos == [{"motivo": "spam"}]


def test_la_misma_cuenta_tres_veces_no_oculta(client, bd, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    codigos = [reportar(client, quien, oferta_id).status_code for _ in range(3)]

    assert codigos == [201, 409, 409]
    assert oferta_en_bd(bd, oferta_id)["estado"] == "aprobada"


# --- Escenario 4: contenido inapropiado ---------------------------------------


def test_contenido_inapropiado_oculta_al_primer_reporte_y_queda_en_revision(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    respuesta = reportar(client, quien, oferta_id, "contenido_inapropiado")

    assert respuesta.json() == {"oculta": True}
    fila = oferta_en_bd(bd, oferta_id)
    assert fila["estado"] == "oculta"
    assert fila["revision_pendiente"] is True
    assert not visible(client, oferta_id)
    # La suspensión no es automática (P-34): sin advertencia ni suspensión.
    eventos = bd.execute(
        "select tipo from evento_emisor where user_id = %s", (autor["id"],)
    ).fetchall()
    assert eventos == []


# --- Escenario 5 y casos borde -------------------------------------------------


def test_una_oferta_oculta_no_se_puede_reportar_de_nuevo(
    client, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor, estado="oculta")

    respuesta = reportar(client, quien, oferta_id)

    assert respuesta.status_code == 404
    assert respuesta.json()["detail"] == NO_DISPONIBLE


@pytest.mark.parametrize("estado", ["pendiente", "rechazada"])
def test_solo_se_reportan_ofertas_aprobadas(client, cuentas, sembrar_oferta, estado):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor, estado=estado)

    assert reportar(client, quien, oferta_id).status_code == 404


def test_una_oferta_vencida_no_se_reporta_ni_cambia(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor, vencida=True)

    assert reportar(client, quien, oferta_id).status_code == 404
    assert oferta_en_bd(bd, oferta_id) == {
        "estado": "aprobada",
        "n_reportes": 0,
        "revision_pendiente": False,
    }


@pytest.mark.parametrize(
    "oferta_id", ["no-es-un-uuid", "6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b"]
)
def test_una_oferta_que_no_existe_responde_404(client, cuentas, oferta_id):
    (quien,) = cuentas(1)

    assert reportar(client, quien, oferta_id).status_code == 404


def test_no_se_puede_reportar_la_oferta_propia(client, bd, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    respuesta = reportar(client, autor, oferta_id)

    assert respuesta.status_code == 403
    assert oferta_en_bd(bd, oferta_id)["n_reportes"] == 0


def test_una_cuenta_suspendida_puede_reportar(client, crear_cuenta, sembrar_oferta):
    autor = crear_cuenta(email="autor@example.com")
    suspendida = crear_cuenta(email="suspendida@example.com", estado="suspendido")
    oferta_id = sembrar_oferta(autor)

    assert reportar(client, suspendida, oferta_id).status_code == 201


def test_reportes_concurrentes_no_se_pierden(client, bd, cuentas, sembrar_oferta):
    autor, *quienes = cuentas(9)
    oferta_id = sembrar_oferta(autor)

    with ThreadPoolExecutor(max_workers=len(quienes)) as pool:
        respuestas = list(
            pool.map(lambda q: reportar(client, q, oferta_id, "spam"), quienes)
        )

    codigos = sorted(r.status_code for r in respuestas)
    # Las tres primeras quedan; las demás llegan con la oferta ya oculta.
    assert codigos == [201] * 3 + [404] * 5
    assert sum(r.json().get("oculta") is True for r in respuestas) == 1
    fila = oferta_en_bd(bd, oferta_id)
    assert fila["estado"] == "oculta"
    assert fila["n_reportes"] == 3
    total = bd.execute(
        "select count(*) as n from reporte where oferta_id = %s", (oferta_id,)
    ).fetchone()["n"]
    assert total == 3


def test_ninguna_respuesta_ni_log_identifica_a_quien_reporto(
    client, cuentas, sembrar_oferta, caplog
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    with caplog.at_level(logging.INFO):
        respuesta = reportar(client, quien, oferta_id)
        ficha = client.get(f"/ofertas/{oferta_id}")

    for texto in (respuesta.text, ficha.text, caplog.text):
        assert str(quien["id"]) not in texto
        assert quien["email"] not in texto
