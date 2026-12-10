---
description: "Lista de tareas de la especificación 009 · Purga y respaldo"
---

# Tasks: Purga y respaldo

**Input**: Design documents from `/specs/009-purga-respaldo/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen. La purga se prueba con Pytest contra la base PostGIS real; el respaldo y la restauración, con los scripts contra un PostgreSQL 17 local (quickstart §3). Lo que exige las cuentas reales (Supabase, R2, Actions programado) queda **por confirmar** y no se marca sin evidencia (constitución V).

**Organization**: por historia de usuario. US1 y US3 comparten `app/purga.py`: la historia 3 (reintentos y alerta) se construye sobre la 1.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md (US1 a US3)

## Path Conventions

API en `apps/api/app/`; pruebas en `apps/api/tests/test_purga.py`; scripts en `db/respaldo/`; workflow en `.github/workflows/purga-respaldo.yml`. Sin migración (la `0005` queda sin usar). No se tocan `docs/prd/PRD.md`, `specs/README.md`, `AGENTS.md`, `docs/adr/README.md` ni `docs/plan-desarrollo.md` (los actualiza la sesión coordinadora). La PWA no cambia.

---

## Phase 1: Setup

- [ ] T001 `.specify/feature.json` apuntando a `specs/009-purga-respaldo` (local, no se sube) y base PostGIS 17 local con las migraciones `0001` a `0003` — `feature.json` creado. **No** hubo PostGIS local (sin Docker; Homebrew no pudo instalar PostGIS por un conflicto con `thrift`): las pruebas de integración corrieron en el CI
- [x] T002 Plan, research, data-model, contratos y quickstart en `specs/009-purga-respaldo/`

---

## Phase 2: Foundational

**⚠️ CRITICAL**: la purga y el endpoint dependen de esto.

- [x] T003 [P] `purga_token` y `cron_secret` (ambos `""` por defecto) en `apps/api/app/config.py`, y `PURGA_TOKEN` / `CRON_SECRET` comentados en `apps/api/.env.example`
- [x] T004 [P] `borrar_varias(claves) -> set[str]` (devuelve las que fallaron; R2 con una `DeleteObjects` de hasta 1.000 claves y `Quiet`) y `anteriores_a(limite) -> list[str]` (claves válidas con fecha anterior a `limite`; R2 con `ListObjectsV2` paginado) en `AlmacenLocal`, `AlmacenR2` y el `Protocol` de `apps/api/app/fotos.py`

---

## Phase 3: User Story 1 - Purga de ofertas vencidas (Priority: P1) 🎯 MVP

**Goal**: cada ejecución borra físicamente las ofertas vencidas en cualquier estado, con reportes, confirmaciones y foto, y los `evento_emisor` de más de 90 días.

**Independent Test**: sembrar una oferta con `created_at` de hace 25 h, llamar a `POST /purga` y comprobar que no quedan filas ni foto.

### Tests for User Story 1

- [x] T005 [P] [US1] `apps/api/tests/test_purga.py`: token (sin cabecera 401, token errado 401, sin `PURGA_TOKEN` ni `CRON_SECRET` configurados 503, `CRON_SECRET` por `GET` 200)
- [x] T006 [P] [US1] `apps/api/tests/test_purga.py`: oferta de 24 h 1 s borrada con su foto, sus reportes y sus confirmaciones; `pendiente`, `aprobada` y `rechazada` vencidas también; `oculta` también (la `0004` de la 008 ya está en `main`); oferta vigente intacta con su foto; oferta con `expires_at` futuro pero `created_at` de hace 25 h, borrada (research D2) — `oculta` incluida tras integrar la `0004`
- [x] T007 [P] [US1] `apps/api/tests/test_purga.py`: `evento_emisor` de 91 días borrado y de 89 días conservado (P-14); dos purgas seguidas: la segunda responde todo en 0 (FR-004); lote: con tope 2 y 3 vencidas, `quedan = 1`
- [x] T008 [P] [US1] `apps/api/tests/test_purga.py`: foto huérfana de más de 24 h borrada; foto de menos de 24 h sin oferta conservada; archivo con nombre no válido nunca se toca (research D5)
- [x] T009 [P] [US1] `apps/api/tests/test_purga.py`: la línea de log de la purga solo trae conteos: ni ids, ni claves de fotos, ni descripciones, ni correos (FR-014)

### Implementation for User Story 1

- [x] T010 [US1] `apps/api/app/purga.py`: `purgar(conn, almacen, lote=500) -> Resultado` según research D2 a D5 y D11 (vencidas por `expires_at <= now()` o `created_at <= now() - interval '24 hours'`, sin filtrar por `estado`; fotos primero, filas después; `evento_emisor` con `created_at < now() - interval '90 days'`; barrido de huérfanas; log JSON solo con conteos)
- [x] T011 [US1] `apps/api/app/routers/purga.py`: `GET` y `POST /purga`, comparación de token con `secrets.compare_digest` contra `PURGA_TOKEN` y `CRON_SECRET`, 503 si ninguno está configurado, `Cache-Control: no-store`; registrar el router en `apps/api/app/main.py`
- [x] T012 [US1] Pytest de `test_purga.py` en verde contra PostGIS local y Flake8 limpio en `apps/api` — en verde en el CI del PR #28 (no en local, ver T001); Flake8 limpio en local y en CI

**Checkpoint**: la purga funciona invocada a mano.

---

## Phase 4: User Story 2 - Respaldo horario a R2 (Priority: P1)

**Goal**: copia horaria de solo `usuario`, `evento_emisor` y `categoria` a un bucket privado de R2, con 7 días de retención y restauración en ≤ 30 min.

**Independent Test**: correr `respaldar.sh` con `RESPALDO_DIR`, revisar `pg_restore --list` y restaurar en una base limpia con `restaurar.sh`.

- [x] T013 [P] [US2] `db/respaldo/respaldar.sh`: `pg_dump --format=custom --data-only` de las tres tablas (research D9); con `R2_RESPALDO_BUCKET` sube a `respaldos/radarofertas-AAAAMMDDTHHMMZ.dump` con `aws s3 cp` y borra las copias de más de 7 días (research D10); con `RESPALDO_DIR` la deja en local; `PG_DUMP` configurable para usar la imagen `postgres:17-alpine`
- [x] T014 [P] [US2] `db/respaldo/restaurar.sh <copia>`: aplica `db/migrations/*.sql` en orden, `truncate` de `usuario`, `evento_emisor` y `categoria` y `pg_restore --data-only` con `ON_ERROR_STOP`
- [x] T015 [US2] Validar contra PostgreSQL 17 local: `pg_restore --list` solo con `TABLE DATA` de las tres tablas; restauración en una base limpia con conteos iguales y `oferta` vacía; anotar el tiempo local en `quickstart.md` §6 (no es el RTO de producción) — hecho en el CI (PostGIS 17-3.5 con `pg_dump`/`pg_restore` 17 en contenedor), no en local; el tiempo del CI no es el RTO (quickstart §6)

**Checkpoint**: el respaldo funciona en local.

---

## Phase 5: User Story 3 - Fallas y reintentos (Priority: P2)

**Goal**: una foto que no se pudo borrar se reintenta en la siguiente ejecución; si la oferta sigue 40 min después de vencer, hay alerta; cualquier fallo hace fallar el job.

**Independent Test**: con un almacén que falla, la oferta queda; al volver R2, la siguiente purga la borra; con una oferta vencida hace 61 min que no se puede borrar, `alerta = true`.

- [x] T016 [P] [US3] `apps/api/tests/test_purga.py`: almacén que falla en una clave: esa oferta queda (`fotos_fallidas = 1`, `quedan = 1`) y las demás se borran; al reintentar con el almacén sano, se borra; almacén que lanza excepción entera: ninguna fila borrada y respuesta 200 con todas como fallidas
- [x] T017 [P] [US3] `apps/api/tests/test_purga.py`: `alerta = false` con fallo de una oferta vencida hace 10 min; `alerta = true` con fallo de una vencida hace 61 min (research D8)
- [x] T018 [US3] Alerta y manejo de excepción del almacén en `apps/api/app/purga.py`
- [x] T019 [US3] `.github/workflows/purga-respaldo.yml`: `schedule` `17 * * * *` y `47 * * * *` y `workflow_dispatch` con entrada `respaldo`; paso de purga con `curl` (repite mientras `quedan > 0`, hasta 5 veces; falla si el código no es 200 o si `alerta`; `::warning::` si `fotos_fallidas > 0`); paso de respaldo solo en `17 * * * *` o a mano, con `postgres:17-alpine`; `concurrency` para no solapar ejecuciones; `timeout-minutes`; permisos mínimos (research D6 a D8)
- [x] T020 [US3] Validar la sintaxis del workflow (por ejemplo con `actionlint` si está disponible) y la lógica del paso de purga contra la API local — `actionlint` 1.7.12 sin observaciones; el `run` del paso de purga se probó contra un servidor falso (lote, foto fallida, alerta, HTTP 500)

---

## Phase 6: Polish & Cross-Cutting Concerns

- [x] T021 [P] Cron diario en `apps/api/vercel.json` (`23 6 * * *` a `/purga`, research D7) — la vista previa de la API en Vercel se desplegó con el cron
- [x] T022 Suite completa de la API (`pytest --cov=app`) y Flake8 en verde en local; CI en verde en el pull request — en el CI, tras rebasar sobre `main` con la `0004`: 235 pasan y ninguna se omite. En local solo Flake8 y las pruebas sin base (sin PostGIS, ver T001)
- [x] T023 Registro de lo validado en `specs/009-purga-respaldo/quickstart.md` §6, con fecha y fuente; lo no medido queda **por confirmar**
- [x] T024 Lista para la sesión coordinadora: cambios en `docs/prd/PRD.md` (C-15, §9.2, §14.4), ADR-007 (pregunta abierta respondida), variables nuevas y secretos a cargar — en el mensaje final y en la nota de la carpeta compartida
- [ ] T025 Configurar en Vercel `PURGA_TOKEN` y `CRON_SECRET` y en GitHub los secretos de quickstart §1 (**dueño de las cuentas**) — **Avance 10-12-2026**: el bucket de respaldos y los cinco secretos de GitHub están cargados y la copia sube; el `CRON_SECRET` de Vercel sigue **por confirmar**
- [ ] T026 Validación en producción, quickstart §4.1 a §4.6: respaldo real, `pg_restore --list` de una copia real, RTO cronometrado, minutos facturables por ejecución, 168 copias (**después de integrar**) — **Avance 10-12-2026**: 4.1 y 4.2 en verde (copia de 3.416 bytes, 25 s, retención con 2 copias); faltan 4.3 a 4.6

---

## Dependencies & Execution Order

- **Fase 1 → Fase 2 → US1**. US2 (scripts) no depende de la API y puede ir en paralelo con US1.
- **US3** extiende `purga.py` (T018 después de T010) y el workflow (T019) necesita US1 (endpoint) y US2 (scripts).
- **Fase 6**: T022 al final; T025 y T026 son del dueño de las cuentas y ocurren después de integrar a `main` (los `schedule` solo corren desde la rama por defecto).

## Parallel Example

```text
# Después de la Fase 2:
T005–T009 (pruebas US1)  ||  T013, T014 (scripts US2)
# Después de T010:
T016, T017 (pruebas US3)  ||  T021 (vercel.json)
```

## Implementation Strategy

1. MVP = US1: la purga invocable a mano ya cumple el límite de 25 h si alguien la llama.
2. US2 en paralelo: el respaldo es independiente de la API.
3. US3 cierra el ciclo: workflow programado, reintentos y alertas.
4. Lo de producción (T025, T026) queda en manos del dueño de las cuentas.
