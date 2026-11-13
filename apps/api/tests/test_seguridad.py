"""Pruebas unitarias de contraseñas y tokens (CI-2). No usan base de datos."""

from datetime import datetime, timedelta, timezone
from uuid import uuid4

import jwt

from app.config import get_settings
from app.seguridad import (
    ALGORITMO,
    emitir_token,
    hash_de_relleno,
    hash_password,
    leer_token,
    necesita_rehash,
    verificar_password,
)

# La misma clave con que firma la aplicación: en CI viene de la variable de
# entorno y en local de conftest.py.
CLAVE_DE_PRUEBAS = get_settings().jwt_secret


def test_el_hash_es_argon2id_y_no_contiene_la_password():
    resultado = hash_password("mi-clave-secreta")
    assert resultado.startswith("$argon2id$")
    assert "mi-clave-secreta" not in resultado


def test_dos_hashes_de_la_misma_password_son_distintos():
    assert hash_password("mi-clave-secreta") != hash_password("mi-clave-secreta")


def test_verifica_la_password_correcta_y_rechaza_otra():
    resultado = hash_password("mi-clave-secreta")
    assert verificar_password(resultado, "mi-clave-secreta") is True
    assert verificar_password(resultado, "otra-clave") is False


def test_un_hash_mal_formado_no_verifica():
    assert verificar_password("esto-no-es-un-hash", "mi-clave-secreta") is False


def test_un_hash_recien_creado_no_necesita_rehacerse():
    assert necesita_rehash(hash_password("mi-clave-secreta")) is False


def test_el_hash_de_relleno_no_verifica_passwords_reales():
    assert verificar_password(hash_de_relleno(), "mi-clave-secreta") is False


def test_el_token_se_lee_de_vuelta_con_el_id():
    cuenta_id = uuid4()
    token, _ = emitir_token(cuenta_id)
    assert leer_token(token) == cuenta_id


def test_el_token_lleva_solo_sub_iat_y_exp():
    token, _ = emitir_token(uuid4())
    datos = jwt.decode(token, CLAVE_DE_PRUEBAS, algorithms=[ALGORITMO])
    assert set(datos) == {"sub", "iat", "exp"}


def test_el_token_vence_a_los_7_dias():
    emision = datetime(2026, 11, 12, 12, 0, tzinfo=timezone.utc)
    _, vencimiento = emitir_token(uuid4(), ahora=emision)
    assert vencimiento == emision + timedelta(days=7)


def test_un_token_vencido_se_rechaza():
    hace_ocho_dias = datetime.now(timezone.utc) - timedelta(days=8)
    token, _ = emitir_token(uuid4(), ahora=hace_ocho_dias)
    assert leer_token(token) is None


def test_un_token_adulterado_se_rechaza():
    token, _ = emitir_token(uuid4())
    cabecera, cuerpo, firma = token.split(".")
    otro_cuerpo = cuerpo[:-1] + ("A" if cuerpo[-1] != "A" else "B")
    assert leer_token(f"{cabecera}.{otro_cuerpo}.{firma}") is None


def test_un_token_firmado_con_otra_clave_se_rechaza():
    ahora = datetime.now(timezone.utc)
    token = jwt.encode(
        {"sub": str(uuid4()), "iat": ahora, "exp": ahora + timedelta(days=1)},
        "otra-clave-distinta-tambien-de-mas-de-32-caracteres",
        algorithm=ALGORITMO,
    )
    assert leer_token(token) is None


def test_un_token_sin_vencimiento_se_rechaza():
    token = jwt.encode(
        {"sub": str(uuid4()), "iat": datetime.now(timezone.utc)},
        CLAVE_DE_PRUEBAS,
        algorithm=ALGORITMO,
    )
    assert leer_token(token) is None


def test_un_token_cuyo_sub_no_es_un_uuid_se_rechaza():
    ahora = datetime.now(timezone.utc)
    token = jwt.encode(
        {"sub": "no-es-un-uuid", "iat": ahora, "exp": ahora + timedelta(days=1)},
        CLAVE_DE_PRUEBAS,
        algorithm=ALGORITMO,
    )
    assert leer_token(token) is None


def test_texto_que_no_es_un_token_se_rechaza():
    assert leer_token("no-es-un-token") is None
