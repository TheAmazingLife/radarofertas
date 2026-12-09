---
description: "Lista de tareas de la especificación 005 · Mapa y lista de ofertas"
---

# Tasks: Mapa y lista de ofertas

> **Cierre al 07-12-2026**: las tareas sin marcar no se completaron antes de la entrega del 10-12-2026. No se marcan como hechas sin evidencia (constitución V). El detalle de lo que queda está en el [README de specs](../README.md).

**Input**: Design documents from `/specs/005-mapa-lista/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen. El endpoint se prueba contra la base PostGIS real (en el CI, si no hay base local); los módulos puros de la PWA con Vitest; el mapa y la lista se validan a mano con `quickstart.md`.

**Organization**: por historia de usuario. La Fase 2 es el contrato que otras especificaciones necesitan y va a `main` primero (PR 1). El orden de recorte es el del plan de desarrollo §10: primero US3 y US4.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md (US1 a US4)

## Path Conventions

API en `apps/api/app/routers/consultas.py` y `apps/api/tests/test_consultas.py`; PWA en `apps/web/src/components/Mapa.tsx`, `apps/web/src/mapa/` y `apps/web/src/lista/`. En `App.tsx` solo se agrega la ruta `/lista`. No se editan `main.py`, `conftest.py`, `index.css` ni archivos de otras especificaciones.

---

## Phase 1: Setup

- [X] T001 Entorno virtual de la API y `npm install` en `apps/web` (AGENTS.md). Sin Docker: las pruebas de integración corren en el CI
- [X] T002 `.specify/feature.json` apuntando a `specs/005-mapa-lista` (local, no se sube)

---

## Phase 2: Foundational · PR 1, contrato y endpoint

**⚠️ CRITICAL**: 003 y 004 validan contra este contrato que lo aprobado aparece en el mapa.

- [X] T003 Contrato `specs/005-mapa-lista/contracts/consultas.openapi.yaml`
- [X] T004 `POST /ofertas/cercanas` en `apps/api/app/routers/consultas.py`: validación (research D4), consulta (D3) y GeoJSON (D2), con `Cache-Control: no-store`
- [X] T005 Pruebas en `apps/api/tests/test_consultas.py`: solo aprobadas y vigentes, radio, orden, forma GeoJSON sin datos de la cuenta, `foto_url`, 422 y posición fuera de los logs (SC-006)

**Checkpoint**: PR 1 con CI en verde; avisar al equipo la forma de la respuesta.

---

## Phase 3: User Story 1 - Ver las ofertas cercanas en el mapa (P1) 🎯 MVP · PR 2

- [X] T006 [P] [US1] `apps/web/src/mapa/haversine.ts` y su prueba (research D5)
- [X] T007 [P] [US1] `apps/web/src/mapa/api.ts`: `buscarCercanas()` sin sesión, con `ErrorApi`, y su prueba
- [X] T008 [US1] `apps/web/src/mapa/useOfertasCercanas.ts`: posición con respaldo, consulta, recarga, `visibilitychange` (D7, D8)
- [X] T009 [US1] `apps/web/src/mapa/Agrupador.tsx` con Leaflet.markercluster (D6) y `mapa/mapa.css`
- [X] T010 [US1] `apps/web/src/components/Mapa.tsx`: marcadores agrupados, botón "Recargar", nueva consulta en `moveend` fuera del círculo cargado (FR-005), enlace a la lista

---

## Phase 4: User Story 2 - Ver la lista ordenada por cercanía (P1) · PR 3

- [X] T011 [P] [US2] `apps/web/src/mapa/formato.ts` (distancia y tiempo restante) y su prueba
- [X] T012 [US2] Prueba de precisión de Haversine contra `distancia_m` de PostGIS a 300 m, 1,2 km y 4,8 km, ≤ 0,5 % (FR-007). Valores obtenidos de PostGIS, con su origen anotado
- [X] T013 [US2] `apps/web/src/lista/Lista.tsx` y `lista/lista.css`: tarjetas con miniatura, categoría, descripción, distancia y tiempo restante
- [X] T014 [US2] Ruta `/lista` en `apps/web/src/App.tsx` (una línea)

---

## Phase 5: User Story 3 - Explorar sin dar la ubicación (P2) · PR 4, recortable

- [X] T015 [US3] Aviso del centro predefinido en la lista y en el mapa (FR-003, RF-5 FA-1)

## Phase 6: User Story 4 - Cuando no hay nada que mostrar (P2) · PR 4, recortable

- [X] T016 [P] [US4] "No hay ofertas cerca" con enlace a `/publicar` en el mapa y la lista (FR-009)
- [X] T017 [P] [US4] `apps/web/src/mapa/CapaBase.tsx`: respaldo CARTO tras 3 errores de teselas, con su atribución (FR-010, FR-014)

---

## Phase 7: Polish

- [ ] T018 Recorrer `quickstart.md` contra Supabase de desarrollo o la base local
- [ ] T019 Enviar a D. Soto la decisión D1 (responde P-37) y lo que se haya recortado. **D1 anotada en el PRD §13.3 el 16-11-2026**; falta informar los recortes, si los hubo

## Dependencies

Fase 2 → US1 → US2. US3 y US4 dependen de US1 y son independientes entre sí.
