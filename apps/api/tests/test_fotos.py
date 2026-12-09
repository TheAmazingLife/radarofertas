"""Almacenamiento de fotos (contracts/fotos.md). No necesitan la base de datos."""

import pytest
from fastapi import HTTPException

from app import fotos
from app.config import get_settings

JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 16
WEBP = b"RIFF\x10\x00\x00\x00WEBPVP8 " + b"\x00" * 8
PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 16


@pytest.fixture
def ajustes(monkeypatch):
    """Cambia variables de entorno y relee la configuración."""

    def _poner(**variables: str) -> None:
        for nombre, valor in variables.items():
            monkeypatch.setenv(nombre, valor)
        get_settings.cache_clear()

    get_settings.cache_clear()
    yield _poner
    monkeypatch.undo()
    get_settings.cache_clear()


def test_tipo_de_reconoce_jpeg_y_webp_por_su_contenido():
    assert fotos.tipo_de(JPEG) == "image/jpeg"
    assert fotos.tipo_de(WEBP) == "image/webp"


@pytest.mark.parametrize("datos", [PNG, b"", b"RIFF", b"RIFF\x00\x00\x00\x00WAVE"])
def test_tipo_de_rechaza_lo_que_no_es_webp_ni_jpeg(datos):
    assert fotos.tipo_de(datos) is None


def test_nueva_clave_tiene_la_extension_del_tipo_y_no_se_repite():
    claves = {fotos.nueva_clave("image/webp") for _ in range(100)}
    assert len(claves) == 100
    assert all(fotos.clave_valida(c) and c.endswith(".webp") for c in claves)
    assert fotos.nueva_clave("image/jpeg").endswith(".jpg")


@pytest.mark.parametrize(
    "clave",
    ["../../etc/passwd", "a.webp", "Xq3v9bT0kL2mN8pR4sW1yA.png", "", "a/b.jpg"],
)
def test_clave_valida_rechaza_rutas_y_extensiones_ajenas(clave):
    assert not fotos.clave_valida(clave)


def test_url_publica_usa_la_base_configurada(ajustes):
    ajustes(FOTOS_URL_BASE="https://fotos.example.com/")
    assert (
        fotos.url_publica("Xq3v9bT0kL2mN8pR4sW1yA.webp")
        == "https://fotos.example.com/Xq3v9bT0kL2mN8pR4sW1yA.webp"
    )


def test_almacen_local_guarda_y_borra(tmp_path):
    almacen = fotos.AlmacenLocal(tmp_path / "fotos")
    clave = fotos.nueva_clave("image/jpeg")

    almacen.guardar(clave, JPEG, "image/jpeg")
    assert (tmp_path / "fotos" / clave).read_bytes() == JPEG

    almacen.borrar(clave)
    assert not (tmp_path / "fotos" / clave).exists()
    # Borrar dos veces no falla: la purga puede repetir.
    almacen.borrar(clave)


def test_almacen_local_no_sale_de_su_directorio(tmp_path):
    almacen = fotos.AlmacenLocal(tmp_path)
    with pytest.raises(ValueError):
        almacen.guardar("../fuera.jpg", JPEG, "image/jpeg")


class ClienteS3Falso:
    def __init__(self) -> None:
        self.llamadas: list[tuple[str, dict]] = []

    def put_object(self, **kwargs) -> None:
        self.llamadas.append(("put_object", kwargs))

    def delete_object(self, **kwargs) -> None:
        self.llamadas.append(("delete_object", kwargs))


def test_almacen_r2_llama_a_la_api_s3_con_los_argumentos_esperados():
    cliente = ClienteS3Falso()
    almacen = fotos.AlmacenR2(cliente, "radarofertas-fotos")

    almacen.guardar("Xq3v9bT0kL2mN8pR4sW1yA.webp", WEBP, "image/webp")
    almacen.borrar("Xq3v9bT0kL2mN8pR4sW1yA.webp")

    assert cliente.llamadas == [
        (
            "put_object",
            {
                "Bucket": "radarofertas-fotos",
                "Key": "Xq3v9bT0kL2mN8pR4sW1yA.webp",
                "Body": WEBP,
                "ContentType": "image/webp",
            },
        ),
        (
            "delete_object",
            {"Bucket": "radarofertas-fotos", "Key": "Xq3v9bT0kL2mN8pR4sW1yA.webp"},
        ),
    ]


def test_almacen_por_defecto_es_local(ajustes, tmp_path, monkeypatch):
    monkeypatch.delenv("VERCEL", raising=False)
    ajustes(FOTOS_BACKEND="local", FOTOS_DIR=str(tmp_path))
    elegido = fotos.almacen()
    assert isinstance(elegido, fotos.AlmacenLocal)
    assert elegido.directorio == tmp_path


def test_almacen_local_en_vercel_se_niega_a_guardar(ajustes):
    ajustes(FOTOS_BACKEND="local", VERCEL="1")
    with pytest.raises(HTTPException) as error:
        fotos.almacen()
    assert error.value.status_code == 503


def test_almacen_r2_sin_credenciales_responde_503(ajustes):
    ajustes(FOTOS_BACKEND="r2", R2_BUCKET="", R2_ENDPOINT_URL="")
    with pytest.raises(HTTPException) as error:
        fotos.almacen()
    assert error.value.status_code == 503


def test_almacen_r2_con_credenciales_crea_el_cliente(ajustes, monkeypatch):
    creados = []
    monkeypatch.setattr(
        fotos, "_cliente_r2", lambda *args: creados.append(args) or ClienteS3Falso()
    )
    ajustes(
        FOTOS_BACKEND="r2",
        R2_ENDPOINT_URL="https://cuenta.r2.cloudflarestorage.com",
        R2_BUCKET="radarofertas-fotos",
        R2_ACCESS_KEY_ID="id",
        R2_SECRET_ACCESS_KEY="secreto",
    )
    elegido = fotos.almacen()
    assert isinstance(elegido, fotos.AlmacenR2)
    assert elegido.bucket == "radarofertas-fotos"
    assert creados == [("https://cuenta.r2.cloudflarestorage.com", "id", "secreto")]


def test_cliente_r2_usa_el_endpoint_y_las_sumas_cuando_se_requieren():
    """Crea un cliente real de boto3, sin conectarse a la red."""
    cliente = fotos._cliente_r2.__wrapped__(
        "https://cuenta.r2.cloudflarestorage.com", "id", "secreto"
    )
    assert cliente.meta.endpoint_url == "https://cuenta.r2.cloudflarestorage.com"
    assert cliente.meta.config.request_checksum_calculation == "when_required"
    assert cliente.meta.config.response_checksum_validation == "when_required"
    # Tiempos acotados para la purga (specs/009-purga-respaldo).
    assert cliente.meta.config.connect_timeout == 5
    assert cliente.meta.config.read_timeout == 20
    assert cliente.meta.config.retries["total_max_attempts"] == 2
