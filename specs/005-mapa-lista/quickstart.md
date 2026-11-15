# Quickstart: validar el mapa y la lista

## Requisitos

- Base local con las migraciones (`docker compose up db`), la API (`apps/api`) y la PWA (`apps/web`) arriba según `AGENTS.md`.
- Mientras no existan los datos de prueba de `db/seeds/`, las ofertas aprobadas se crean a mano (abajo).

## Pruebas automáticas

```bash
# apps/api, con el Python del entorno virtual
python -m pytest tests/test_consultas.py
python -m flake8

# apps/web
npm run lint && npm run typecheck && npm test && npm run build
```

Sin la base local, Pytest omite las pruebas de integración ("skipped"); en el CI corren.

## Crear ofertas aprobadas en local

1. En la PWA, registrarse y publicar una oferta en `/publicar` (003).
2. Aprobarla en la base local (nunca en Supabase):

   ```bash
   docker compose exec db psql -U radar radarofertas -c "update oferta set estado = 'aprobada' where estado = 'pendiente'"
   ```

## Escenarios

| # | Pasos | Resultado esperado | Fuente |
|---|---|---|---|
| 1 | Abrir `/` sin sesión | Mapa con las ofertas aprobadas y vigentes cercanas | Historia 1, FR-001 |
| 2 | Pulsar "Recargar" tras aprobar otra oferta | La nueva aparece | FR-012 |
| 3 | 8 ofertas aprobadas a menos de 50 m, zoom 14 | Un grupo con el número 8; al tocarlo, los 8 pines | Historia 1, escenario 2 |
| 4 | Una oferta pendiente y otra con `expires_at` pasado | Ninguna aparece | Historia 1, escenario 3 |
| 5 | Arrastrar el mapa a más de 5 km | Se consultan las ofertas de la zona nueva | FR-005 |
| 6 | Abrir `/lista` | Tarjetas de la más cercana a la más lejana, con distancia y tiempo restante | Historia 2 |
| 7 | Denegar la ubicación y recargar | Mapa centrado en la Plaza de la Independencia; la lista avisa la referencia | Historia 3 |
| 8 | Zona sin ofertas | "No hay ofertas cerca" con enlace a publicar | Historia 4, FR-009 |
| 9 | Bloquear `tile.openstreetmap.org` en las herramientas del navegador | El mapa cambia a CARTO | FR-010 |
| 10 | Revisar la salida de la API tras consultar | Ni la latitud ni la longitud aparecen | SC-006 |

El contrato está en [contracts/consultas.openapi.yaml](contracts/consultas.openapi.yaml).
