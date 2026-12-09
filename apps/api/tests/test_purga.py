"""Purga (specs/009-purga-respaldo, contracts/purga.openapi.yaml).

Usan la base PostGIS real (migraciones 0001 a 0003): en local se omiten sin
base y en el CI corren siempre. Las fotos van a un directorio temporal.
"""

import logging
import os
import time

import psycopg
import pytest

from app import fotos
from app.config import get_settings
from app.main import app
from app.purga import purgar

TOKEN = "token-de-purga-solo-para-pruebas"
CRON = "secreto-del-cron-solo-para-pruebas"
UN_DIA = 24 * 3600
PLAZA = (-73.0503, -36.827)


@pytest.fixture(autouse=True)
def tokens(monkeypatch):
    monkeypatch.setattr(get_settings(), "purga_token", TOKEN)
    monkeypatch.setattr(get_settings(), "cron_secret", CRON)


@pytest.fixture
def almacen(tmp_path):
    reemplazo = fotos.AlmacenLocal(tmp_path / "fotos")
    app.dependency_overrides[fotos.almacen] = lambda: reemplazo
    yield reemplazo
    app.dependency_overrides.pop(fotos.almacen, None)


@pytest.fixture
def cuenta(crear_cuenta):
    return crear_cuenta(email="publicadora@example.com")


@pytest.fixture
def sembrar(bd, cuenta, almacen):
    """Inserta una oferta creada hace `segundos` segundos, con su foto en disco."""

    def _sembrar(segundos: float, estado: str = "aprobada", expira_en=None) -> dict:
        clave = fotos.nueva_clave("image/jpeg")
        almacen.guardar(clave, b"\xff\xd8\xff", "image/jpeg")
        vence = (
            "now() + make_interval(secs => %(expira)s)"
            if expira_en is not None
            else "now() - make_interval(secs => %(seg)s) + interval '24 hours'"
        )
        fila = bd.execute(
            "insert into oferta (descripcion, ubicacion, imagen_key, estado, "
            "categoria_id, user_id, created_at, expires_at) values "
            "('Leche entera a luca', "
            "ST_SetSRID(ST_MakePoint(%(lon)s, %(lat)s), 4326)::geography, "
            "%(clave)s, %(estado)s, 5, %(user)s, "
            f"now() - make_interval(secs => %(seg)s), {vence}) returning id",
            {
                "lon": PLAZA[0],
                "lat": PLAZA[1],
                "clave": clave,
                "estado": estado,
                "user": cuenta["id"],
                "seg": segundos,
                "expira": expira_en,
            },
        ).fetchone()
        return {"id": fila["id"], "clave": clave}

    return _sembrar


def purga(client, token=TOKEN, metodo="post"):
    return getattr(client, metodo)(
        "/purga", headers={"Authorization": f"Bearer {token}"}
    )


def existe(bd, oferta) -> bool:
    return (
        bd.execute("select 1 from oferta where id = %s", (oferta["id"],)).fetchone()
        is not None
    )


def foto_existe(almacen, oferta) -> bool:
    return (almacen.directorio / oferta["clave"]).exists()


def contar(bd, tabla: str) -> int:
    return bd.execute(f"select count(*) as n from {tabla}").fetchone()["n"]


# --- Token (FR-001, FR-013) ---


def test_sin_token_responde_401(client, bd, almacen):
    assert client.post("/purga").status_code == 401


def test_token_errado_responde_401(client, bd, almacen):
    assert purga(client, token="otro").status_code == 401


def test_sin_tokens_configurados_responde_503(client, bd, almacen, monkeypatch):
    monkeypatch.setattr(get_settings(), "purga_token", "")
    monkeypatch.setattr(get_settings(), "cron_secret", "")
    assert purga(client).status_code == 503


def test_el_cron_de_vercel_entra_por_get_con_cron_secret(client, bd, almacen):
    respuesta = purga(client, token=CRON, metodo="get")
    assert respuesta.status_code == 200
    assert respuesta.headers["cache-control"] == "no-store"


# --- Historia 1: purga de ofertas vencidas ---


def test_borra_la_vencida_con_su_foto_reportes_y_confirmaciones(
    client, bd, almacen, sembrar, crear_cuenta
):
    vencida = sembrar(UN_DIA + 1)  # 24 h y 1 s
    vigente = sembrar(3600)
    otra = crear_cuenta(email="validadora@example.com")
    for oferta in (vencida, vigente):
        bd.execute(
            "insert into reporte (user_id, oferta_id, motivo) "
            "values (%s, %s, 'agotada')",
            (otra["id"], oferta["id"]),
        )
        bd.execute(
            "insert into confirmacion (user_id, oferta_id) values (%s, %s)",
            (otra["id"], oferta["id"]),
        )

    respuesta = purga(client)

    assert respuesta.status_code == 200
    assert respuesta.json() == {
        "ofertas": 1,
        "fotos": 1,
        "fotos_fallidas": 0,
        "huerfanas": 0,
        "eventos": 0,
        "quedan": 0,
        "alerta": False,
        "huerfanas_error": False,
    }
    assert not existe(bd, vencida) and not foto_existe(almacen, vencida)
    assert existe(bd, vigente) and foto_existe(almacen, vigente)  # SC-002
    assert contar(bd, "reporte") == 1
    assert contar(bd, "confirmacion") == 1


@pytest.mark.parametrize("estado", ["pendiente", "aprobada", "rechazada"])
def test_borra_vencidas_en_cualquier_estado(client, bd, almacen, sembrar, estado):
    oferta = sembrar(UN_DIA + 60, estado=estado)  # P-3
    assert purga(client).json()["ofertas"] == 1
    assert not existe(bd, oferta) and not foto_existe(almacen, oferta)


def test_borra_las_ocultas_si_el_estado_existe(client, bd, almacen, sembrar):
    # El estado `oculta` llega con la migración 0004 de la 008; la purga no
    # depende de ella porque no filtra por estado.
    try:
        oferta = sembrar(UN_DIA + 60, estado="oculta")
    except psycopg.errors.CheckViolation:
        pytest.skip("El check de oferta.estado todavía no admite 'oculta' (0004)")
    assert purga(client).json()["ofertas"] == 1
    assert not existe(bd, oferta)


@pytest.mark.parametrize(
    ("segundos", "borrada"),
    [(UN_DIA - 60, False), (UN_DIA, True)],  # 23 h 59 min contra 24 h exactas
)
def test_borde_de_las_24_horas(bd, almacen, sembrar, segundos, borrada):
    oferta = sembrar(segundos)
    assert purgar(bd, almacen).ofertas == int(borrada)
    assert existe(bd, oferta) is not borrada
    assert foto_existe(almacen, oferta) is not borrada


def test_borra_por_creacion_aunque_expires_at_sea_futuro(client, bd, almacen, sembrar):
    # Si P-2 cambiara a "24 h desde la aprobación", la creación sigue mandando
    # (constitución IV: 25 h desde la creación).
    oferta = sembrar(25 * 3600, expira_en=3600)
    assert purga(client).json()["ofertas"] == 1
    assert not existe(bd, oferta)


def test_borra_eventos_de_mas_de_90_dias(client, bd, almacen, cuenta):
    for dias in (91, 89):
        bd.execute(
            "insert into evento_emisor (user_id, created_at, tipo) "
            "values (%s, now() - make_interval(days => %s), 'publicacion')",
            (cuenta["id"], dias),
        )
    assert purga(client).json()["eventos"] == 1
    restantes = bd.execute(
        "select extract(day from now() - created_at)::int as dias from evento_emisor"
    ).fetchall()
    assert [fila["dias"] for fila in restantes] == [89]


def test_evento_de_90_dias_exactos_se_borra(bd, almacen, cuenta):
    # Insertado con 90 días justos: cuando corre la purga ya pasaron unos
    # microsegundos más, así que cae en `created_at < now() - 90 días`.
    bd.execute(
        "insert into evento_emisor (user_id, created_at, tipo) "
        "values (%s, now() - interval '90 days', 'publicacion')",
        (cuenta["id"],),
    )
    assert purgar(bd, almacen).eventos == 1
    assert contar(bd, "evento_emisor") == 0


def test_es_idempotente(client, bd, almacen, sembrar):
    sembrar(UN_DIA + 60)
    assert purga(client).json()["ofertas"] == 1
    segunda = purga(client)
    assert segunda.status_code == 200
    assert segunda.json() == {
        "ofertas": 0,
        "fotos": 0,
        "fotos_fallidas": 0,
        "huerfanas": 0,
        "eventos": 0,
        "quedan": 0,
        "alerta": False,
        "huerfanas_error": False,
    }


def test_procesa_por_lotes_y_dice_cuantas_quedan(bd, almacen, sembrar):
    for _ in range(3):
        sembrar(UN_DIA + 60)
    resultado = purgar(bd, almacen, lote=2)
    assert (resultado.ofertas, resultado.quedan) == (2, 1)
    assert purgar(bd, almacen, lote=2).quedan == 0
    assert contar(bd, "oferta") == 0


def test_barre_fotos_huerfanas_de_mas_de_24_horas(client, bd, almacen, sembrar):
    vigente = sembrar(3600)
    vieja = fotos.nueva_clave("image/webp")
    nueva = fotos.nueva_clave("image/jpeg")
    for clave in (vieja, nueva, "nota.txt"):
        (almacen.directorio / clave).write_bytes(b"x")
    hace_25_h = time.time() - 25 * 3600
    for nombre in (vieja, "nota.txt"):
        os.utime(almacen.directorio / nombre, (hace_25_h, hace_25_h))
    # Una foto con oferta vigente nunca se barre, aunque el archivo sea viejo.
    os.utime(almacen.directorio / vigente["clave"], (hace_25_h, hace_25_h))

    assert purga(client).json()["huerfanas"] == 1
    assert not (almacen.directorio / vieja).exists()
    assert (almacen.directorio / nueva).exists()  # puede estar publicándose
    assert (almacen.directorio / "nota.txt").exists()  # no es una foto
    assert foto_existe(almacen, vigente)


def test_el_log_solo_trae_conteos(client, bd, almacen, sembrar, cuenta, caplog):
    oferta = sembrar(UN_DIA + 60)
    with caplog.at_level(logging.INFO, logger="radarofertas.purga"):
        purga(client)
    texto = "\n".join(
        r.getMessage() for r in caplog.records if r.name == "radarofertas.purga"
    )
    assert '"evento": "purga"' in texto
    datos = (str(oferta["id"]), oferta["clave"], "Leche", cuenta["email"], "-73.05")
    for dato in datos:
        assert dato not in texto  # FR-014


# --- Historia 3: fallas y reintentos ---


class AlmacenQueFalla(fotos.AlmacenLocal):
    """Falla al borrar las claves indicadas; con `todo`, el almacén entero cae."""

    def __init__(self, directorio, claves=(), todo=False):
        super().__init__(directorio)
        self.claves = set(claves)
        self.todo = todo

    def borrar_varias(self, claves):
        if self.todo:
            raise ConnectionError("R2 no responde")
        claves = list(claves)
        super().borrar_varias([c for c in claves if c not in self.claves])
        return {c for c in claves if c in self.claves}


def test_una_foto_que_falla_se_reintenta_en_la_siguiente(bd, almacen, sembrar):
    falla = sembrar(UN_DIA + 60)
    sana = sembrar(UN_DIA + 60)

    resultado = purgar(bd, AlmacenQueFalla(almacen.directorio, claves=[falla["clave"]]))

    assert (resultado.ofertas, resultado.fotos_fallidas, resultado.quedan) == (1, 1, 1)
    assert existe(bd, falla) and foto_existe(almacen, falla)
    assert not existe(bd, sana)
    # R2 vuelve: la siguiente ejecución la borra (RF-10 EX-1).
    assert purgar(bd, almacen).ofertas == 1
    assert not existe(bd, falla) and not foto_existe(almacen, falla)


def test_si_el_almacen_cae_no_borra_ninguna_fila(client, bd, almacen, sembrar):
    ofertas = [sembrar(UN_DIA + 60) for _ in range(2)]
    app.dependency_overrides[fotos.almacen] = lambda: AlmacenQueFalla(
        almacen.directorio, todo=True
    )
    respuesta = purga(client)
    assert respuesta.status_code == 200
    assert respuesta.json()["fotos_fallidas"] == 2
    assert respuesta.json()["ofertas"] == 0
    assert all(existe(bd, oferta) for oferta in ofertas)


@pytest.mark.parametrize(
    ("vencida_hace_min", "alerta"), [(10, False), (39, False), (41, True)]
)
def test_alerta_si_una_oferta_sigue_40_min_despues_de_vencer(
    bd, almacen, sembrar, vencida_hace_min, alerta
):
    oferta = sembrar(UN_DIA + vencida_hace_min * 60)
    falla = AlmacenQueFalla(almacen.directorio, claves=[oferta["clave"]])
    resultado = purgar(bd, falla)
    assert resultado.quedan == 1
    assert resultado.alerta is alerta


def test_si_falla_el_barrido_de_huerfanas_la_purga_sigue(client, bd, almacen, sembrar):
    oferta = sembrar(UN_DIA + 60)

    class ListadoQueFalla(fotos.AlmacenLocal):
        def anteriores_a(self, limite):
            raise ConnectionError("R2 no responde")

    resultado = purgar(bd, ListadoQueFalla(almacen.directorio))
    assert (resultado.ofertas, resultado.huerfanas) == (1, 0)
    assert resultado.huerfanas_error is True  # el workflow lo avisa
    assert not existe(bd, oferta)


# --- Backend R2 de la purga (sin red: cliente S3 falso) ---


class ClienteR2Falso:
    def __init__(self, errores=(), objetos=()):
        self.errores = set(errores)
        self.objetos = list(objetos)
        self.lotes = []

    def delete_objects(self, Bucket, Delete):
        claves = [o["Key"] for o in Delete["Objects"]]
        self.lotes.append((Bucket, len(claves), Delete["Quiet"]))
        errores = [
            {"Key": c, "Code": "InternalError"} for c in claves if c in self.errores
        ]
        return {"Errors": errores} if errores else {}

    def get_paginator(self, operacion):
        assert operacion == "list_objects_v2"
        objetos = self.objetos

        class Paginador:
            def paginate(self, Bucket):
                yield {"Contents": objetos[:2]}
                yield {"Contents": objetos[2:]}
                yield {}  # página vacía: sin "Contents"

        return Paginador()


def test_r2_borra_en_lotes_de_1000_y_devuelve_las_fallidas():
    claves = [fotos.nueva_clave("image/jpeg") for _ in range(1500)]
    cliente = ClienteR2Falso(errores=[claves[3]])
    fallidas = fotos.AlmacenR2(cliente, "fotos").borrar_varias(claves + [claves[0]])
    assert fallidas == {claves[3]}
    assert cliente.lotes == [("fotos", 1000, True), ("fotos", 500, True)]


def test_r2_lista_solo_fotos_validas_anteriores_al_limite():
    from datetime import datetime, timedelta, timezone

    ahora = datetime.now(timezone.utc)
    vieja, nueva = fotos.nueva_clave("image/jpeg"), fotos.nueva_clave("image/webp")
    cliente = ClienteR2Falso(
        objetos=[
            {"Key": vieja, "LastModified": ahora - timedelta(hours=25)},
            {"Key": nueva, "LastModified": ahora - timedelta(hours=1)},
            {"Key": "respaldos/x.dump", "LastModified": ahora - timedelta(days=3)},
        ]
    )
    limite = ahora - timedelta(hours=24)
    assert fotos.AlmacenR2(cliente, "fotos").anteriores_a(limite) == [vieja]


def test_almacen_local_ignora_claves_no_validas_y_directorio_inexistente(tmp_path):
    from datetime import datetime, timezone

    local = fotos.AlmacenLocal(tmp_path / "no-existe")
    assert local.anteriores_a(datetime.now(timezone.utc)) == []
    assert local.borrar_varias(["../fuera.jpg"]) == set()
