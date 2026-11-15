"""Publicar una oferta (specs/003-publicar-oferta, contracts/publicar.openapi.yaml).

Integración contra la base PostGIS real (migraciones 0001 a 0003). El
almacenamiento de fotos se reemplaza por un AlmacenLocal en un directorio
temporal de cada prueba.
"""

import logging
import uuid
from datetime import timedelta

import psycopg
import pytest

from app import fotos
from app.main import app
from app.routers import ofertas

PLAZA = {"lat": "-36.827", "lon": "-73.0503"}  # Plaza de la Independencia
JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 1024
WEBP = b"RIFF\x10\x00\x00\x00WEBPVP8 " + b"\x00" * 1024
PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 1024


@pytest.fixture
def almacen(tmp_path):
    """Reemplaza el almacenamiento de fotos durante la prueba."""
    reemplazo = fotos.AlmacenLocal(tmp_path / "fotos")
    app.dependency_overrides[fotos.almacen] = lambda: reemplazo
    yield reemplazo
    app.dependency_overrides.pop(fotos.almacen, None)


def guardadas(almacen) -> list[str]:
    if not almacen.directorio.exists():
        return []
    return sorted(p.name for p in almacen.directorio.iterdir())


def publicar(client, cuenta=None, foto=JPEG, tipo="image/jpeg", **campos):
    datos = {"descripcion": "Protector solar 2x1", "categoria_id": "5", **PLAZA}
    datos.update(campos)
    datos = {k: v for k, v in datos.items() if v is not None}
    archivos = {"foto": ("foto.jpg", foto, tipo)} if foto is not None else None
    cabeceras = cuenta["cabeceras"] if cuenta else {}
    return client.post("/ofertas", data=datos, files=archivos, headers=cabeceras)


def contar(bd, tabla: str) -> int:
    return bd.execute(f"select count(*) as n from {tabla}").fetchone()["n"]


# --- Historia 1: publicar ---------------------------------------------------


def test_publicar_crea_la_oferta_pendiente_con_su_foto_y_su_evento(
    client, bd, crear_cuenta, almacen
):
    cuenta = crear_cuenta()

    respuesta = publicar(client, cuenta)

    assert respuesta.status_code == 201
    cuerpo = respuesta.json()
    assert cuerpo["estado"] == "pendiente"
    fila = bd.execute(
        "select descripcion, estado, user_id, categoria_id, imagen_key, precio_ref, "
        "expires_at - created_at as vigencia, "
        "ST_Y(ubicacion::geometry) as lat, ST_X(ubicacion::geometry) as lon "
        "from oferta where id = %s",
        (cuerpo["id"],),
    ).fetchone()
    assert fila["descripcion"] == "Protector solar 2x1"
    assert fila["estado"] == "pendiente"
    assert fila["user_id"] == cuenta["id"]
    assert fila["categoria_id"] == 5
    assert fila["precio_ref"] is None
    assert fila["vigencia"] == timedelta(hours=24)
    assert fila["lat"] == pytest.approx(-36.827)
    assert fila["lon"] == pytest.approx(-73.0503)
    assert guardadas(almacen) == [fila["imagen_key"]]
    assert (almacen.directorio / fila["imagen_key"]).read_bytes() == JPEG

    eventos = bd.execute("select user_id, tipo from evento_emisor").fetchall()
    assert eventos == [{"user_id": cuenta["id"], "tipo": "publicacion"}]


def test_publicar_acepta_webp_y_guarda_la_extension_que_corresponde(
    client, bd, crear_cuenta, almacen
):
    respuesta = publicar(client, crear_cuenta(), foto=WEBP, tipo="image/webp")
    assert respuesta.status_code == 201
    (clave,) = guardadas(almacen)
    assert clave.endswith(".webp")


def test_la_respuesta_tiene_la_forma_del_contrato(client, bd, crear_cuenta, almacen):
    cuerpo = publicar(client, crear_cuenta()).json()
    assert set(cuerpo) == {"id", "estado", "created_at", "expires_at"}


def test_el_html_se_guarda_como_texto(client, bd, crear_cuenta, almacen):
    texto = "<script>alert(1)</script> 2x1"
    respuesta = publicar(client, crear_cuenta(), descripcion=texto)
    assert respuesta.status_code == 201
    fila = bd.execute("select descripcion from oferta").fetchone()
    assert fila["descripcion"] == texto


def test_la_descripcion_se_guarda_sin_espacios_alrededor(
    client, bd, crear_cuenta, almacen
):
    publicar(client, crear_cuenta(), descripcion="  Pan $990  ")
    assert bd.execute("select descripcion from oferta").fetchone() == {
        "descripcion": "Pan $990"
    }


def test_categorias_entrega_las_siete_en_orden(client, bd):
    respuesta = client.get("/ofertas/categorias")
    assert respuesta.status_code == 200
    categorias = respuesta.json()
    assert [c["id"] for c in categorias] == [1, 2, 3, 4, 5, 6, 7]
    assert categorias[4]["nombre"] == "Farmacias y cuidado personal"
    assert set(categorias[0]) == {"id", "nombre", "icono_slug", "orden_ui"}


def test_la_foto_guardada_se_puede_ver(client, bd, crear_cuenta, almacen):
    publicar(client, crear_cuenta(), foto=WEBP, tipo="image/webp")
    (clave,) = guardadas(almacen)

    respuesta = client.get(f"/ofertas/fotos/{clave}")

    assert respuesta.status_code == 200
    assert respuesta.headers["content-type"] == "image/webp"
    assert respuesta.content == WEBP


@pytest.mark.parametrize(
    "clave", ["Xq3v9bT0kL2mN8pR4sW1yA.webp", "..%2F..%2Fetc%2Fpasswd", "nada.png"]
)
def test_una_foto_inexistente_o_invalida_responde_404(client, almacen, clave):
    assert client.get(f"/ofertas/fotos/{clave}").status_code == 404


def test_con_r2_la_api_no_sirve_fotos(client):
    app.dependency_overrides[fotos.almacen] = lambda: fotos.AlmacenR2(None, "b")
    try:
        respuesta = client.get("/ofertas/fotos/Xq3v9bT0kL2mN8pR4sW1yA.webp")
    finally:
        app.dependency_overrides.pop(fotos.almacen, None)
    assert respuesta.status_code == 404


def test_los_logs_no_guardan_la_descripcion_ni_las_coordenadas(
    client, bd, crear_cuenta, almacen, caplog
):
    cuenta = crear_cuenta()
    caplog.set_level(logging.DEBUG)

    assert publicar(client, cuenta, descripcion="Leche Soprole 3x2").status_code == 201

    assert caplog.records, "se esperaba al menos la línea de la solicitud"
    assert "Soprole" not in caplog.text
    assert "36.827" not in caplog.text
    assert "73.0503" not in caplog.text
    assert str(cuenta["id"]) not in caplog.text


# --- Historia 2: corregir antes de publicar ---------------------------------


@pytest.mark.parametrize(
    ("campos", "mensaje"),
    [
        ({"descripcion": ""}, "Escribe una descripción o un precio."),
        ({"descripcion": "    "}, "Escribe una descripción o un precio."),
        ({"descripcion": None}, "Escribe una descripción o un precio."),
        (
            {"descripcion": "x" * 141},
            "La descripción puede tener hasta 140 caracteres.",
        ),
        ({"categoria_id": ""}, "Elige una categoría."),
        ({"categoria_id": "abc"}, "Elige una categoría."),
        ({"categoria_id": "99"}, "Elige una categoría de la lista."),
        ({"lat": None}, "Falta la ubicación del local."),
        ({"lon": "oeste"}, "Falta la ubicación del local."),
        ({"id": "no-es-un-uuid"}, "El identificador de la oferta no es válido."),
    ],
)
def test_datos_invalidos_responden_422_con_un_mensaje_legible(
    client, bd, crear_cuenta, almacen, campos, mensaje
):
    respuesta = publicar(client, crear_cuenta(), **campos)
    assert respuesta.status_code == 422
    assert respuesta.json() == {"detail": mensaje}
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []


def test_140_caracteres_con_emojis_se_aceptan(client, bd, crear_cuenta, almacen):
    texto = "🔥" * 140  # 140 caracteres; más de 140 unidades UTF-16
    assert publicar(client, crear_cuenta(), descripcion=texto).status_code == 201


@pytest.mark.parametrize(
    ("lat", "lon"),
    [
        ("-36.6066", "-72.1034"),  # Chillán
        ("-36.4", "-73.0"),  # al norte
        ("-37.2", "-73.0"),  # al sur
        ("-36.8", "-73.3"),  # en el mar
        ("-36.8", "-72.8"),  # al este
        ("nan", "nan"),
        ("inf", "-73.0"),
    ],
)
def test_un_pin_fuera_del_area_se_rechaza_con_una_explicacion(
    client, bd, crear_cuenta, almacen, lat, lon
):
    respuesta = publicar(client, crear_cuenta(), lat=lat, lon=lon)
    assert respuesta.status_code == 422
    assert "fuera del área de servicio" in respuesta.json()["detail"]
    assert contar(bd, "oferta") == 0


@pytest.mark.parametrize(
    ("lat", "lon"), [("-37.15", "-73.25"), ("-36.50", "-72.85")]
)
def test_el_borde_del_area_esta_dentro(client, bd, crear_cuenta, almacen, lat, lon):
    assert publicar(client, crear_cuenta(), lat=lat, lon=lon).status_code == 201


def test_sin_foto_responde_422(client, bd, crear_cuenta, almacen):
    respuesta = publicar(client, crear_cuenta(), foto=None)
    assert respuesta.status_code == 422
    assert respuesta.json() == {"detail": "Falta la foto."}


def test_una_foto_de_mas_de_500_kb_responde_413(client, bd, crear_cuenta, almacen):
    pesada = b"\xff\xd8\xff" + b"\x00" * (500 * 1024)
    respuesta = publicar(client, crear_cuenta(), foto=pesada)
    assert respuesta.status_code == 413
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []


def test_una_foto_de_exactamente_500_kb_se_acepta(client, bd, crear_cuenta, almacen):
    justa = b"\xff\xd8\xff" + b"\x00" * (500 * 1024 - 3)
    assert publicar(client, crear_cuenta(), foto=justa).status_code == 201


def test_un_png_responde_415_aunque_diga_ser_jpeg(client, bd, crear_cuenta, almacen):
    respuesta = publicar(client, crear_cuenta(), foto=PNG, tipo="image/jpeg")
    assert respuesta.status_code == 415
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []


class AlmacenQueFalla(fotos.AlmacenLocal):
    def __init__(self, directorio, falla_guardar=False, falla_borrar=False):
        super().__init__(directorio)
        self.falla_guardar = falla_guardar
        self.falla_borrar = falla_borrar

    def guardar(self, clave, datos, tipo):
        if self.falla_guardar:
            raise OSError("almacenamiento caído")
        super().guardar(clave, datos, tipo)

    def borrar(self, clave):
        if self.falla_borrar:
            raise OSError("almacenamiento caído")
        super().borrar(clave)


def test_si_falla_el_almacenamiento_no_se_crea_la_oferta(
    client, bd, crear_cuenta, tmp_path
):
    app.dependency_overrides[fotos.almacen] = lambda: AlmacenQueFalla(
        tmp_path, falla_guardar=True
    )
    try:
        respuesta = publicar(client, crear_cuenta())
    finally:
        app.dependency_overrides.pop(fotos.almacen, None)

    assert respuesta.status_code == 503
    assert respuesta.json() == {
        "detail": "No pudimos guardar la foto. Inténtalo de nuevo."
    }
    assert contar(bd, "oferta") == 0
    assert contar(bd, "evento_emisor") == 0


def _base_caida(*args, **kwargs):
    raise psycopg.OperationalError("base caída (simulada)")


def test_si_falla_la_base_se_borra_la_foto(
    client, bd, crear_cuenta, almacen, monkeypatch, caplog
):
    cuenta = crear_cuenta()
    monkeypatch.setattr(ofertas, "_insertar", _base_caida)
    caplog.set_level(logging.DEBUG)

    respuesta = publicar(client, cuenta, descripcion="Leche Soprole 3x2")

    assert respuesta.status_code == 503
    assert respuesta.json() == {
        "detail": "No pudimos guardar tu oferta. Inténtalo de nuevo."
    }
    assert guardadas(almacen) == []
    assert contar(bd, "oferta") == 0
    assert "Soprole" not in caplog.text


def test_si_fallan_la_base_y_el_borrado_responde_503_igual(
    client, bd, crear_cuenta, tmp_path, monkeypatch, caplog
):
    monkeypatch.setattr(ofertas, "_insertar", _base_caida)
    app.dependency_overrides[fotos.almacen] = lambda: AlmacenQueFalla(
        tmp_path, falla_borrar=True
    )
    try:
        respuesta = publicar(client, crear_cuenta())
    finally:
        app.dependency_overrides.pop(fotos.almacen, None)

    assert respuesta.status_code == 503
    assert "foto huérfana" in caplog.text  # para que la purga la barra


def test_si_el_evento_falla_tampoco_queda_la_oferta(
    client, bd, crear_cuenta, almacen
):
    """La oferta y su evento van en la misma transacción (research.md D4)."""
    cuenta = crear_cuenta()
    # Una restricción temporal hace fallar el insert del evento, que va
    # después del de la oferta.
    bd.execute(
        "alter table evento_emisor add constraint prueba_sin_eventos "
        "check (tipo <> 'publicacion') not valid"
    )
    try:
        respuesta = publicar(client, cuenta)
    finally:
        bd.execute("alter table evento_emisor drop constraint prueba_sin_eventos")

    assert respuesta.status_code == 503
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []


def test_el_mismo_id_dos_veces_crea_una_sola_oferta(client, bd, crear_cuenta, almacen):
    cuenta = crear_cuenta()
    id_borrador = str(uuid.uuid4())

    primera = publicar(client, cuenta, id=id_borrador)
    segunda = publicar(client, cuenta, id=id_borrador)

    assert primera.status_code == 201
    assert segunda.status_code == 200
    assert primera.json() == segunda.json()
    assert primera.json()["id"] == id_borrador
    assert contar(bd, "oferta") == 1
    assert contar(bd, "evento_emisor") == 1
    assert len(guardadas(almacen)) == 1


def test_dos_envios_simultaneos_con_el_mismo_id_dejan_una_oferta(
    client, bd, crear_cuenta, almacen, monkeypatch
):
    """La segunda solicitud no ve la primera y choca con la llave primaria."""
    cuenta = crear_cuenta()
    id_borrador = str(uuid.uuid4())
    assert publicar(client, cuenta, id=id_borrador).status_code == 201

    buscar_real = ofertas._buscar
    llamadas = []

    def no_la_ve_la_primera_vez(conn, oferta_id):
        llamadas.append(oferta_id)
        return None if len(llamadas) == 1 else buscar_real(conn, oferta_id)

    monkeypatch.setattr(ofertas, "_buscar", no_la_ve_la_primera_vez)
    segunda = publicar(client, cuenta, id=id_borrador)

    assert segunda.status_code == 200
    assert segunda.json()["id"] == id_borrador
    assert contar(bd, "oferta") == 1
    assert contar(bd, "evento_emisor") == 1
    assert len(guardadas(almacen)) == 1  # la foto del segundo envío se borró


def test_un_id_de_otra_cuenta_responde_409(client, bd, crear_cuenta, almacen):
    id_borrador = str(uuid.uuid4())
    publicar(client, crear_cuenta(), id=id_borrador)

    otra = crear_cuenta(email="otra@example.com")
    respuesta = publicar(client, otra, id=id_borrador)

    assert respuesta.status_code == 409
    assert contar(bd, "oferta") == 1
    assert len(guardadas(almacen)) == 1


# --- Historia 3: publicación bloqueada por la cuenta -------------------------


def test_sin_sesion_responde_401_y_no_guarda_nada(client, bd, almacen):
    respuesta = publicar(client)
    assert respuesta.status_code == 401
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []


def test_cuenta_suspendida_responde_403_y_no_guarda_nada(
    client, bd, crear_cuenta, almacen
):
    respuesta = publicar(client, crear_cuenta(estado="suspendido"))
    assert respuesta.status_code == 403
    assert "suspendida" in respuesta.json()["detail"]
    assert contar(bd, "oferta") == 0
    assert guardadas(almacen) == []
