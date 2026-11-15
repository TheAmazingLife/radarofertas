# Implementation Plan: Mapa y lista de ofertas

**Branch**: `005-mapa-lista` | **Date**: 2026-11-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/005-mapa-lista/spec.md`

## Summary

Cualquier persona, sin cuenta (ADR-003), abre la aplicación y ve en un mapa con marcadores agrupados, y en una lista ordenada por cercanía, las ofertas aprobadas y vigentes a 5 km o menos (RF-4, RF-5, RB-8). Es el final del flujo que se demuestra en E3: lo publicado (003) y aprobado (004) aparece aquí.

Enfoque: `POST /ofertas/cercanas` recibe la posición en el cuerpo JSON, para que no viaje en la URL (FR-008, P-37), y responde un `FeatureCollection` GeoJSON (FR-013) con las ofertas `aprobada` y no vencidas dentro del radio, ordenadas por la distancia geodésica de PostGIS. La PWA pide la posición una vez, con el centro predefinido como respaldo, agrupa los marcadores con Leaflet.markercluster y calcula en el cliente con Haversine la distancia que muestra la lista (P-40). El mapa se refresca con un botón, al volver a la aplicación y al salir del círculo cargado (ADR-006, FR-005). Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 y PostGIS (API). React 18, React Router, `react-leaflet` 4, `leaflet` y `leaflet.markercluster` (PWA), todas ya instaladas: ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS, solo lectura de `oferta` y `categoria`. Sin cambios de esquema: los índices `oferta_ubicacion_gist` y `oferta_expires_at_idx` ya existen (`0001`). Las fotos se leen por `url_publica` (contrato de la 003, `specs/003-publicar-oferta/contracts/fotos.md`)

**Testing**: Pytest con la base PostGIS real (fixtures `client`, `bd` y `crear_cuenta` de `conftest.py`), insertando ofertas en los tres estados y vencidas. Vitest en entorno `node` para los módulos puros (Haversine, formato de distancia y tiempo, cliente de la API). El mapa y la lista se validan a mano ([quickstart.md](quickstart.md))

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: consulta de 5 km en 400 ms o menos (p95) con 10 usuarios y 150 ofertas (SC-003, RNF-R-1); 30 FPS o más con 200 marcadores agrupados (SC-004). Se miden con el plan de pruebas; **por confirmar**

**Constraints**: la posición de quien consulta no va en la URL, la base ni los logs (constitución II); solo ofertas aprobadas y vigentes (constitución IV); sin caché de borde (ADR-006); solo se editan archivos de la 005 (plan de desarrollo §4) y una línea en `App.tsx`

**Scale/Scope**: una ruta en la API, dos vistas en la PWA (`/` y `/lista`). Pico de 150 ofertas en el radio (PRD §2.3)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. CARTO, el respaldo de teselas, es gratuito y no pide cuenta para uso no comercial; **por confirmar** sus condiciones antes del piloto | Cumple |
| II. Minimización de datos | La posición viaja en el cuerpo de un POST, no se guarda ni se registra; una prueba verifica que no aparece en los logs (SC-006). La respuesta no trae ningún dato de la cuenta que publicó | Cumple |
| III. Fotos limpias | La 005 no procesa fotos: solo muestra las que ya subió la 003 | No aplica |
| IV. Caducidad y purga | La consulta exige `estado = 'aprobada' and expires_at > now()`; nunca entrega la foto de una oferta pendiente o rechazada (FR-011) | Cumple |
| V. El PRD manda | P-9, P-36, P-37 y P-40 están decididas (PRD §13.3) o fijadas por la especificación (FR-008). Las metas de rendimiento quedan por confirmar, sin cifras inventadas | Cumple |
| VI. Alcance acotado | Fuera: ficha (RF-7), filtros (RF-6), búsqueda (RF-12) y límite por IP (RNF-S-6). Historias 3 y 4 son lo primero que se recorta (plan de desarrollo §10) | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/005-mapa-lista/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Qué se lee y qué se entrega
├── quickstart.md        # Cómo validar la funcionalidad
├── contracts/
│   └── consultas.openapi.yaml   # POST /ofertas/cercanas
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
apps/api/
├── app/routers/consultas.py   # POST /ofertas/cercanas
└── tests/test_consultas.py    # NUEVO

apps/web/src/
├── App.tsx                    # + ruta /lista (una línea)
├── components/Mapa.tsx        # mapa, marcadores agrupados, recarga, vacío
├── mapa/
│   ├── api.ts                 # buscarCercanas(): cliente sin sesión
│   ├── haversine.ts           # + .test.ts (CI-1)
│   ├── formato.ts             # distancia y tiempo restante; + .test.ts
│   ├── useOfertasCercanas.ts  # posición, consulta y refresco
│   ├── Agrupador.tsx          # Leaflet.markercluster con useMap()
│   ├── CapaBase.tsx           # OSM con respaldo CARTO
│   └── mapa.css
└── lista/
    ├── Lista.tsx
    └── lista.css
```

**Structure Decision**: se sigue la estructura existente. Los archivos son los que el plan de desarrollo §4 asigna a la 005.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
