---
description: "Lista de tareas de la especificación 001 · Cuentas y sesión"
---

# Tasks: Cuentas y sesión

> **Cierre al 07-12-2026**: las tareas sin marcar no se completaron antes de la entrega del 10-12-2026. No se marcan como hechas sin evidencia (constitución V). El detalle de lo que queda está en el [README de specs](../README.md).

**Input**: Design documents from `/specs/001-cuentas-sesion/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen. La constitución exige pruebas en verde en CI antes de integrar y apunta a 75 % de cobertura en la lógica de negocio (RNF-M-1).

**Organization**: las tareas se agrupan por historia de usuario. La Fase 2 contiene lo que las especificaciones 003 y 004 necesitan de esta; conviene integrarla a `main` en un primer pull request.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md a la que pertenece (US1, US2, US3)

## Path Conventions

API en `apps/api/` (código en `app/`, pruebas en `tests/`). PWA en `apps/web/src/`. Comandos en `AGENTS.md`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: dependencias, configuración y base de datos de pruebas en el CI.

- [X] T001 Agregar `argon2-cffi`, `PyJWT` y `email-validator` a `apps/api/requirements.txt` e instalarlas en el entorno virtual
- [X] T002 [P] Agregar `react-router-dom` a `apps/web/package.json` con `npm install react-router-dom` (actualiza `apps/web/package-lock.json`)
- [X] T003 [P] Agregar a `apps/api/app/config.py` los ajustes `jwt_secret` (obligatorio, sin valor por defecto en producción) y `sesion_dias` con valor 7 (P-10); agregar `JWT_SECRET` a `apps/api/.env.example` y al servicio `api` de `docker-compose.yml` con un valor solo local
- [X] T004 [P] Agregar a `.github/workflows/ci.yml`, en el trabajo de la API, un contenedor de servicio PostGIS con la misma imagen de `docker-compose.yml`, un paso que aplique `db/migrations/*.sql` en orden, y las variables `DATABASE_URL` y `JWT_SECRET` para las pruebas

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: seguridad, identidad y rutas de la PWA. Es el contrato de `contracts/identidad.md`.

**⚠️ CRITICAL**: ninguna historia puede empezar antes de esta fase. Las especificaciones 003 y 004 también dependen de ella: integrarla a `main` en cuanto termine.

- [X] T005 Crear `apps/api/tests/conftest.py` con una conexión a la base de `DATABASE_URL`, un fixture que vacíe la tabla `usuario` antes de cada prueba, un fixture `client` con `TestClient` y ayudantes para crear una cuenta con rol y estado dados
- [X] T006 [P] Escribir `apps/api/tests/test_seguridad.py` (sin base de datos): el hash empieza con `$argon2id$` y no contiene la contraseña; la verificación acepta la correcta y rechaza otra; un token emitido se lee de vuelta con el `id`; un token vencido, uno adulterado en un carácter y uno firmado con otra clave se rechazan; el vencimiento es la emisión + 7 días
- [X] T007 Implementar `apps/api/app/seguridad.py`: `hash_password` y `verificar_password` con Argon2id y parámetros por defecto de `argon2-cffi` (research.md D1); `emitir_token(id)` y `leer_token(token)` con JWT HS256 que contiene solo `sub`, `iat` y `exp` (research.md D2). Ninguna función escribe la contraseña ni el token en los logs
- [X] T008 Implementar `apps/api/app/identidad.py` según `contracts/identidad.md`: modelo `Cuenta` con `id`, `rol` y `estado`; dependencia `cuenta_actual` que lee la cabecera `Authorization: Bearer`, valida el token y consulta `usuario` por `id` con SQL parametrizado (401 si falta el token, es inválido o la cuenta no existe); `cuenta_activa` (403 si el estado no es `activo`); `moderador` (403 si el rol no es `moderador`). Mensajes en español de Chile
- [X] T009 Escribir `apps/api/tests/test_identidad.py` con dos rutas de prueba montadas solo en las pruebas (una con `cuenta_activa`, otra con `moderador`): sin token → 401; rol `usuario` en la ruta de moderador → 403; cuenta que pasa a `suspendido` con el mismo token → 403; rol cambiado a `moderador` en la base con el mismo token → 200; cuenta borrada con token vigente → 401 (quickstart.md, pasos 10 y 11)
- [X] T010 [P] Implementar `apps/web/src/sesion/almacen.ts` (guardar, leer y borrar el token en `localStorage`, tolerando que no esté disponible) con su prueba `apps/web/src/sesion/almacen.test.ts`
- [X] T011 [P] Configurar las rutas en `apps/web/src/main.tsx` y `apps/web/src/App.tsx` con `react-router-dom`: `/` muestra el mapa actual; `/registro`, `/ingresar`, `/terminos` y `/privacidad` quedan declaradas (research.md D9)

**Checkpoint**: contrato de identidad listo. Abrir el pull request hacia `main` con las fases 1 y 2.

---

## Phase 3: User Story 1 - Crear una cuenta (Priority: P1) 🎯 MVP

**Goal**: una persona crea su cuenta con correo y contraseña, aceptando los términos, y queda con la sesión abierta.

**Independent Test**: registrar un correo nuevo desde `/registro`, quedar con sesión abierta y comprobar en la base que solo hay correo y hash (quickstart.md, pasos 1 a 4, 13, 14 y 17).

### Tests for User Story 1

- [X] T012 [P] [US1] Escribir en `apps/api/tests/test_auth.py` las pruebas de `POST /auth/registro`: correo nuevo → 201 con `token`, `expira_en` y `cuenta` de rol `usuario` y estado `activo`; el mismo correo en mayúsculas → 409 y una sola fila; `acepta_terminos: false` → 422 y ninguna fila; contraseña de 7 caracteres → 422; correo mal formado → 422; la fila guardada tiene el correo en minúsculas y `password_hash` que empieza con `$argon2id$`

### Implementation for User Story 1

- [X] T013 [US1] Implementar `POST /auth/registro` en `apps/api/app/routers/auth.py` según `contracts/auth.openapi.yaml`: correo con "formato válido; hasta 254 caracteres", guardado "sin espacios alrededor y en minúsculas"; contraseña "de 8 a 128 caracteres"; `acepta_terminos` "debe venir en verdadero" y no se guarda; inserción parametrizada; la violación del índice `usuario_email_uk` responde 409 con un mensaje que sugiere iniciar sesión; responde 201 con `SesionAbierta`
- [X] T014 [P] [US1] Crear `apps/web/src/sesion/api.ts` con los tipos `Cuenta` y `SesionAbierta` del contrato y la función `registrar`, que usa `apiUrl` de `apps/web/src/lib/config.ts` y traduce 409 y 422 a mensajes para la persona
- [X] T015 [US1] Crear `apps/web/src/sesion/SesionContext.tsx` con el proveedor y el hook `useSesion()` (`cuenta` o `null`, `registrar`, `cerrar`), que guarda el token con `almacen.ts`; envolver la aplicación con el proveedor en `apps/web/src/main.tsx`
- [X] T016 [US1] Crear `apps/web/src/paginas/Registro.tsx`: campos de correo y contraseña, casilla de aceptación con enlaces a `/terminos` y `/privacidad`, indicación del campo por corregir, mensaje con enlace a `/ingresar` si el correo ya existe, y vuelta al mapa al terminar. Controles de al menos 48 × 48 px y textos en español de Chile (RNF-U-3)
- [X] T017 [P] [US1] Crear `apps/web/src/paginas/Terminos.tsx` y `apps/web/src/paginas/Privacidad.tsx` como páginas enlazables con el aviso "Texto por redactar"; no inventar contenido legal (PRD §11)

**Checkpoint**: una persona puede registrarse y queda con sesión abierta.

---

## Phase 4: User Story 2 - Iniciar y cerrar sesión (Priority: P1)

**Goal**: una persona con cuenta inicia sesión, y puede cerrarla.

**Independent Test**: iniciar sesión en `/ingresar` con una cuenta existente, recargar y seguir con sesión, y cerrarla (quickstart.md, pasos 5, 6, 15 y 16).

### Tests for User Story 2

- [X] T018 [P] [US2] Agregar a `apps/api/tests/test_auth.py` las pruebas de `POST /auth/sesion`: credenciales correctas → 200 con `token`; el correo escrito con mayúsculas y espacios también entra; contraseña incorrecta y correo inexistente → 401 con el mismo cuerpo de respuesta en ambos casos

### Implementation for User Story 2

- [X] T019 [US2] Implementar `POST /auth/sesion` en `apps/api/app/routers/auth.py`: busca la cuenta por el correo normalizado, verifica la contraseña, calcula un hash de relleno cuando el correo no existe (research.md D7), actualiza el hash si la biblioteca indica que hay que rehacerlo, y responde `SesionAbierta` o un 401 genérico
- [X] T020 [US2] Agregar `iniciarSesion` a `apps/web/src/sesion/api.ts` e `iniciar` a `apps/web/src/sesion/SesionContext.tsx`; `cerrar` borra el token y deja `cuenta` en `null`
- [X] T021 [US2] Crear `apps/web/src/paginas/InicioSesion.tsx`: correo, contraseña, mensaje genérico ante credenciales incorrectas y enlace a `/registro`. Controles de al menos 48 × 48 px
- [X] T022 [US2] Mostrar en la barra de `apps/web/src/App.tsx` "Ingresar" cuando no hay sesión y "Cerrar sesión" cuando la hay

**Checkpoint**: registro, inicio y cierre de sesión funcionan de punta a punta.

---

## Phase 5: User Story 3 - El sistema reconoce a quien hace la solicitud (Priority: P1)

**Goal**: la sesión se restablece al recargar, las solicitudes protegidas llevan el token y lo público sigue sin pedir cuenta.

**Independent Test**: llamar a `GET /auth/yo` con y sin token; recargar la PWA con sesión; abrir el mapa sin sesión (quickstart.md, pasos 7 a 9 y 12).

### Tests for User Story 3

- [X] T023 [P] [US3] Agregar a `apps/api/tests/test_auth.py` las pruebas de `GET /auth/yo`: con token → 200 con `id`, `email`, `rol` y `estado`; sin cabecera → 401; token adulterado → 401; token vencido → 401; y que `GET /health` responde 200 sin token

### Implementation for User Story 3

- [X] T024 [US3] Implementar `GET /auth/yo` en `apps/api/app/routers/auth.py` con la dependencia `cuenta_actual`; devuelve solo el correo de la propia cuenta
- [X] T025 [US3] Agregar a `apps/web/src/sesion/api.ts` un cliente para solicitudes protegidas que envía `Authorization: Bearer` y, ante un 401, borra el token y lleva a `/ingresar`; con su prueba en `apps/web/src/sesion/api.test.ts`
- [X] T026 [US3] Restablecer la sesión al cargar la aplicación en `apps/web/src/sesion/SesionContext.tsx`: si hay un token guardado, consulta `GET /auth/yo`; si responde 401, lo descarta
- [X] T027 [US3] Crear `apps/web/src/sesion/RequiereSesion.tsx`, el componente que las pantallas de 003 y 004 usan para exigir cuenta: sin sesión redirige a `/ingresar` y, al volver, regresa a la ruta de origen (`contracts/identidad.md`)
- [X] T028 [US3] Comprobar que `apps/web/src/components/Mapa.tsx` y la ruta `/` no dependen de `useSesion()` para mostrar contenido (ADR-003)

**Checkpoint**: las tres historias funcionan; 003 y 004 pueden reemplazar su cuenta de prueba.

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T029 [P] Agregar a `apps/api/tests/test_auth.py` una prueba que registre e inicie sesión capturando los logs y verifique que ninguna línea contiene el correo, la contraseña ni el token (constitución II; RNF-M-3)
- [X] T030 [P] Actualizar la sección "Comandos" de `AGENTS.md`: `JWT_SECRET` y que las pruebas de la API necesitan la base de `docker compose`
- [X] T031 [P] Actualizar `docs/prd/PRD.md`: la mitigación de R-11 nombra bcrypt y se adopta Argon2id; anotar en §13.3 las decisiones D1 y D3 de research.md con su causa
- [ ] T032 Revisar la cobertura de `apps/api/app/seguridad.py` y `apps/api/app/identidad.py` con `python -m pytest --cov=app` y completar los casos que falten para llegar a 75 % (RNF-M-1)
- [ ] T033 Ejecutar la validación de `specs/001-cuentas-sesion/quickstart.md` completa y, cuando la especificación 006 tenga la API desplegada, medir la latencia del registro y del inicio de sesión en Vercel y anotarla en ese archivo (research.md D1). No escribir una cifra que no se haya medido

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Fase 1)**: sin dependencias.
- **Foundational (Fase 2)**: depende de la Fase 1. Bloquea las tres historias y a las especificaciones 003 y 004.
- **US1, US2 y US3 (Fases 3 a 5)**: dependen de la Fase 2.
- **Polish (Fase 6)**: depende de las historias que se quieran entregar.

### User Story Dependencies

- **US1 (registro)**: independiente. Crea `api.ts` y `SesionContext.tsx`, que US2 y US3 amplían.
- **US2 (sesión)**: en la API es independiente de US1 (las pruebas crean la cuenta directamente). En la PWA amplía los archivos que creó US1.
- **US3 (identidad)**: en la API solo necesita la Fase 2. En la PWA amplía los archivos de US1 y US2.

### Within Each User Story

- Las pruebas se escriben primero y deben fallar antes de implementar.
- API antes que PWA: la pantalla necesita el endpoint.
- T013, T019 y T024 tocan el mismo archivo (`routers/auth.py`): van en secuencia o en la misma mano.
- T014, T020 y T025 tocan `sesion/api.ts`; T015, T020 y T026 tocan `SesionContext.tsx`: igual.

### Parallel Opportunities

- En la Fase 1, T002, T003 y T004 en paralelo con T001.
- En la Fase 2, T006, T010 y T011 en paralelo; T007 → T008 → T009 en secuencia.
- Con dos personas: una toma la API (T012, T013, T018, T019, T023, T024) y otra la PWA (T014 a T017, T020 a T022, T025 a T028).
- En la Fase 6, T029, T030 y T031 en paralelo.

---

## Parallel Example: User Story 1

```text
# Al mismo tiempo, en archivos distintos:
T012  Pruebas de POST /auth/registro en apps/api/tests/test_auth.py
T014  Cliente de registro en apps/web/src/sesion/api.ts
T017  Páginas de términos y privacidad en apps/web/src/paginas/

# Después:
T013  Endpoint en apps/api/app/routers/auth.py   (hace pasar T012)
T015  SesionContext.tsx                           (usa T014)
T016  Registro.tsx                                (usa T015)
```

---

## Implementation Strategy

### Primero el contrato (Fases 1 y 2)

1. Completar las fases 1 y 2.
2. Abrir un pull request pequeño hacia `main`. Desde ahí, 003 y 004 usan `cuenta_activa` y `moderador`, y todas las ramas tienen rutas y base de datos en el CI.

### MVP (US1)

3. Completar la Fase 3 y validar el registro por separado.

### Entrega incremental

4. US2: inicio y cierre de sesión.
5. US3: sesión restablecida, cliente protegido y guardia de rutas.
6. Fase 6 antes del pull request final.

Para la demostración de E3 hacen falta las tres historias: sin US2 una cuenta no sirve en una segunda visita, y sin US3 la 003 y la 004 no pueden exigir cuenta en la PWA.

---

## Notes

- Cada tarea cita el requisito o la decisión que la origina; ante una diferencia con el PRD, manda el PRD.
- No se agrega ninguna columna a `usuario` (constitución II).
- Commits pequeños, uno por tarea o grupo coherente, con mensajes en español de Chile.
- Quedan fuera de este trabajo: verificación de correo, recuperación de contraseña y baja de cuenta (P-31); límite de intentos de inicio de sesión; redacción de los textos legales.
