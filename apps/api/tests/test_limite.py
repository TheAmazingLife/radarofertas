"""Límite de publicaciones por cuenta (specs/008-reportes-control-cuenta,
historia 2; RF-11, RNF-S-2).

Integración contra la base PostGIS real. Reusa la ayuda de las pruebas de
publicar (003).
"""

import uuid
from concurrent.futures import ThreadPoolExecutor

import pytest

from app.control_cuenta import mensaje_limite
from tests.test_ofertas import almacen, contar, guardadas, publicar  # noqa: F401


def eventos_publicacion(bd, cuenta, hace: str) -> None:
    """Siembra un evento de publicación de hace `hace` (intervalo SQL)."""
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, now() - %s::interval, 'publicacion')",
        (cuenta["id"], hace),
    )


def test_la_cuarta_publicacion_en_10_minutos_recibe_429(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    cuenta = crear_cuenta()

    codigos = [publicar(client, cuenta).status_code for _ in range(3)]
    cuarta = publicar(client, cuenta)

    assert codigos == [201, 201, 201]
    assert cuarta.status_code == 429
    espera = int(cuarta.headers["Retry-After"])
    assert 590 <= espera <= 600
    assert cuarta.json()["detail"] == mensaje_limite(espera)
    assert "10 minutos" in cuarta.json()["detail"]
    assert contar(bd, "oferta") == 3
    assert contar(bd, "evento_emisor") == 3
    assert len(guardadas(almacen)) == 3  # la cuarta no subió foto


def test_el_tiempo_restante_lo_marca_la_primera_de_la_ventana(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    cuenta = crear_cuenta()
    eventos_publicacion(bd, cuenta, "9 minutes")
    eventos_publicacion(bd, cuenta, "5 minutes")
    eventos_publicacion(bd, cuenta, "1 minute")

    respuesta = publicar(client, cuenta)

    assert respuesta.status_code == 429
    assert 55 <= int(respuesta.headers["Retry-After"]) <= 61
    assert "1 minuto." in respuesta.json()["detail"]


def test_pasada_la_ventana_desde_la_primera_se_acepta(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    cuenta = crear_cuenta()
    eventos_publicacion(bd, cuenta, "10 minutes 1 second")
    eventos_publicacion(bd, cuenta, "5 minutes")
    eventos_publicacion(bd, cuenta, "1 minute")

    assert publicar(client, cuenta).status_code == 201
    # Ahora sí hay 3 en la ventana.
    assert publicar(client, cuenta).status_code == 429


def test_el_limite_es_por_cuenta(client, bd, crear_cuenta, almacen):  # noqa: F811
    una = crear_cuenta(email="una@example.com")
    otra = crear_cuenta(email="otra@example.com")
    for _ in range(3):
        eventos_publicacion(bd, una, "1 minute")

    assert publicar(client, una).status_code == 429
    assert publicar(client, otra).status_code == 201


def test_un_reintento_con_el_mismo_id_no_cuenta(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    cuenta = crear_cuenta()
    id_borrador = str(uuid.uuid4())

    respuestas = [publicar(client, cuenta, id=id_borrador) for _ in range(4)]

    assert [r.status_code for r in respuestas] == [201, 200, 200, 200]
    assert publicar(client, cuenta).status_code == 201


def test_20_publicaciones_concurrentes_dejan_3_aceptadas_y_17_con_429(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    """RNF-S-2; TC-08; SC-003."""
    cuenta = crear_cuenta()

    with ThreadPoolExecutor(max_workers=20) as pool:
        respuestas = list(pool.map(lambda _: publicar(client, cuenta), range(20)))

    codigos = sorted(r.status_code for r in respuestas)
    assert codigos == [201] * 3 + [429] * 17
    assert contar(bd, "oferta") == 3
    assert contar(bd, "evento_emisor") == 3
    # Las fotos de las rechazadas dentro de la transacción se borraron.
    assert len(guardadas(almacen)) == 3


@pytest.mark.parametrize("hace", ["1 hour", "6 days 23 hours"])
def test_una_cuenta_suspendida_por_advertencias_recibe_403(
    client, bd, crear_cuenta, almacen, hace  # noqa: F811
):
    """La suspensión rige con el JWT vigente (RF-11 EX-1; PRD §6.3)."""
    cuenta = crear_cuenta()
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, now() - %s::interval, 'suspension')",
        (cuenta["id"], hace),
    )

    respuesta = publicar(client, cuenta)

    assert respuesta.status_code == 403
    assert contar(bd, "oferta") == 0


def test_la_suspension_se_levanta_sola_a_los_7_dias(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    """PRD §13.5, P-13; SC-007."""
    cuenta = crear_cuenta()
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, now() - interval '7 days 1 second', 'suspension')",
        (cuenta["id"],),
    )

    assert publicar(client, cuenta).status_code == 201


def test_un_reintento_simultaneo_de_la_tercera_no_recibe_429(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    """El reintento ve la oferta creada antes de contar la ventana."""
    cuenta = crear_cuenta()
    eventos_publicacion(bd, cuenta, "2 minutes")
    eventos_publicacion(bd, cuenta, "1 minute")
    id_borrador = str(uuid.uuid4())

    with ThreadPoolExecutor(max_workers=4) as pool:
        respuestas = list(
            pool.map(lambda _: publicar(client, cuenta, id=id_borrador), range(4))
        )

    assert sorted(r.status_code for r in respuestas) == [200, 200, 200, 201]
    assert contar(bd, "oferta") == 1
    assert len(guardadas(almacen)) == 1


def test_reintentar_una_oferta_ya_oculta_devuelve_su_estado(
    client, bd, crear_cuenta, almacen  # noqa: F811
):
    cuenta = crear_cuenta()
    id_borrador = str(uuid.uuid4())
    assert publicar(client, cuenta, id=id_borrador).status_code == 201
    bd.execute("update oferta set estado = 'oculta' where id = %s", (id_borrador,))

    respuesta = publicar(client, cuenta, id=id_borrador)

    assert respuesta.status_code == 200
    assert respuesta.json()["estado"] == "oculta"
