---
description: "Lista de tareas de la especificación 004 · Cola de aprobación"
---

# Tasks: Cola de aprobación

**Input**: Design documents from `/specs/004-cola-aprobacion/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen. La API se prueba contra la base PostGIS real (en el CI, si no hay base local); el cliente y el formato de la PWA con Vitest; la pantalla se valida a mano con `quickstart.md`.

**Organization**: por historia de usuario. La Fase 2 es el contrato (rutas y respuesta) y va a `main` primero (PR 1), para que el mapa de la 005 y la demostración puedan apoyarse en él. El orden de recorte es el del plan de desarrollo §10: la aprobación previa **no se recorta**.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md (US1 a US3)

## Path Conventions

API en `apps/api/app/routers/moderacion.py` y `apps/api/tests/test_moderacion.py`; PWA en `apps/web/src/moderacion/`. En `App.tsx` solo se agrega la ruta `/moderacion` y el enlace "Moderación" (ver plan, Complexity Tracking). No se editan `main.py` (el router ya está registrado), `conftest.py`, `index.css` ni archivos de otras especificaciones. No hay migración: el `0004` reservado queda sin usar.

---

## Phase 1: Setup

- [ ] T001 Entorno virtual de la API y `npm install` en `apps/web` (AGENTS.md); `docker compose up db`
- [ ] T002 `.specify/feature.json` apuntando a `specs/004-cola-aprobacion` (local, no se sube)
- [x] T003 Rama `004-cola-aprobacion` desde `main` (plan de desarrollo §8)

---

## Phase 2: Foundational · PR 1, contrato y endpoints

**⚠️ CRITICAL**: sin esto no hay forma de pasar una oferta de `pendiente` a `aprobada`.

- [x] T004 Contrato `specs/004-cola-aprobacion/contracts/moderacion.openapi.yaml`
- [x] T005 `GET /moderacion/cola` en `apps/api/app/routers/moderacion.py`: dependencia `moderador`, filtro, orden y `espera_segundos` (research D2), con `Cache-Control: no-store`
- [x] T006 `POST /moderacion/ofertas/{id}/aprobar` y `/rechazar`: un solo `UPDATE` condicionado y los errores 404 y 409 (research D3, D4)
- [x] T007 Pruebas en `apps/api/tests/test_moderacion.py`: 401, 403 y suspendido (US3); orden, filtros y forma de la cola sin datos de la cuenta (US1); aprobar y rechazar con quién y cuándo, y efecto en `/ofertas/cercanas` (US1, US2); doble revisión, revisión simultánea, vencida, inexistente, id mal formado, oferta propia, moderador borrado y logs sin datos personales

**Checkpoint**: PR 1 con CI en verde; avisar al equipo que ya se puede aprobar (destraba la prueba del flujo completo, plan de desarrollo §1.3).

---

## Phase 3: User Story 3 - Solo los moderadores revisan (P1) · PR 2

- [x] T008 [P] [US3] `apps/web/src/moderacion/api.ts`: `obtenerCola()`, `aprobarOferta()` y `rechazarOferta()` con `pedirConSesion`, y `api.test.ts` (token, `no-store`, rutas, 401 cierra sesión, 403 no)
- [x] T009 [US3] Ruta `/moderacion` con `<RequiereSesion soloModerador>` y enlace "Moderación" solo para el rol `moderador`, en `apps/web/src/App.tsx`. **Avisar al equipo antes de integrar** (archivo compartido)

---

## Phase 4: User Story 1 - Revisar la cola y aprobar (P1) 🎯 MVP · PR 2

- [x] T010 [P] [US1] `apps/web/src/moderacion/espera.ts` y `espera.test.ts`
- [x] T011 [US1] `apps/web/src/moderacion/Cola.tsx` y `cola.css`: lista por antigüedad, foto completa, descripción, categoría, espera, "Ver ubicación", "Recargar", cola vacía y aviso de criterios (FR-003, FR-009)
- [x] T012 [US1] Acción "Aprobar": la oferta sale de la lista al responder la API; botones bloqueados mientras hay una acción en curso

## Phase 5: User Story 2 - Rechazar una oferta (P1) · PR 2

- [x] T013 [US2] Acción "Rechazar" y manejo de 409 y 404: la oferta sale de la lista y se muestra el mensaje de la API

---

## Phase 6: Polish

- [ ] T014 Recorrer `quickstart.md` contra la base local. **Hecho en parte el 16-11-2026** por D. Soto, con la API y la PWA en local: una oferta publicada, aprobada y vista en el mapa (escenario 6), con quién y cuándo en la base (12) y sin correos ni la descripción en la salida de la API (13). Faltan el rechazo (7), la doble revisión (8), la oferta vencida (10) y la cuenta suspendida (11); los escenarios 1 a 5 y 9 están **por confirmar**
- [x] T015 Anotar en `db/migrations/README.md` que `0004` quedó sin usar (como hizo la 006). **Hecho el 16-11-2026**
- [x] T016 Enviar a D. Soto, para el PRD: D5 (el moderador puede revisar su propia oferta), D7 (fotos pendientes y rechazadas accesibles por clave hasta la purga, P-3 y P-9) y que P-32 y P-42 siguen abiertas. **Anotado en el PRD §13.3 el 16-11-2026**
- [ ] T017 Probar en un teléfono real contra el despliegue de la 006: la foto pendiente con R2 y SC-002 (método de P-23). Por confirmar

## Dependencies

Fase 2 → Fase 3 → Fase 4 → Fase 5. T008 y T010 son independientes entre sí. La 004 no depende de la 003 para probarse: se siembran ofertas pendientes en la base (quickstart, paso 4).
