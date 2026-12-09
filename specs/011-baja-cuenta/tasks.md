# Tasks: Baja voluntaria de cuenta

**Input**: Design documents from `/specs/011-baja-cuenta/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/cuenta.openapi.yaml, quickstart.md

**Tests**: la spec define pruebas independientes por historia y SC verificables; se incluyen pruebas de integración (Pytest + PostGIS), unitarias de `baja.py` con un almacén falso y unitarias de la PWA (Vitest).

Una tarea se marca `[X]` solo con evidencia (prueba en verde local o en el CI, o comprobación anotada).

**Evidencia local (09-12-2026)**: Flake8 sin errores; Pytest con las 6 unitarias de `baja.py` en verde y las 16 de integración omitidas (en el equipo no hay Docker; corren en el CI). PWA: ESLint, `tsc`, Vitest (180 pruebas, 12 nuevas en `cuenta/`) y build en verde. T001: claves foráneas verificadas leyendo `0001` (cascada en `oferta.user_id`, `reporte.user_id`, `confirmacion.user_id`, `evento_emisor.user_id`; `set null` en `oferta.revisado_por`); `0002` y `0004` no las cambian. T007 y T008: recorrido en un navegador contra una API falsa local (no la API real): contraseña errada muestra "La contraseña no es correcta." y la sesión sigue; la correcta vuelve al mapa con el aviso, la barra muestra "Ingresar", el token local se borra y al cerrar el aviso se limpia el estado de la navegación.

## Phase 1: Setup

- [X] T001 Verificar en `db/migrations/0001_esquema_inicial.sql`, `0002` y `0004` que `oferta.user_id`, `reporte.user_id`, `confirmacion.user_id` y `evento_emisor.user_id` borran en cascada y que `oferta.revisado_por` queda en nulo; sin migración (research D8)

## Phase 2: Foundational

- [X] T002 Crear `apps/api/app/baja.py` con `dar_de_baja(conn, almacen, cuenta_id)`: leer `imagen_key`, confirmar, borrar fotos (una excepción cuenta como todas fallidas), borrar ofertas y cuenta en una transacción, reintentar las fotos de ofertas nuevas y registrar una línea JSON con conteos (research D3)

## Phase 3: User Story 1 — Eliminar mi cuenta (P1) 🎯 MVP

**Goal**: con la contraseña correcta se borra la cuenta con sus ofertas, fotos, reportes, confirmaciones y eventos, y su sesión deja de servir.

**Independent Test**: una cuenta con oferta, reporte y confirmación se da de baja; no queda nada suyo y su token da 401.

- [ ] T003 [P] [US1] Pruebas de integración en `apps/api/tests/test_baja_cuenta.py`: 204 y borrado de cuenta, ofertas en los cuatro estados, fotos, reportes, confirmaciones y eventos; lo ajeno se conserva; token anterior → 401 en `/auth/yo`, `POST /ofertas` y otra baja; inicio de sesión → 401; registro con el mismo correo → 201; log sin correo, id, contraseña ni token
- [X] T004 [P] [US1] Pruebas unitarias de `baja.py` en `apps/api/tests/test_baja_cuenta.py` con conexión y almacén falsos: R2 que lanza excepción, ofertas publicadas durante la baja, cuenta ya eliminada
- [X] T005 [US1] Crear `apps/api/app/routers/cuenta.py` con `DELETE /auth/cuenta` (research D1) y la dependencia `almacen_de_baja`; registrarlo en `apps/api/app/main.py`
- [X] T006 [P] [US1] `pedir` acepta 204 sin cuerpo en `apps/web/src/sesion/api.ts`; cliente `eliminarCuenta` en `apps/web/src/cuenta/api.ts` con pruebas en `apps/web/src/cuenta/api.test.ts`
- [X] T007 [US1] Pantalla `apps/web/src/cuenta/MiCuenta.tsx` (ruta `/cuenta` tras `RequiereSesion` en `apps/web/src/App.tsx`) y enlace "Cuenta" en `apps/web/src/shell/Encabezado.tsx`
- [X] T008 [US1] Aviso `apps/web/src/cuenta/AvisoCuentaEliminada.tsx` con la lógica en `apps/web/src/cuenta/aviso.ts` (+ `aviso.test.ts`), montado en `apps/web/src/App.tsx`

## Phase 4: User Story 2 — Confirmar con la contraseña (P1)

**Goal**: una contraseña errada no borra nada ni cierra la sesión.

**Independent Test**: baja con contraseña errada → 403, todo intacto y `/auth/yo` sigue respondiendo 200.

- [ ] T009 [P] [US2] Pruebas en `apps/api/tests/test_baja_cuenta.py`: contraseña errada → 403 sin borrar nada (ni la foto) y la sesión sigue; sin sesión → 401; sin contraseña o con más de 128 caracteres → 422; almacén sin configurar → 503 sin borrar
- [ ] T010 [US2] 403 "La contraseña no es correcta." en `apps/api/app/routers/cuenta.py` (research D2); en la PWA, `MiCuenta.tsx` muestra el mensaje y la sesión sigue (cubierto por `cuenta/api.test.ts`)

## Phase 5: User Story 3 — Cuentas suspendidas y moderadoras (P2)

**Goal**: el estado y el rol no impiden la baja; lo que revisó un moderador se conserva.

**Independent Test**: una cuenta suspendida y una moderadora se dan de baja; la oferta revisada queda con `revisado_por` nulo.

- [ ] T011 [P] [US3] Pruebas en `apps/api/tests/test_baja_cuenta.py`: suspendida a mano y por evento `suspension` → 204; moderadora (también la única) → 204 y la oferta ajena que revisó sigue con `revisado_por` nulo

## Phase 6: Polish

- [X] T012 [P] Agregar la fila de la 011 en `specs/README.md`
- [ ] T013 Flake8 y Pytest (API), ESLint, typecheck, Vitest y build (PWA) en verde en local; Pytest de integración en verde en el CI
- [ ] T014 Recorrido manual del `quickstart.md` en un navegador (necesita API y base locales)

## Dependencies & Execution Order

- T001 → T002 → T005. T003, T004, T009 y T011 se escriben en paralelo con T005 y corren en el CI.
- T006 → T007 → T008 (la pantalla usa el cliente; el aviso lo dispara la pantalla).
- La API (fase 3) y la PWA (T006 a T008) son independientes hasta el recorrido manual (T014).
