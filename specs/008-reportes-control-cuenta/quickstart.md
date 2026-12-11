# Quickstart: validar la 008

Requisitos y comandos generales en `AGENTS.md`. Contrato en [contracts/reportes.openapi.yaml](contracts/reportes.openapi.yaml); reglas en [data-model.md](data-model.md).

## Automático

```bash
docker compose up db        # PostGIS con 0001..0004
cd apps/api && .venv/bin/python -m pytest tests/test_reportes.py tests/test_limite.py tests/test_advertencias.py
cd apps/web && npm test && npm run lint && npm run typecheck && npm run build
```

| Escenario (spec) | Prueba |
|---|---|
| H1-1 a H1-5, FR-003, FR-016 | `test_reportes.py` (tres cuentas ocultan; duplicado 409; inapropiado oculta de inmediato; reportes concurrentes) |
| H2-1 a H2-3, SC-003 | `test_limite.py` (cuarta → 429 con `Retry-After`; ventana vencida; 20 concurrentes → 3 y 17; suspendida → 403) |
| H3-1 a H3-6, SC-004/5/7/8 | `test_advertencias.py` (agotada no advierte; tercera advertencia suspende; suspensión de 8 días atrás ya no rige; moderador suspende o restaura) |

## Manual (navegador)

1. Con tres cuentas, abrir la misma ficha y reportar "Spam": tras el tercero la ficha dice "Esta oferta ya no está disponible." y la oferta no está en el mapa ni en la lista.
2. Con otra oferta, reportar "Contenido inapropiado": desaparece de inmediato; con una cuenta moderadora aparece en "Ocultas por contenido inapropiado" de la cola.
3. Publicar 4 ofertas seguidas con una cuenta: la cuarta muestra el mensaje con los minutos de espera.
4. Con una cuenta con 2 advertencias, entrar a Publicar: se ve el aviso; con una suspensión vigente, se ve la fecha en que podrá volver a publicar.

Estado de la validación manual: **recorrido en local el 10-12-2026**, con Chromium headless y Playwright contra la base de `demo.sql`: los 4 pasos cumplen (`docs/e4/mediciones/recorridos-008-010/resultado.md`). En producción y en teléfonos: por confirmar (D-4). Requiere la `0004` aplicada en la base que use la API.
