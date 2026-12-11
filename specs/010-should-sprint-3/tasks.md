# Tasks: Confirmación "Sigue disponible" (RF-8)

**Input**: Design documents from `/specs/010-should-sprint-3/`, solo la Historia 2

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/confirmaciones.openapi.yaml, quickstart.md

**Tests**: la spec define una prueba independiente para la Historia 2 y SC verificables; se incluyen pruebas de integración (Pytest + PostGIS) y unitarias (Vitest).

**Fuera de estas tareas**: la Historia 1 (RF-6) y la Historia 3 (RF-12), que construye el rediseño de ADR-010 en otra rama (spec, "Alcance del plan").

Una tarea se marca `[X]` solo con evidencia (prueba en verde local o en el CI, o comprobación anotada).

**Evidencia (09-12-2026)**: CI del PR #38 (GitHub Actions, run 48246901494): Flake8 y Pytest contra PostGIS con las migraciones 0001 a 0004, 257 pruebas en verde, 22 de ellas en `test_confirmaciones.py`; cobertura de `confirmaciones.py` 89 % (las líneas sin cubrir son los errores de la base, 503, y la carrera con la purga). PWA: ESLint, `tsc`, Vitest (177 pruebas, 9 de `confirmaciones.test.ts`) y build en verde en local y en el CI. T001: comprobado leyendo `0001_esquema_inicial.sql`, `0002_seguridad_por_filas.sql`, `purga.py` y `test_purga.py::test_borra_la_vencida_con_su_foto_reportes_y_confirmaciones`. En el equipo de desarrollo no había Docker, así que las pruebas de integración se corrieron solo en el CI.

**Evidencia tras la revisión del PR #38 (09-12-2026)**: la lectura de la oferta al confirmar pasó a `for share`, para que un voto no entre en una oferta que un reporte o un moderador oculta en ese momento (research D3). CI de la corrida 48248817474: 258 pruebas de la API en verde, 23 en `test_confirmaciones.py` (nueva: `test_una_oferta_que_se_oculta_mientras_se_confirma_no_recibe_el_voto`); cobertura de `confirmaciones.py` 92 %. PWA en verde.

## Phase 1: Setup

- [X] T001 Comprobar que no hace falta migración: `confirmacion` con PK (`user_id`, `oferta_id`) y `on delete cascade` en `db/migrations/0001_esquema_inicial.sql`, seguridad por filas en `0002`, y la purga la borra por cascada (`apps/api/app/purga.py`, `apps/api/tests/test_purga.py`) (research D1)

## Phase 2: Foundational

Sin tareas: la tabla, la sesión (`identidad.cuenta_actual`) y la ficha ya existen.

## Phase 3: User Story 2 — Confirmar que una oferta sigue disponible (P3) 🎯

**Goal**: una cuenta confirma una oferta aprobada y vigente, el contador sube en 1 y el segundo voto se rechaza; sin cuenta se pide iniciar sesión.

**Independent Test**: confirmar una oferta con dos cuentas y comprobar el contador y el rechazo del voto repetido.

- [X] T002 [P] [US2] Pruebas en `apps/api/tests/test_confirmaciones.py`: 201 con `n_confirmaciones` 1 y fila en `confirmacion`; dos cuentas → 2; voto repetido 409 sin cambiar el contador; POST concurrentes de la misma cuenta → un solo 201; sin sesión 401; autoconfirmación 403; cuenta suspendida 201; pendiente, rechazada, oculta, vencida, inexistente o id inválido → 404 en POST y GET; GET sin sesión con `confirmada` null, con sesión true/false, con token inválido null; ninguna respuesta trae ids de cuenta
- [X] T003 [US2] Crear `apps/api/app/routers/confirmaciones.py` con `POST` y `GET /ofertas/{oferta_id}/confirmaciones` (research D2 a D4, D6) y registrarlo en `apps/api/app/main.py`
- [X] T004 [P] [US2] Cliente en `apps/web/src/ficha/confirmaciones.ts` (`obtenerConfirmaciones`, `confirmarOferta`, `textoConfirmaciones`) con pruebas en `apps/web/src/ficha/confirmaciones.test.ts`
- [X] T005 [US2] Componente `apps/web/src/ficha/Confirmar.tsx` (botón "Sigue disponible", contador, aviso sin sesión, errores) y montaje en `apps/web/src/ficha/Ficha.tsx`, solo el import y una línea (research D5)

## Phase 4: Polish

- [X] T006 Flake8 y Pytest (API), ESLint, typecheck, Vitest y build (PWA) en verde, local y en el CI
- [X] T007 Actualizar `specs/README.md` (estado de la 010) y la evidencia de este archivo
- [x] T008 Recorrido manual de [quickstart.md](quickstart.md) en un navegador. Hecho en local el 10-12-2026 (`docs/e4/mediciones/recorridos-008-010/resultado.md`); en producción, por confirmar (D-15)

## Dependencies

- T001 → T002, T003.
- T002 ∥ T004 (archivos distintos). T003 después de T002 (las pruebas primero). T005 después de T004.
- T006 y T007 al final; T008 necesita una base con las migraciones y la API corriendo.

## Implementation Strategy

Una sola historia: API (T002, T003) y PWA (T004, T005) en paralelo, luego T006 y T007. Si no hay entorno con base de datos, T008 queda abierta y el PR lo declara.
