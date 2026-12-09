"""Confirmar que una oferta sigue disponible (specs/010-should-sprint-3,
historia 2; RF-8).

Integración contra la base PostGIS real (migraciones 0001 a 0004). Sin
migración propia: `confirmacion` existe desde la 0001 (research D1).
"""

import logging
import time
from concurrent.futures import ThreadPoolExecutor

import psycopg
import pytest

from app import fotos
from app.config import get_settings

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


def confirmar(client, cuenta, oferta_id: str):
    cabeceras = cuenta["cabeceras"] if cuenta else {}
    return client.post(f"/ofertas/{oferta_id}/confirmaciones", headers=cabeceras)


def consultar(client, cuenta, oferta_id: str, cabeceras: dict | None = None):
    if cabeceras is None:
        cabeceras = cuenta["cabeceras"] if cuenta else {}
    return client.get(f"/ofertas/{oferta_id}/confirmaciones", headers=cabeceras)


def en_bd(bd, oferta_id: str) -> int:
    return bd.execute(
        "select count(*) as n from confirmacion where oferta_id = %s", (oferta_id,)
    ).fetchone()["n"]


# --- Escenario 1: el contador sube en 1 ------------------------------------------


def test_confirmar_suma_uno_y_queda_registrado(client, bd, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    respuesta = confirmar(client, quien, oferta_id)

    assert respuesta.status_code == 201
    assert respuesta.json() == {"n_confirmaciones": 1, "confirmada": True}
    assert respuesta.headers["cache-control"] == "no-store"
    fila = bd.execute(
        "select user_id from confirmacion where oferta_id = %s", (oferta_id,)
    ).fetchone()
    assert fila == {"user_id": quien["id"]}


def test_dos_cuentas_suman_dos(client, bd, cuentas, sembrar_oferta):
    autor, una, otra = cuentas(3)
    oferta_id = sembrar_oferta(autor)

    assert confirmar(client, una, oferta_id).json()["n_confirmaciones"] == 1
    assert confirmar(client, otra, oferta_id).json()["n_confirmaciones"] == 2
    assert en_bd(bd, oferta_id) == 2
    assert consultar(client, None, oferta_id).json()["n_confirmaciones"] == 2


def test_el_contador_es_por_oferta(client, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    confirmada = sembrar_oferta(autor)
    otra = sembrar_oferta(autor)

    confirmar(client, quien, confirmada)

    assert consultar(client, quien, otra).json() == {
        "n_confirmaciones": 0,
        "confirmada": False,
    }


# --- Escenario 2: el segundo voto se rechaza ------------------------------------


def test_el_segundo_voto_se_rechaza_sin_cambiar_el_contador(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)
    confirmar(client, quien, oferta_id)

    respuesta = confirmar(client, quien, oferta_id)

    assert respuesta.status_code == 409
    assert respuesta.json()["detail"] == "Ya confirmaste esta oferta."
    assert en_bd(bd, oferta_id) == 1


def test_votos_concurrentes_de_la_misma_cuenta_cuentan_uno(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    with ThreadPoolExecutor(max_workers=5) as pool:
        respuestas = list(
            pool.map(lambda _: confirmar(client, quien, oferta_id), range(5))
        )

    assert sorted(r.status_code for r in respuestas) == [201] + [409] * 4
    assert en_bd(bd, oferta_id) == 1


def test_votos_concurrentes_de_cuentas_distintas_no_se_pierden(
    client, bd, cuentas, sembrar_oferta
):
    autor, *quienes = cuentas(9)
    oferta_id = sembrar_oferta(autor)

    with ThreadPoolExecutor(max_workers=len(quienes)) as pool:
        respuestas = list(
            pool.map(lambda q: confirmar(client, q, oferta_id), quienes)
        )

    assert all(r.status_code == 201 for r in respuestas)
    assert en_bd(bd, oferta_id) == len(quienes)


# --- Escenario 3: sin cuenta se pide iniciar sesión -----------------------------


def test_sin_sesion_no_se_confirma(client, bd, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    respuesta = confirmar(client, None, oferta_id)

    assert respuesta.status_code == 401
    assert en_bd(bd, oferta_id) == 0


def test_con_un_token_invalido_no_se_confirma(client, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    respuesta = client.post(
        f"/ofertas/{oferta_id}/confirmaciones",
        headers={"Authorization": "Bearer no-es-un-token"},
    )

    assert respuesta.status_code == 401


# --- Casos borde: qué ofertas se confirman (research D3) ------------------------


@pytest.mark.parametrize("estado", ["pendiente", "rechazada", "oculta"])
def test_solo_se_confirman_ofertas_aprobadas(
    client, bd, cuentas, sembrar_oferta, estado
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor, estado=estado)

    respuesta = confirmar(client, quien, oferta_id)

    assert respuesta.status_code == 404
    assert respuesta.json()["detail"] == NO_DISPONIBLE
    assert en_bd(bd, oferta_id) == 0
    assert consultar(client, quien, oferta_id).status_code == 404


def test_una_oferta_vencida_no_se_confirma(client, bd, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor, vencida=True)

    assert confirmar(client, quien, oferta_id).status_code == 404
    assert en_bd(bd, oferta_id) == 0
    assert consultar(client, None, oferta_id).status_code == 404


@pytest.mark.parametrize(
    "oferta_id", ["no-es-un-uuid", "6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b"]
)
def test_una_oferta_que_no_existe_responde_404(client, cuentas, oferta_id):
    (quien,) = cuentas(1)

    for respuesta in (
        confirmar(client, quien, oferta_id),
        consultar(client, quien, oferta_id),
    ):
        assert respuesta.status_code == 404
        assert respuesta.json()["detail"] == NO_DISPONIBLE


def test_una_oferta_que_se_oculta_mientras_se_confirma_no_recibe_el_voto(
    client, bd, cuentas, sembrar_oferta
):
    """Revisión del PR #38: la lectura bloquea la oferta (research D3)."""
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    # Otra transacción oculta la oferta (como un reporte) y no confirma todavía.
    with psycopg.connect(get_settings().database_url) as otra:
        otra.execute(
            "update oferta set estado = 'oculta' where id = %s", (oferta_id,)
        )
        with ThreadPoolExecutor(max_workers=1) as pool:
            voto = pool.submit(confirmar, client, quien, oferta_id)
            time.sleep(0.5)
            # Sin bloqueo, el voto ya habría entrado con la oferta aprobada.
            assert not voto.done()
            otra.commit()
            respuesta = voto.result(timeout=10)

    assert respuesta.status_code == 404
    assert en_bd(bd, oferta_id) == 0


# --- Supuestos: quién puede confirmar (research D4) -----------------------------


def test_no_se_puede_confirmar_la_oferta_propia(client, bd, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    respuesta = confirmar(client, autor, oferta_id)

    assert respuesta.status_code == 403
    assert respuesta.json()["detail"] == "No puedes confirmar tu propia oferta."
    assert en_bd(bd, oferta_id) == 0


def test_una_cuenta_suspendida_puede_confirmar(client, crear_cuenta, sembrar_oferta):
    autor = crear_cuenta(email="autor@example.com")
    suspendida = crear_cuenta(email="suspendida@example.com", estado="suspendido")
    oferta_id = sembrar_oferta(autor)

    assert confirmar(client, suspendida, oferta_id).status_code == 201


# --- Consulta del contador (research D2) ----------------------------------------


def test_sin_sesion_el_contador_no_dice_si_confirmaste(
    client, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)
    confirmar(client, quien, oferta_id)

    respuesta = consultar(client, None, oferta_id)

    assert respuesta.status_code == 200
    assert respuesta.json() == {"n_confirmaciones": 1, "confirmada": None}
    assert respuesta.headers["cache-control"] == "no-store"


def test_con_sesion_el_contador_dice_si_confirmaste(client, cuentas, sembrar_oferta):
    autor, quien, otra = cuentas(3)
    oferta_id = sembrar_oferta(autor)

    assert consultar(client, quien, oferta_id).json() == {
        "n_confirmaciones": 0,
        "confirmada": False,
    }
    confirmar(client, quien, oferta_id)
    assert consultar(client, quien, oferta_id).json() == {
        "n_confirmaciones": 1,
        "confirmada": True,
    }
    assert consultar(client, otra, oferta_id).json() == {
        "n_confirmaciones": 1,
        "confirmada": False,
    }


def test_un_token_invalido_consulta_como_sin_sesion(client, cuentas, sembrar_oferta):
    (autor,) = cuentas(1)
    oferta_id = sembrar_oferta(autor)

    respuesta = consultar(
        client, None, oferta_id, cabeceras={"Authorization": "Bearer no-sirve"}
    )

    assert respuesta.status_code == 200
    assert respuesta.json() == {"n_confirmaciones": 0, "confirmada": None}


def test_confirmar_no_cambia_la_oferta(client, bd, cuentas, sembrar_oferta):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)
    antes = bd.execute(
        "select estado, expires_at from oferta where id = %s", (oferta_id,)
    ).fetchone()

    confirmar(client, quien, oferta_id)

    despues = bd.execute(
        "select estado, expires_at from oferta where id = %s", (oferta_id,)
    ).fetchone()
    assert despues == antes


# --- Privacidad (constitución II; research D6) ----------------------------------


def test_ninguna_respuesta_ni_log_identifica_a_quien_confirmo(
    client, cuentas, sembrar_oferta, caplog
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)

    with caplog.at_level(logging.INFO):
        respuesta = confirmar(client, quien, oferta_id)
        contador = consultar(client, None, oferta_id)
        ficha = client.get(f"/ofertas/{oferta_id}")

    for texto in (respuesta.text, contador.text, ficha.text, caplog.text):
        assert str(quien["id"]) not in texto
        assert quien["email"] not in texto


# --- Purga (constitución IV) ----------------------------------------------------


def test_borrar_la_oferta_borra_sus_confirmaciones(
    client, bd, cuentas, sembrar_oferta
):
    autor, quien = cuentas(2)
    oferta_id = sembrar_oferta(autor)
    confirmar(client, quien, oferta_id)

    # La purga (009) borra la fila de la oferta; la cascada de la 0001 hace el resto.
    bd.execute("delete from oferta where id = %s", (oferta_id,))

    assert en_bd(bd, oferta_id) == 0
