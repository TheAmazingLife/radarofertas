---
description: "Lista de tareas de la especificación 003 · Publicar una oferta"
---

# Tasks: Publicar una oferta

> **Cierre al 07-12-2026**: las tareas sin marcar no se completaron antes de la entrega del 10-12-2026. No se marcan como hechas sin evidencia (constitución V). El detalle de lo que queda está en el [README de specs](../README.md).

**Input**: Design documents from `/specs/003-publicar-oferta/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen. La constitución exige pruebas en verde en CI antes de integrar y apunta a 75 % de cobertura en la lógica (RNF-M-1). El endpoint se prueba contra la base PostGIS real; la pantalla se valida a mano con `quickstart.md`.

**Organization**: las tareas se agrupan por historia de usuario. La Fase 2 es lo que otras especificaciones necesitan de esta (categorías, dependencias, contrato de fotos) y va a `main` primero, en pull requests chicos.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md a la que pertenece (US1, US2, US3)

## Path Conventions

API en `apps/api/app/` y `apps/api/tests/`; PWA en `apps/web/src/publicar/`. En los archivos compartidos solo se agrega lo indicado (plan de desarrollo §4): una ruta en `App.tsx` y variables al final de `config.py` y `.env.example`. No se editan `main.py`, `conftest.py`, `index.css`, `docker-compose.yml` ni el PRD.

---

## Phase 1: Setup

- [X] T001 Entorno local: PostGIS con las migraciones aplicadas, entorno virtual de la API con Python 3.12 y `npm ci` en `apps/web` (AGENTS.md)
- [X] T002 Crear `.specify/feature.json` apuntando a `specs/003-publicar-oferta` (local, no se sube)

---

## Phase 2: Foundational (Blocking Prerequisites)

**⚠️ CRITICAL**: 004 y 005 dependen de las categorías; la 003 no compila sin las dependencias. Cada una en su propio pull request.

- [X] T003 Rama `003-categorias-provisionales`: `db/migrations/0003_categorias_provisionales.sql` con las 7 categorías provisionales, ids 1 a 7 (research.md D8)
- [X] T004 [P] Rama `003-dependencias-api`: `python-multipart` y `boto3>=1.36` en `apps/api/requirements.txt` (research.md D1 y D3)
- [X] T005 Contratos: `specs/003-publicar-oferta/contracts/publicar.openapi.yaml` y `contracts/fotos.md`
- [X] T006 Variables `FOTOS_BACKEND`, `FOTOS_DIR`, `FOTOS_URL_BASE` y `R2_*` al final de `apps/api/app/config.py` y de `apps/api/.env.example`, con su comentario
- [X] T007 [P] Pruebas de `apps/api/tests/test_fotos.py`: `tipo_de` (JPEG, WebP, PNG, vacío), `nueva_clave` (formato, no se repite), `url_publica`, `AlmacenLocal` (guardar, leer, borrar dos veces, clave inválida), `AlmacenR2` con un cliente falso (argumentos exactos de `put_object` y `delete_object`), `almacen()` según `FOTOS_BACKEND` y la guardia de Vercel
- [X] T008 Implementar `apps/api/app/fotos.py`: `PESO_MAXIMO`, `tipo_de`, `nueva_clave`, `clave_valida`, `url_publica`, `AlmacenLocal`, `AlmacenR2` (importa `boto3` solo al crear el cliente) y la dependencia `almacen()` (research.md D2 a D6)

**Checkpoint**: `flake8` y `pytest` en verde.

---

## Phase 3: User Story 1 - Publicar la rebaja (Priority: P1) 🎯 MVP

**Goal**: con foto, pin y sesión, la oferta se crea `pendiente` y se muestra "Tu oferta está en revisión".

**Independent Test**: quickstart.md, validaciones 2 a 5.

### Tests for User Story 1

- [X] T009 [US1] En `apps/api/tests/test_ofertas.py`, con el almacenamiento reemplazado por un `AlmacenLocal` en un directorio temporal: publicación correcta (201; fila `pendiente` con `user_id`, ubicación, categoría y `expires_at - created_at` = 24 h exactas; evento `publicacion`; foto guardada con la clave de `imagen_key`); `GET /ofertas/categorias` devuelve las 7 en orden; `GET /ofertas/fotos/{clave}` sirve la foto y responde 404 a una clave inválida o inexistente; HTML en la descripción se guarda como texto; los logs no contienen la descripción ni las coordenadas

### Implementation for User Story 1

- [X] T010 [US1] Implementar en `apps/api/app/routers/ofertas.py` `GET /ofertas/categorias`, `GET /ofertas/fotos/{clave}` y `POST /ofertas`: validar, guardar la foto, insertar oferta y evento en una transacción y responder 201 con `{id, estado, created_at, expires_at}` (data-model.md, research.md D4)
- [X] T011 [P] [US1] `apps/web/src/publicar/api.ts`: `obtenerCategorias()` y `publicarOferta()` con `pedirConSesion` y cuerpo `FormData`; pruebas en `api.test.ts`
- [X] T012 [US1] `apps/web/src/publicar/Publicar.tsx`, `FormularioOferta.tsx` y `publicar.css`: pasos captura → formulario → enviada, con `<CapturaOferta>` de `../captura` en un contenedor con alto definido
- [X] T013 [US1] Agregar en `apps/web/src/App.tsx` la ruta `/publicar` dentro de `<RequiereSesion>`, con sus imports

**Checkpoint**: la historia 1 funciona de punta a punta en local.

---

## Phase 4: User Story 2 - Corregir antes de publicar (Priority: P1)

**Goal**: cada dato faltante o inválido tiene su mensaje y se corrige sin perder la foto ni el pin.

**Independent Test**: quickstart.md, validaciones 6 a 9.

### Tests for User Story 2

- [X] T014 [P] [US2] En `apps/api/tests/test_ofertas.py`: descripción vacía, solo espacios y de 141 caracteres (y 140 con emojis aceptada); categoría inexistente o no numérica; pin fuera del rectángulo, en el borde y `NaN`; foto ausente, de más de 500 KB (413) y PNG (415); falla del almacenamiento → 503 sin oferta; falla de la base → 503 y foto borrada; falla de la base y del borrado → 503 igual; mismo `id` dos veces → una fila y un evento; `id` de otra cuenta → 409; `id` mal formado → 422
- [X] T015 [P] [US2] `apps/web/src/publicar/validar.test.ts` y `areaServicio.test.ts`: mensajes por campo, conteo por caracteres y los cuatro bordes del rectángulo

### Implementation for User Story 2

- [X] T016 [P] [US2] `apps/web/src/publicar/areaServicio.ts` (`AREA_SERVICIO`, `dentroDelArea`) y `validar.ts` (`largoDescripcion`, `validarOferta`), marcados como provisionales donde corresponde
- [X] T017 [US2] En `FormularioOferta.tsx`: mensajes por campo, contador de 140, botones "Cambiar foto" y "Mover el pin" (con `inicial` y `pasoInicial="ubicacion"`), "Publicar" deshabilitado mientras envía; el error de la API se muestra tal cual
- [X] T018 [US2] Idempotencia en la PWA: el borrador lleva un `id` que se manda en cada intento (research.md D9)

**Checkpoint**: las historias 1 y 2 funcionan.

---

## Phase 5: User Story 3 - Publicación bloqueada por la cuenta (Priority: P2)

**Goal**: sin sesión o con la cuenta suspendida, la publicación se rechaza con un mensaje claro y sin perder lo hecho.

**Independent Test**: quickstart.md, validaciones 1, 10 y 11.

- [X] T019 [P] [US3] En `apps/api/tests/test_ofertas.py`: sin token → 401; cuenta suspendida → 403; en ambos casos no se guarda foto ni oferta
- [X] T020 [US3] `apps/web/src/publicar/borrador.ts` y `borrador.test.ts`: borrador en memoria de módulo con la cuenta dueña; se descarta al publicar o si ingresa otra cuenta (research.md D10)
- [X] T021 [US3] En `Publicar.tsx`: si `cuenta.estado === 'suspendido'`, avisar antes de capturar; un 403 de la API se muestra tal cual

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T022 Verificación: `flake8` y `CI=1 pytest -rs --cov=app` con la base arriba (ninguna "skipped"); `npm run lint`, `typecheck`, `test` y `build`
- [X] T023 Prueba de humo con uvicorn real y el backend local por defecto: registrarse, publicar con `curl`, revisar la fila con `psql` y abrir la foto
- [ ] T024 Validaciones manuales de quickstart.md en el navegador. Hecho en parte el 15-11-2026 con Chromium sin interfaz (Playwright) en un computador: validaciones 1 a 4, 6 a 8, 10 y 11 sin fallas. Faltan la 5 (necesita el mapa de la 005), la 9 y la prueba en teléfonos reales
- [ ] T025 Comprobar los cuatro límites del rectángulo sobre OpenStreetMap (research.md D7)
- [X] T026 Backend R2 contra el bucket real, cuando exista (006). **Hecho el 15-11-2026**: con la API en local y `FOTOS_BACKEND=r2`, `POST /ofertas` respondió 201, la foto se leyó por la dirección pública del bucket idéntica a la enviada, y `borrar()` la eliminó. Pendiente aparte: con `R2_ENDPOINT_URL` mal escrita la API responde 500 y no el 503 de los demás fallos de almacenamiento
- [X] T027 Enviar a D. Soto las decisiones de research.md para el PRD §13.3 (P-24, P-25 y D1 a D13), y avisar al equipo lo compartido (plan.md). **Anotadas en el PRD §13.3 el 16-11-2026**

---

## Dependencies & Execution Order

- Fase 2 antes que todo: T003 y T004 en sus ramas; `003-publicar-oferta` las incorpora por merge para correr las pruebas antes de que se integren.
- API (T007 a T010, T014, T019) antes que la PWA (T011 a T013, T015 a T018, T020, T021).
- T022 a T025 antes de abrir el pull request de la funcionalidad.

## Si el tiempo no alcanza (orden de recorte)

1. El `id` de idempotencia (T018 y su parte de T014); queda el botón deshabilitado mientras envía.
2. Los mensajes finos de la historia 2 (T017): se deja el error genérico (plan de desarrollo §10).
3. Conservar el borrador al pasar por `/ingresar` (T020).

No se recorta: la validación en el servidor, el estado `pendiente` ni la compensación entre foto y oferta.
