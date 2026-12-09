# Quickstart: validar la ficha y la ruta al local

## Requisitos

- Base local con las migraciones (`docker compose up db`), la API (`apps/api`) y la PWA (`apps/web`) arriba según `AGENTS.md`.
- Una oferta aprobada y vigente. Mientras no existan los datos de prueba de `db/seeds/`, se crea a mano como en la [005](../005-mapa-lista/quickstart.md).

## Pruebas automáticas

```bash
# apps/api, con el Python del entorno virtual
python -m pytest tests/test_consultas.py
python -m flake8

# apps/web
npm run lint && npm run typecheck && npm test && npm run build
```

Sin la base local, Pytest omite las pruebas de integración ("skipped"); en el CI corren.

## Escenarios

| # | Pasos | Resultado esperado | Fuente |
|---|---|---|---|
| 1 | Con una oferta aprobada y vigente, abrir `/oferta/{id}` sin sesión | Foto, categoría, descripción, "hace X", "quedan Y" y la advertencia "La disponibilidad no está garantizada" | Historia 1, FR-001, FR-004 |
| 2 | Tocar una oferta en el mapa | Su tarjeta abre la ficha; al volver, el mapa sigue donde estaba | FR-010 |
| 3 | Tocar una oferta en `/lista` | Se abre la misma ficha | FR-010 |
| 4 | Publicar hace 3 h (ajustar `created_at` en la base local) y abrir la ficha | "hace 3 h" y "quedan 21 h" | Historia 1, escenario 2; P-2 |
| 5 | Cambiar la oferta a `pendiente`, `rechazada` o adelantar `expires_at` y recargar | "Esta oferta ya no está disponible" | Historia 3; FR-002, FR-007 |
| 6 | Pedir `/ofertas/{id}` de una oferta pendiente, vencida y de un id inventado | 404 con el mismo texto en los tres casos | FR-002; research D4 |
| 7 | Abrir "Ir al local" en un Android o iPhone con Google Maps instalado | Se abre Google Maps con las coordenadas de la oferta | Historia 2; FR-005 |
| 8 | Abrir "Ir al local" en el computador o en un teléfono sin Google Maps | Se abre Google Maps en el navegador con el mismo destino | Historia 2; FR-006 |
| 9 | Revisar las herramientas del navegador | La respuesta de `/ofertas/{id}` trae `Cache-Control: no-store` | research D8; ADR-006 |
| 10 | Revisar la respuesta y los registros de la API | No aparece correo, `user_id` ni ningún dato de la cuenta | FR-008; SC-004 |

El contrato está en [contracts/detalle.openapi.yaml](contracts/detalle.openapi.yaml).

## Comprobación manual del endpoint

```bash
curl -i http://localhost:8000/ofertas/00000000-0000-0000-0000-000000000000
# 404 {"detail":"Esta oferta ya no está disponible."}
```

Con el id de una oferta aprobada y vigente, la misma ruta devuelve 200 y el detalle.

## Resultados observados (09-12-2026)

Recorrido contra el entorno local de `docker compose` con un navegador real (Chromium headless, 390 × 844, sin sesión) y una oferta sembrada a mano: aprobada, creada 3 h antes, con foto y a 333 m de la Plaza de la Independencia. Las ofertas pendiente y vencida se crearon para los casos de 404.

| # | Resultado observado |
|---|---|
| 1 | La ficha muestra la foto, "Panadería y pastelería", "hace 3 h", "Quedan 20 h", "La disponibilidad no está garantizada." y "Ir al local". Las 20 h, y no 21, son las que de verdad le quedaban a la oferta cuando se hizo la prueba |
| 2 | El pin del mapa abre la tarjeta y su enlace abre la ficha; al volver, el mapa se muestra de nuevo |
| 3 | La tarjeta de `/lista` abre la misma ficha |
| 4 | La oferta creada 3 h antes muestra "hace 3 h"; el tiempo restante coincide con el que le queda en la base |
| 5 | Con la oferta en `pendiente` o vencida, la ficha muestra "Esta oferta ya no está disponible." y el enlace "Ver otras ofertas cerca" |
| 6 | `GET /ofertas/{id}` responde 404 con el mismo texto para la oferta pendiente, la vencida, un id inventado y un id con formato inválido |
| 7 | **No verificado**: no había un Android ni un iPhone disponibles (T012 de `tasks.md`) |
| 8 | En escritorio, "Ir al local" apunta a `https://www.google.com/maps/dir/?api=1&destination=-36.824,-73.0503`; no se abrió una app de navegación |
| 9 | La respuesta de `/ofertas/{id}` trae `Cache-Control: no-store` |
| 10 | La respuesta no trae correo, `user_id` ni `imagen_key`, y la consola del navegador no registra errores |

El recorrido se hizo con un script de Playwright que no forma parte del repositorio: el proyecto no tiene entorno de pruebas de componentes y no se le agregó uno a estas alturas. Lo que queda registrado es lo observado, no una prueba automatizada que corra en el CI.
