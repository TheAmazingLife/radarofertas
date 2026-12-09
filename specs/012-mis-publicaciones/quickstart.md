# Quickstart: validar la 012

Requisitos y comandos generales en `AGENTS.md`. Contrato en [contracts/mis-ofertas.openapi.yaml](contracts/mis-ofertas.openapi.yaml).

## Automático

```bash
docker compose up db        # PostGIS con 0001..0004
cd apps/api && .venv/bin/python -m flake8 && .venv/bin/python -m pytest tests/test_mis_ofertas.py
```

| Escenario (spec) | Prueba en `test_mis_ofertas.py` |
|---|---|
| H1-1, FR-003 | `test_devuelve_las_ofertas_propias_en_los_cuatro_estados` |
| H1-2, SC-001 | `test_no_devuelve_ofertas_de_otras_cuentas`, `test_una_moderadora_ve_solo_las_suyas` |
| H1-3, FR-008 | `test_ordena_de_la_mas_reciente_a_la_mas_antigua` |
| H1-4 | `test_sin_ofertas_devuelve_una_lista_vacia` |
| H1-5, FR-001 | `test_sin_sesion_recibe_401`, `test_un_token_no_valido_recibe_401` (sin base) |
| H2-1, H2-2 | `test_marca_en_revision_solo_la_oculta_que_espera_al_moderador` |
| H2-3, FR-006, SC-003 | `test_no_expone_datos_de_otras_cuentas` |
| H3-1 | `test_una_vencida_que_la_purga_no_borro_viene_como_no_vigente` |
| H3-2, FR-004, SC-002 | `test_no_devuelve_ofertas_de_mas_de_25_horas_aunque_sigan_en_la_base`, `test_una_oferta_purgada_deja_de_aparecer` |
| H3-3, FR-002, SC-004 | `test_una_cuenta_suspendida_tambien_ve_sus_ofertas`, `test_una_cuenta_suspendida_por_advertencias_tambien_las_ve` |
| FR-009 y campos del contrato | `test_cada_oferta_trae_los_campos_del_contrato` |
| FR-010 | `test_si_la_base_falla_responde_503_sin_datos_de_la_cuenta` (sin base) |
| Tope (research D5) | `test_respeta_el_tope_de_ofertas_por_respuesta` |

## Manual (con la API local)

```bash
TOKEN=$(curl -s -X POST localhost:8000/auth/sesion -H 'Content-Type: application/json' \
  -d '{"email":"<cuenta de prueba>","password":"<contraseña de prueba>"}' | jq -r .token)
curl -s localhost:8000/cuenta/ofertas -H "Authorization: Bearer $TOKEN" | jq
```

Usar una cuenta de los seeds de `db/seeds/`, nunca una real. Esperado: las ofertas de esa cuenta de las últimas 25 h, con `estado`, `en_revision` y `vigente`.

Estado de la validación manual: **Por confirmar** (no se ha recorrido; en el equipo que implementó no había Docker). La pantalla que consume la ruta es del rediseño (ADR-010) y se valida allí.
