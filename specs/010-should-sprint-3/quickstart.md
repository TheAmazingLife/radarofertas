# Quickstart: validar la Historia 2 de la 010 (RF-8)

Requisitos y comandos generales en `AGENTS.md`. Contrato en [contracts/confirmaciones.openapi.yaml](contracts/confirmaciones.openapi.yaml); reglas en [data-model.md](data-model.md). Sin migración nueva: basta una base con la `0001` a la `0004`.

## Automático

```bash
docker compose up db        # PostGIS con las migraciones
cd apps/api && .venv/bin/python -m pytest tests/test_confirmaciones.py
cd apps/web && npm test && npm run lint && npm run typecheck && npm run build
```

| Escenario (spec, Historia 2) | Prueba |
|---|---|
| 1 · el contador sube en 1; FR-003, FR-005 | `test_confirmaciones.py` (201 con el contador; dos cuentas → 2; el GET lo refleja) |
| 2 · el segundo voto se rechaza; FR-004, SC-002 | `test_confirmaciones.py` (409 sin cambiar el contador; POST concurrentes de la misma cuenta → un solo 201) |
| 3 · sin cuenta se pide iniciar sesión; ADR-003 | `test_confirmaciones.py` (401 sin token); `confirmaciones.test.ts` (sin sesión no llama a la API) |
| Caso borde · vence al confirmar; FR-008 | `test_confirmaciones.py` (vencida, pendiente, rechazada, oculta o inexistente → 404) |
| Supuestos (research D4) | `test_confirmaciones.py` (autoconfirmación 403; cuenta suspendida 201) |
| Purga (constitución IV) | `test_purga.py::test_borra_la_vencida_con_su_foto_reportes_y_confirmaciones` (ya existía, 009) |

## Manual (navegador)

1. Sin sesión, abrir la ficha de una oferta aprobada: se ve "Sigue disponible" y "Nadie ha confirmado todavía.". Al tocarlo aparece "Para confirmar necesitas una cuenta." con el enlace para ingresar, que vuelve a la ficha.
2. Con una cuenta que no publicó la oferta, tocar "Sigue disponible": el contador pasa a "1 persona dice que sigue disponible." y el botón queda en "Confirmaste que sigue disponible". Recargar: sigue igual.
3. Con una segunda cuenta, confirmar: "2 personas dicen que sigue disponible.".
4. Con la cuenta que publicó, tocar el botón: "No puedes confirmar tu propia oferta.".
5. La advertencia "La disponibilidad no está garantizada." sigue visible en la tarjeta (FR-010).

Estado de la validación manual: **recorrido en local el 10-12-2026**, con Chromium headless y Playwright contra la base de `demo.sql`: los 5 pasos cumplen (`docs/e4/mediciones/recorridos-008-010/resultado.md`). Los textos del botón cambiaron: «Ingresa para confirmar» sin sesión y «Sí, la vi disponible» con sesión. En producción y en teléfonos: por confirmar (D-15).
