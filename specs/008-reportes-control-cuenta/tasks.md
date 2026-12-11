# Tasks: Reportes, advertencias y límites por cuenta

**Input**: Design documents from `/specs/008-reportes-control-cuenta/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/reportes.openapi.yaml, quickstart.md

**Tests**: la spec define pruebas independientes por historia y SC verificables; se incluyen pruebas de integración (Pytest + PostGIS) y unitarias (Vitest).

Una tarea se marca `[X]` solo con evidencia (prueba en verde local o en el CI, o comprobación anotada).

**Evidencia (09-12-2026)**: CI del PR (GitHub Actions, run 48230138799): Flake8 y Pytest contra PostGIS con las migraciones 0001 a 0004, 204 pruebas en verde (`test_reportes.py` 21, `test_limite.py` 9, `test_advertencias.py` 16), cobertura de `control_cuenta.py` 100 % y de `reportes.py` 91 %. PWA: ESLint, `tsc`, Vitest y build en verde en local y en el CI. T010: comprobado leyendo `FormularioOferta.tsx`, que ya muestra el `detail` de cualquier `ErrorApi` (429 y 403 incluidos); no requirió cambios. En el equipo de desarrollo no había Docker, así que las pruebas de integración se corrieron solo en el CI.

**Evidencia tras la revisión del PR #26 (09-12-2026)**: se corrigió un interbloqueo entre reportes concurrentes del mismo autor (research D3), dos casos de reintento al publicar y el reporte inapropiado desestimado (D5). CI de la corrida 48232055767, intentos 1, 2 y 3 seguidos: 208 pruebas de la API en verde cada vez, y la PWA en verde. El PR se integró a `main` el 09-12-2026.

## Phase 1: Setup

- [X] T001 Crear `db/migrations/0004_reportes_control_cuenta.sql`: reemplazar el check de `oferta.estado` por `in ('pendiente', 'aprobada', 'rechazada', 'oculta')`; agregar `oferta.n_reportes integer not null default 0 check (n_reportes >= 0)`, `oferta.revision_pendiente boolean not null default false` e `oferta.inapropiado_desestimado boolean not null default false` (tras la revisión), todo en `begin; … commit;`; registrarla en `db/migrations/README.md`

## Phase 2: Foundational

- [X] T002 Crear `apps/api/app/control_cuenta.py` con las constantes (`LIMITE_PUBLICACIONES = 3`, ventana 10 min, ventana de advertencias 24 h, `ADVERTENCIAS_PARA_SUSPENDER = 3`, suspensión 7 días) y el SQL del estado efectivo de la cuenta (research D7)
- [X] T003 En `apps/api/app/identidad.py`, `cuenta_actual` lee el estado efectivo (manual o evento `suspension` de los últimos 7 días) y `Cuenta` suma `suspendida_hasta`

## Phase 3: User Story 1 — Reportar una oferta (P1) 🎯 MVP

**Goal**: reportar con los 4 motivos; 3 reportes de cuentas distintas o 1 de contenido inapropiado ocultan la oferta.

**Independent Test**: tres cuentas reportan la misma oferta y desaparece del mapa, la lista y la ficha.

- [X] T004 [P] [US1] Pruebas en `apps/api/tests/test_reportes.py`: 201 y fila en `reporte`; 3 cuentas → `oculta` y 404 en `GET /ofertas/{id}` y fuera de `/ofertas/cercanas`; duplicado 409 sin alterar `n_reportes`; autorreporte 403; pendiente, rechazada, vencida o inexistente 404; motivo inválido 422; sin sesión 401; `contenido_inapropiado` oculta al primero con `revision_pendiente`; reportes concurrentes no se pierden
- [X] T005 [US1] Crear `apps/api/app/routers/reportes.py` con `POST /ofertas/{oferta_id}/reportes` (research D2, D3, D4, D5) y registrarlo en `apps/api/app/main.py`
- [X] T006 [P] [US1] Cliente `reportarOferta` en `apps/web/src/ficha/reportes.ts` con pruebas en `apps/web/src/ficha/reportes.test.ts`
- [X] T007 [US1] Componente `apps/web/src/ficha/Reportar.tsx` (botón, panel con los 4 motivos, mensajes) y uso en `apps/web/src/ficha/Ficha.tsx` (research D10)

## Phase 4: User Story 2 — Límite de publicaciones (P1)

**Goal**: máximo 3 publicaciones en 10 min deslizantes; cuarta → 429 con tiempo restante; suspendida → 403.

**Independent Test**: cuatro publicaciones seguidas → la cuarta recibe 429 con `Retry-After`.

- [X] T008 [P] [US2] Pruebas en `apps/api/tests/test_limite.py`: cuarta → 429 con `Retry-After` y minutos en el mensaje, sin foto guardada; eventos de hace más de 10 min no cuentan; 20 POST concurrentes → 3 × 201 y 17 × 429 (SC-003); reintento con el mismo id no cuenta; suspendida por evento → 403
- [X] T009 [US2] Funciones `publicaciones_recientes`/`segundos_para_publicar` en `apps/api/app/control_cuenta.py` y su uso en `apps/api/app/routers/ofertas.py`: verificación previa sin bloqueo y verificación con `select … for update` de la cuenta dentro de `_insertar`; borrar la foto si la segunda rechaza (research D6)
- [X] T010 [P] [US2] En la PWA, el 429 y el 403 se muestran con el texto de la API en `apps/web/src/publicar/FormularioOferta.tsx` (comprobar; ajustar si hace falta)

## Phase 5: User Story 3 — Advertencias y suspensión (P2)

**Goal**: advertencia por oferta ocultada por reportes que no son solo "agotada"; aviso con 2; suspensión de 7 días con 3; el moderador decide en contenido inapropiado.

**Independent Test**: ocultar tres ofertas de una cuenta con reportes "spam" → la cuenta queda suspendida y recibe 403.

- [X] T011 [P] [US3] Pruebas en `apps/api/tests/test_advertencias.py`: solo "agotada" no advierte; "agotada" + "spam" advierte; 3 advertencias en 24 h suspenden y `POST /ofertas` da 403; advertencias de hace más de 24 h no cuentan; suspensión de hace 8 días ya no rige (SC-007); `/auth/yo` trae `advertencias` y `suspendida_hasta`; rechazo del moderador no advierte; `GET /moderacion/revisiones`, `suspender` y `restaurar`
- [X] T012 [US3] `registrar_advertencia` en `apps/api/app/control_cuenta.py` (bloqueo de la cuenta, conteo en 24 h, evento `suspension`) y su llamada desde `apps/api/app/routers/reportes.py` (research D8)
- [X] T013 [US3] `CuentaPropia` con `estado` efectivo, `advertencias` y `suspendida_hasta` en `apps/api/app/routers/auth.py` (research D9)
- [X] T014 [US3] Revisión del moderador en `apps/api/app/routers/reportes.py`: `GET /moderacion/revisiones`, `POST /moderacion/revisiones/{id}/suspender`, `POST /moderacion/revisiones/{id}/restaurar` (research D5)
- [X] T015 [P] [US3] `Cuenta` con `advertencias` y `suspendida_hasta` en `apps/web/src/sesion/api.ts`; `refrescar` en `apps/web/src/sesion/SesionContext.tsx`; `apps/web/src/publicar/AvisoCuenta.tsx` en `apps/web/src/publicar/Publicar.tsx`, con la fecha de término en la pantalla de suspensión
- [X] T016 [US3] Sección de revisiones en `apps/web/src/moderacion/Revisiones.tsx`, cliente en `apps/web/src/moderacion/api.ts` y uso en `apps/web/src/moderacion/Cola.tsx`

## Phase 6: Polish

- [X] T017 Flake8 y Pytest (API), ESLint, typecheck, Vitest y build (PWA) en verde, local y en el CI
- [x] T018 Recorrido manual de [quickstart.md](quickstart.md) en un navegador. Hecho en local el 10-12-2026 (`docs/e4/mediciones/recorridos-008-010/resultado.md`); en producción, por confirmar (D-4)

## Dependencies

- T001 → todo lo demás (la API escribe `oculta`).
- T002, T003 → US2 (403 por suspensión) y US3.
- US1 (T004–T007) no depende de US2; US3 depende de US1 (las advertencias nacen del ocultamiento).
- Paralelo: T004 ∥ T006; T008 ∥ T010; T011 ∥ T015.

## Implementation Strategy

MVP = Fase 1 + Fase 3 (RF-9 de punta a punta). Luego US2 (RF-11) y US3 (RF-13). Si no alcanza RF-13, el PR declara las tareas abiertas.
