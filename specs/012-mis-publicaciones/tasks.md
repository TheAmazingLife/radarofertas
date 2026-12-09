# Tasks: Mis publicaciones (API)

**Input**: Design documents from `/specs/012-mis-publicaciones/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/mis-ofertas.openapi.yaml, quickstart.md

**Tests**: la spec define pruebas independientes por historia y SC verificables; se incluyen pruebas sin base (siempre) y de integración (Pytest + PostGIS, en el CI).

Una tarea se marca `[X]` solo con evidencia (prueba en verde local o en el CI, o comprobación anotada).

**Evidencia (09-12-2026, local)**: Flake8 sin errores; Pytest: las 3 pruebas sin base de `test_mis_ofertas.py` en verde y las de integración omitidas (sin Docker en el equipo). 

**Evidencia del CI (09-12-2026)**: PR #40, corrida 48248415461 de GitHub Actions: Flake8 y Pytest contra PostGIS con las migraciones 0001 a 0004, 252 pruebas de la API en verde, las 17 de `test_mis_ofertas.py` incluidas; cobertura de `mis_ofertas.py` 100 %. La PWA no cambia y su trabajo también pasó.

## Phase 1: Setup

Sin tareas: no hay migración ni dependencias nuevas (research D7).

## Phase 2: Foundational

- [X] T001 Crear `apps/api/app/routers/mis_ofertas.py` con el router `/cuenta`, los modelos `Categoria` y `MiOferta` y el tope `MAXIMO_MIS_OFERTAS = 100` (research D4, D5); registrarlo en `apps/api/app/main.py` (solo import e `include_router`)

## Phase 3: User Story 1 — Ver el estado de mis publicaciones (P1) 🎯 MVP

**Goal**: la cuenta recibe sus ofertas de menos de 25 h en cualquier estado, de la más reciente a la más antigua.

**Independent Test**: una oferta en cada estado → vienen las cuatro y ninguna de otra cuenta.

- [X] T002 [P] [US1] Pruebas en `apps/api/tests/test_mis_ofertas.py`: 401 sin sesión y con token no válido; 503 sin el id de la cuenta en el log; cuatro estados; solo las propias; moderadora solo las suyas; lista vacía; orden; campos exactos del contrato, `foto_url` y `Cache-Control: no-store`; tope de 100
- [X] T003 [US1] `GET /cuenta/ofertas` en `apps/api/app/routers/mis_ofertas.py` con `cuenta_actual`, la consulta de research D2 y el 503 de research D8

## Phase 4: User Story 2 — Oculta y en revisión (P2)

**Goal**: `en_revision` solo para la oculta que espera al moderador; nada de quién reportó o moderó.

**Independent Test**: oculta en revisión, oculta por cantidad y aprobada con la marca → solo la primera viene marcada.

- [X] T004 [US2] Pruebas en `apps/api/tests/test_mis_ofertas.py`: `en_revision` (research D4) y ausencia de ids, correos y motivos de otras cuentas en la respuesta

## Phase 5: User Story 3 — Vencidas y cuentas suspendidas (P2)

**Goal**: vencida no purgada con `vigente: false`; nada de 25 h o más; suspendidas ven su lista.

**Independent Test**: vencida a las 24,5 h, otra a las 25,5 h y cuenta suspendida.

- [X] T005 [US3] Pruebas en `apps/api/tests/test_mis_ofertas.py`: vencida no vigente; corte en 25 h aunque la fila siga en la base; oferta purgada deja de aparecer; suspendida manual y por evento `suspension` reciben 200

## Phase 6: Polish

- [X] T006 Flake8 y Pytest en verde en el CI, con las pruebas de integración de `test_mis_ofertas.py` corriendo contra PostGIS
- [ ] T007 Recorrido manual del `quickstart.md` contra la API local con datos de los seeds (**Por confirmar**: requiere Docker)
- [ ] T008 Decidir el índice por `oferta.user_id` (research D7) y, si se adopta, escribir la migración `0005`; el número lo asigna el coordinador

## Dependencies & Execution Order

- T001 antes que T003. T002, T004 y T005 se escriben junto con T003 (mismo archivo de pruebas).
- T006 depende de abrir el pull request. T007 y T008 no bloquean la integración.

## Fuera de alcance

- La pantalla "Mis publicaciones", la navegación y el cliente de la PWA: los hace la sesión del rediseño (ADR-010).
- Actualizar P-33 en el PRD §13.5, la FR-017 de la 008 y el informe: los hace el coordinador.
