"""Advertencias, suspensión y revisión del moderador
(specs/008-reportes-control-cuenta, historia 3; RF-13, RB-5, RB-7).

Integración contra la base PostGIS real.
"""

from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone

import pytest

from tests.test_ofertas import almacen, publicar  # noqa: F401
from tests.test_reportes import (  # noqa: F401
    cuentas,
    oferta_en_bd,
    reportar,
    sembrar_oferta,
    visible,
)


def eventos(bd, cuenta, tipo: str) -> int:
    return bd.execute(
        "select count(*) as n from evento_emisor where user_id = %s and tipo = %s",
        (cuenta["id"], tipo),
    ).fetchone()["n"]


def sembrar_evento(bd, cuenta, tipo: str, hace: str) -> None:
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, now() - %s::interval, %s)",
        (cuenta["id"], hace, tipo),
    )


@pytest.fixture
def ocultar(client, sembrar_oferta, cuentas):  # noqa: F811
    """Siembra una oferta de `autor` y la oculta con tres reportes."""
    quienes = cuentas(3)

    def _ocultar(autor: dict, motivos=("spam", "spam", "spam")) -> str:
        oferta_id = sembrar_oferta(autor)
        respuestas = [
            reportar(client, q, oferta_id, m) for q, m in zip(quienes, motivos)
        ]
        assert respuestas[-1].json() == {"oculta": True}
        return oferta_id

    return _ocultar


def yo(client, cuenta) -> dict:
    respuesta = client.get("/auth/yo", headers=cuenta["cabeceras"])
    assert respuesta.status_code == 200
    return respuesta.json()


# --- Escenarios 1 y 2: qué suma advertencia -----------------------------------


def test_una_oferta_ocultada_por_reportes_suma_una_advertencia(
    bd, crear_cuenta, ocultar
):
    autor = crear_cuenta(email="autor@example.com")

    ocultar(autor)

    assert eventos(bd, autor, "advertencia") == 1
    assert eventos(bd, autor, "suspension") == 0


def test_solo_reportes_agotada_no_suman_advertencia(bd, crear_cuenta, ocultar):
    """RB-7; SC-005."""
    autor = crear_cuenta(email="autor@example.com")

    oferta_id = ocultar(autor, ("agotada", "agotada", "agotada"))

    assert oferta_en_bd(bd, oferta_id)["estado"] == "oculta"
    assert eventos(bd, autor, "advertencia") == 0


def test_agotada_mezclada_con_otro_motivo_si_advierte(bd, crear_cuenta, ocultar):
    autor = crear_cuenta(email="autor@example.com")

    ocultar(autor, ("agotada", "agotada", "precio_falso"))

    assert eventos(bd, autor, "advertencia") == 1


def test_un_rechazo_del_moderador_no_suma_advertencia(
    client, bd, crear_cuenta, sembrar_oferta  # noqa: F811
):
    """PRD §13.5, P-33."""
    autor = crear_cuenta(email="autor@example.com")
    moderadora = crear_cuenta(email="mod@example.com", rol="moderador")
    oferta_id = sembrar_oferta(autor, estado="pendiente")

    respuesta = client.post(
        f"/moderacion/ofertas/{oferta_id}/rechazar", headers=moderadora["cabeceras"]
    )

    assert respuesta.status_code == 200
    assert eventos(bd, autor, "advertencia") == 0


# --- Escenarios 3 a 6: aviso y suspensión --------------------------------------


def test_con_dos_advertencias_la_cuenta_ve_el_aviso(client, crear_cuenta, ocultar):
    autor = crear_cuenta(email="autor@example.com")
    ocultar(autor)
    ocultar(autor)

    cuenta = yo(client, autor)

    assert cuenta["advertencias"] == 2
    assert cuenta["estado"] == "activo"
    assert cuenta["suspendida_hasta"] is None


def test_la_tercera_advertencia_en_24_h_suspende_7_dias(
    client, bd, crear_cuenta, ocultar, almacen  # noqa: F811
):
    """RF-13; SC-004."""
    autor = crear_cuenta(email="autor@example.com")
    for _ in range(3):
        ocultar(autor)

    assert eventos(bd, autor, "advertencia") == 3
    assert eventos(bd, autor, "suspension") == 1
    cuenta = yo(client, autor)
    assert cuenta["estado"] == "suspendido"
    hasta = datetime.fromisoformat(cuenta["suspendida_hasta"])
    esperado = datetime.now(timezone.utc) + timedelta(days=7)
    assert abs(hasta - esperado) < timedelta(minutes=1)
    # El mismo token de antes: la API consulta el estado en cada publicación.
    assert publicar(client, autor).status_code == 403


def test_las_advertencias_de_mas_de_24_h_no_cuentan(bd, crear_cuenta, ocultar):
    """PRD §13.5, P-12: ventana deslizante."""
    autor = crear_cuenta(email="autor@example.com")
    sembrar_evento(bd, autor, "advertencia", "24 hours 1 second")
    sembrar_evento(bd, autor, "advertencia", "23 hours")

    ocultar(autor)

    assert eventos(bd, autor, "suspension") == 0


def test_advertencias_concurrentes_no_se_saltan_la_suspension(
    client, bd, crear_cuenta, sembrar_oferta, cuentas  # noqa: F811
):
    """Regresión del interbloqueo entre el FOR KEY SHARE de la FK y el bloqueo
    de la cuenta (research D3): falló en el CI con DeadlockDetected."""
    autor = crear_cuenta(email="autor@example.com")
    ofertas = [sembrar_oferta(autor) for _ in range(5)]
    q1, q2, q3 = cuentas(3)
    for oferta_id in ofertas:
        reportar(client, q1, oferta_id)
        reportar(client, q2, oferta_id)

    with ThreadPoolExecutor(max_workers=len(ofertas)) as pool:
        respuestas = list(pool.map(lambda o: reportar(client, q3, o), ofertas))

    assert [r.status_code for r in respuestas] == [201] * len(ofertas)
    assert [r.json() for r in respuestas] == [{"oculta": True}] * len(ofertas)
    assert eventos(bd, autor, "advertencia") == len(ofertas)
    assert eventos(bd, autor, "suspension") == 1


def test_una_cuenta_suspendida_no_suma_otra_suspension(bd, crear_cuenta, ocultar):
    autor = crear_cuenta(email="autor@example.com")
    sembrar_evento(bd, autor, "suspension", "1 hour")
    sembrar_evento(bd, autor, "advertencia", "2 hours")
    sembrar_evento(bd, autor, "advertencia", "1 hour 30 minutes")

    ocultar(autor)

    assert eventos(bd, autor, "suspension") == 1


def test_la_suspension_vencida_ya_no_se_informa(client, bd, crear_cuenta):
    autor = crear_cuenta(email="autor@example.com")
    sembrar_evento(bd, autor, "suspension", "8 days")

    cuenta = yo(client, autor)

    assert cuenta["estado"] == "activo"
    assert cuenta["suspendida_hasta"] is None


def test_iniciar_sesion_trae_el_aviso(client, bd, crear_cuenta):
    autor = crear_cuenta(email="autor@example.com")
    sembrar_evento(bd, autor, "advertencia", "1 hour")
    sembrar_evento(bd, autor, "advertencia", "2 hours")

    respuesta = client.post(
        "/auth/sesion", json={"email": autor["email"], "password": "clave-de-prueba"}
    )

    assert respuesta.status_code == 200
    assert respuesta.json()["cuenta"]["advertencias"] == 2


# --- Revisión del moderador (RB-5, P-34) --------------------------------------


@pytest.fixture
def revision(client, crear_cuenta, sembrar_oferta):  # noqa: F811
    """Una oferta oculta por contenido inapropiado, en revisión."""
    autor = crear_cuenta(email="autor@example.com")
    quien = crear_cuenta(email="quien@example.com")
    moderadora = crear_cuenta(email="mod@example.com", rol="moderador")
    oferta_id = sembrar_oferta(autor)
    reportar(client, quien, oferta_id, "contenido_inapropiado")
    return {"autor": autor, "moderadora": moderadora, "oferta_id": oferta_id}


def test_el_moderador_ve_las_ofertas_en_revision_sin_quien_reporto(client, revision):
    respuesta = client.get(
        "/moderacion/revisiones", headers=revision["moderadora"]["cabeceras"]
    )

    assert respuesta.status_code == 200
    (fila,) = respuesta.json()
    assert fila["id"] == revision["oferta_id"]
    assert fila["reportes"] == {"contenido_inapropiado": 1}
    assert "quien@example.com" not in respuesta.text
    assert "user_id" not in fila


def test_una_cuenta_usuario_no_ve_las_revisiones(client, revision):
    respuesta = client.get(
        "/moderacion/revisiones", headers=revision["autor"]["cabeceras"]
    )

    assert respuesta.status_code == 403


def test_el_moderador_suspende_a_quien_publico(
    client, bd, revision, almacen  # noqa: F811
):
    cabeceras = revision["moderadora"]["cabeceras"]
    url = f"/moderacion/revisiones/{revision['oferta_id']}"

    respuesta = client.post(f"{url}/suspender", headers=cabeceras)

    assert respuesta.status_code == 200
    assert eventos(bd, revision["autor"], "suspension") == 1
    assert oferta_en_bd(bd, revision["oferta_id"])["revision_pendiente"] is False
    assert publicar(client, revision["autor"]).status_code == 403
    # Ya no está pendiente: una segunda decisión no hace nada.
    assert client.post(f"{url}/suspender", headers=cabeceras).status_code == 404
    assert client.get("/moderacion/revisiones", headers=cabeceras).json() == []


def test_si_el_moderador_restaura_la_oferta_vuelve_y_la_cuenta_sigue_habilitada(
    client, bd, revision, almacen  # noqa: F811
):
    cabeceras = revision["moderadora"]["cabeceras"]
    url = f"/moderacion/revisiones/{revision['oferta_id']}"

    respuesta = client.post(f"{url}/restaurar", headers=cabeceras)

    assert respuesta.json() == {"estado": "aprobada"}
    assert visible(client, revision["oferta_id"])
    assert eventos(bd, revision["autor"], "suspension") == 0
    assert publicar(client, revision["autor"]).status_code == 201


def test_sin_decision_del_moderador_la_cuenta_sigue_habilitada(
    client, revision, almacen  # noqa: F811
):
    assert not visible(client, revision["oferta_id"])
    assert publicar(client, revision["autor"]).status_code == 201


def test_restaurar_con_tres_reportes_que_cuentan_la_deja_oculta(
    client, bd, revision
):
    """RB-2: con 3 reportes que no son el inapropiado desestimado, sigue oculta."""
    oferta_id = revision["oferta_id"]
    for i in range(3):
        otra = bd.execute(
            "insert into usuario (email, password_hash) values (%s, 'x') returning id",
            (f"spam{i}@example.com",),
        ).fetchone()
        bd.execute(
            "insert into reporte (user_id, oferta_id, motivo) values (%s, %s, 'spam')",
            (otra["id"], oferta_id),
        )
    bd.execute("update oferta set n_reportes = 4 where id = %s", (oferta_id,))

    respuesta = client.post(
        f"/moderacion/revisiones/{oferta_id}/restaurar",
        headers=revision["moderadora"]["cabeceras"],
    )

    assert respuesta.json() == {"estado": "oculta"}
    fila = oferta_en_bd(bd, oferta_id)
    assert fila["estado"] == "oculta"
    assert fila["revision_pendiente"] is False
    assert fila["n_reportes"] == 3  # el inapropiado desestimado ya no cuenta
    assert not visible(client, oferta_id)


def test_el_reporte_inapropiado_desestimado_no_cuenta_ni_advierte(
    client, bd, revision, cuentas  # noqa: F811
):
    """research D5: restaurar descuenta el reporte inapropiado."""
    oferta_id = revision["oferta_id"]
    client.post(
        f"/moderacion/revisiones/{oferta_id}/restaurar",
        headers=revision["moderadora"]["cabeceras"],
    )
    assert oferta_en_bd(bd, oferta_id)["n_reportes"] == 0

    # Quien reportó no puede volver a reportar y ocultarla otra vez.
    quien = {"cabeceras": _cabeceras_de(bd, "quien@example.com")}
    assert reportar(client, quien, oferta_id, "spam").status_code == 409

    q1, q2, q3 = cuentas(3)
    assert reportar(client, q1, oferta_id, "agotada").json() == {"oculta": False}
    assert reportar(client, q2, oferta_id, "agotada").json() == {"oculta": False}
    assert reportar(client, q3, oferta_id, "agotada").json() == {"oculta": True}
    # Solo "agotada" y el inapropiado desestimado: sin advertencia (RB-7).
    assert eventos(bd, revision["autor"], "advertencia") == 0


def _cabeceras_de(bd, email: str) -> dict:
    from app.seguridad import emitir_token

    fila = bd.execute("select id from usuario where email = %s", (email,)).fetchone()
    token, _ = emitir_token(fila["id"])
    return {"Authorization": f"Bearer {token}"}
