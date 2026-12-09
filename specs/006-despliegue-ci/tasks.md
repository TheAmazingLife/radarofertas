---
description: "Lista de tareas de la especificación 006 — Despliegue e integración continua"
---

# Tasks: Despliegue e integración continua

> **Cierre al 07-12-2026**: el despliegue del 17-11-2026 (T007, T008, T010, T011 y T013) se integró a `main` el 09-12-2026 con el pull request #18; su evidencia está en el registro de `quickstart.md`. El resto de las abiertas no se completó antes de la entrega del 10-12-2026 y no se marca como hecho sin evidencia (constitución V). El detalle está en el [README de specs](../README.md).

**Input**: Design documents from `/specs/006-despliegue-ci/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: no se escriben pruebas nuevas. Esta especificación casi no escribe código: la verificación es el propio CI, que ya existe, más la guía de [quickstart.md](quickstart.md). Lo único que se agrega al CI es `npm run typecheck` en el trabajo de la PWA, y ya está en esta rama.

**Organization**: las tareas se agrupan por historia de usuario. La mayoría son gestiones en paneles (Vercel, Supabase, Cloudflare, GitHub) que **no puede hacer un agente**: las ejecuta M. Figueroa, y el PRD §14.3 se las asigna. Las de código y documentación sí las puede hacer cualquiera del equipo.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos o paneles distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md a la que pertenece (US1 a US4)
- Las tareas de paneles dicen qué se hace y qué se verifica, para que quede constancia de que se hizo

## Path Conventions

Todo lo que se escribe vive en `apps/api/vercel.json`, `apps/web/vercel.json`, `.github/workflows/ci.yml`, `db/migrations/README.md`, `AGENTS.md` y `specs/006-despliegue-ci/`. No se edita `docker-compose.yml` salvo que la verificación del entorno local lo exija (Fase 6), ni el PRD (lo edita D. Soto).

---

## Phase 1: Setup

- [X] T001 Rama `006-despliegue-ci` al día con `main` (merge del 15-11-2026; trae ADR-001 a ADR-007, la PoC y el arreglo del pooler)
- [X] T002 `npm run typecheck` en el trabajo de la PWA de `.github/workflows/ci.yml` (ya estaba en esta rama, como único commit propio)
- [X] T003 Artefactos de Spec Kit: `research.md`, `plan.md`, `data-model.md`, `contracts/entornos.md`, `contracts/despliegue.md` y `quickstart.md`

---

## Phase 2: Foundational (Blocking Prerequisites)

**⚠️ CRÍTICO**: sin la base de producción no hay nada que publicar. Va antes de las historias.

- [X] T004 `db/migrations/README.md` **nuevo**: el procedimiento de aplicación (orden alfabético, editor SQL de Supabase o `psql`, verificación posterior) y la tabla de migraciones aplicadas con `0001`, `0002` y `0003` en estado "pendiente" (research.md D4)
- [X] T005 Aplicar `0001`, `0002` y `0003` en el proyecto de Supabase `sa-east-1`, en orden, y anotar en `db/migrations/README.md` la fecha, quién y cómo se verificó. **Verificado el 15-11-2026** por D. Soto: las tres ya estaban aplicadas (las seis tablas, las 7 categorías y la seguridad por filas activa). La `0003` la aplicaron M. Figueroa y D. Soto; la fecha exacta está **por confirmar**
- [X] T006 Verificar que la cadena del pooler (`:6543`) funciona con `prepare_threshold=None`, anotar en `contracts/entornos.md` si hace falta `?sslmode=require` (research.md D3) y confirmar que el proyecto de Supabase está en `sa-east-1` (FR-012). **Hecho el 15-11-2026**: el puerto 6543 funciona con `prepare_threshold=None`, no hace falta `sslmode` (la conexión ya va cifrada) y el proyecto está en `sa-east-1`. Ojo: con ese mismo host, el puerto 5432 es el pooler en modo sesión y no sirve para la API

**Checkpoint**: la base de producción tiene el mismo esquema que el entorno local y el registro dice qué está aplicado.

---

## Phase 3: User Story 1 - La aplicación está publicada (Priority: P1) 🎯 MVP

**Goal**: una persona abre una dirección pública desde su teléfono y usa la aplicación, que habla con la API y esta con la base de producción y con R2.

**Independent Test**: abrir la dirección pública en un teléfono con datos móviles y comprobar que carga el mapa, que `/health` responde y que una foto publicada se ve desde una ventana privada.

### Implementation for User Story 1

- [X] T007 [P] [US1] Crear el proyecto de Vercel de la **API**: directorio raíz `apps/api`, sin framework, con *Enable access to System Environment Variables* marcado y los previews desactivados (contracts/entornos.md). **Hecho el 17-11-2026** por J. San Martín: `https://radarofertas-api.vercel.app`
- [X] T008 [P] [US1] Crear el proyecto de Vercel de la **PWA**: directorio raíz `apps/web`, framework Vite, salida `dist`, `VITE_API_URL` cargada **antes** del primer build y los previews desactivados. **Hecho el 17-11-2026** por J. San Martín: `https://radarofertas-web.vercel.app`
- [X] T009 [P] [US1] Crear el bucket de R2 de fotos (`radarofertas-fotos`), habilitar el acceso público por `r2.dev`, comprobar que no permite listar y generar el token de API (research.md D5). **Hecho el 15-11-2026** por D. Soto: responde en `https://pub-422508011643422eb6e280cfc5134d7e.r2.dev`, no lista objetos y el token (de cuenta, limitado al bucket) guarda y borra. **Por confirmar**: si Cloudflare pidió un medio de pago al activar R2 (T020)
- [X] T010 [US1] Cargar en el proyecto de la API las variables de [contracts/entornos.md](contracts/entornos.md): `DATABASE_URL`, `JWT_SECRET`, `CORS_ORIGINS` con la dirección pública de la PWA, `FOTOS_BACKEND=r2`, `FOTOS_URL_BASE` y las cuatro de R2. **Hecho el 17-11-2026** por J. San Martín; la API publicada lee la base y las fotos de R2 (`quickstart.md`, registro)
- [X] T011 [US1] Desplegar la API y comprobar `GET /health` público: responde 200 y no consulta la base (RNF-D-1). **Comprobado el 17-11-2026** en `https://radarofertas-api.vercel.app/health` (`quickstart.md`, registro)
- [ ] T012 [US1] Desplegar la PWA y comprobar que carga por HTTPS desde un teléfono con datos móviles (US1 escenario 1, SC-001; `quickstart.md` §1.1)
- [X] T013 [US1] Probar CORS: la PWA publicada llama a la API y la llamada se acepta; desde un origen ajeno, se rechaza (US1 escenario 4, FR-005; `quickstart.md` §1.5). **Comprobado el 17-11-2026** con solicitudes `OPTIONS` desde `curl`, no desde un navegador (`quickstart.md`, registro)
- [ ] T014 [US1] Publicar una oferta real desde el teléfono, abrir la dirección de su foto en una ventana privada y borrar la oferta de prueba de la base (`quickstart.md` §1)

**Checkpoint**: el flujo principal funciona en producción, que es lo que la E3 exige.

---

## Phase 4: User Story 2 - Cada cambio se verifica y se despliega solo (Priority: P1)

**Goal**: un pull request muestra sus verificaciones, no se integra en rojo y, al integrarlo, queda publicado sin pasos manuales.

**Independent Test**: abrir un pull request con un error de lint y otro correcto; integrar el correcto y medir cuánto tarda en estar publicado.

### Implementation for User Story 2

- [ ] T015 [US2] Proteger `main` en GitHub: exigir los trabajos `API (Flake8 y Pytest)` y `PWA (ESLint, tipos, Vitest y build)`, sin permitir integración con verificaciones fallidas (FR-007, research.md D12)
- [ ] T016 [US2] Comprobar que un pull request con un error de lint **no** se puede integrar (US2 escenario 2, SC-002; `quickstart.md` §2.1)
- [ ] T017 [US2] Medir tres veces el tiempo desde la integración a `main` hasta el despliegue publicado en Vercel y anotar las tres marcas en `quickstart.md` §2 y en `docs/` con su fuente (RNF-P-3, SC-003; research.md D11)
- [ ] T018 [US2] Probar la vuelta atrás: integrar un cambio visible, promover el despliegue anterior desde Vercel y comprobar que producción sigue en pie; anotar la fecha en `quickstart.md` §5 (research.md D7)

**Checkpoint**: integrar es publicar, y hay una vuelta atrás probada si algo sale mal el 17.

---

## Phase 5: User Story 3 - Los secretos y los costos están bajo control (Priority: P1)

**Goal**: ninguna credencial en el repositorio ni en su historial, todo en nivel gratuito y la configuración documentada para quien llegue nuevo.

**Independent Test**: revisar el repositorio y su historial en busca de credenciales, y los paneles de facturación de cada proveedor.

### Implementation for User Story 3

- [X] T019 [US3] Barrido del repositorio y del historial: solo hay `.env.example`, las cadenas de conexión apuntan a `localhost`/`db` y `pooler.supabase.com` no aparece en ningún commit (FR-009, SC-005)
- [ ] T020 [P] [US3] Revisar la facturación de Vercel, Supabase y Cloudflare: US$ 0 y ninguna tarjeta asociada (FR-002, SC-004)
- [ ] T021 [P] [US3] Verificar y anotar la cuota de minutos de Actions del repositorio privado; si no alcanza para la purga de después de E3, dejarlo escrito junto a P-39 (P-21; **Por confirmar**: hoy no está en `docs/`)
- [ ] T022 [US3] Actualizar `AGENTS.md` con las direcciones públicas y la matriz de variables de [contracts/entornos.md](contracts/entornos.md): qué variable va en local, en el CI y en Vercel, y cuáles son secretas (FR-009, FR-011)

**Checkpoint**: nadie publica con una credencial en el repositorio y quien llega nuevo sabe qué cargar.

---

## Phase 6: User Story 4 - El entorno local funciona en cualquier sistema (Priority: P2)

**Goal**: un integrante levanta la API y la base en su computador, en Windows, macOS o Linux, en 15 minutos o menos.

**Independent Test**: en una máquina limpia, seguir la documentación y medir el tiempo hasta que la API responde.

### Implementation for User Story 4

- [ ] T023 [US4] Probar `docker compose up --build` en una máquina limpia (o con el volumen borrado) y medir el tiempo hasta que `/health` responde: 15 minutos o menos (RNF-P-1, SC-006)
- [X] T024 [US4] Verificar que la imagen de PostGIS local tiene la misma versión mayor que la de Supabase y corregir `docker-compose.yml` solo si no coincide (supuesto de la spec). **Hecho el 15-11-2026**: PostgreSQL 17 en ambos (17.11 en Supabase). PostGIS difiere en la versión menor: 3.3.7 en Supabase y 3.5 en local; no se cambió `docker-compose.yml`
- [X] T025 [US4] Si algo del entorno local falla, corregir `docker-compose.yml` o el README y anotar el defecto encontrado: el archivo nunca se había probado (spec, historia 4). **Hecho el 15-11-2026** (pull request #11): el servicio `db` no arrancaba porque la `0001` instala PostGIS en el esquema `extensions`, que no estaba en la ruta de búsqueda local; se agregó al `command` del servicio. Defecto anotado en `db/migrations/README.md`

**Checkpoint**: el entorno local sirve como plan de respaldo de la demostración (E5).

---

## Phase 7: Polish & Cross-Cutting Concerns

- [X] T026 [P] Anotar **C-15** en el registro de cambios del PRD §15: la purga (RF-10) y el respaldo (RNF-D-2) salen del MVP de E3, con su causa (constitución VI; research.md D1) — lo redacta D. Soto. **Anotado el 16-11-2026**
- [X] T027 [P] Avisar a C. Figueroa (005) que la posición de quien consulta no puede viajar en la URL, por los registros de Vercel (constitución II; research.md D10). **Resuelto por la 005** (pull request #8, 15-11-2026): la posición viaja en el cuerpo de `POST /ofertas/cercanas` (`specs/005-mapa-lista/research.md`, D1)
- [ ] T028 [P] Avisar a la 003, 004 y 005 las direcciones públicas y el `FOTOS_URL_BASE` de producción (plan de desarrollo §5)
- [ ] T029 Actualizar `specs/006-despliegue-ci/spec.md`: FR-004 con la lectura pública sin listado (P-9), un FR de vuelta atrás y otro de registros sin posición, para que la spec diga lo que el plan resolvió
- [ ] T030 Correr [quickstart.md](quickstart.md) completo y llenar su tabla de registro con lo que de verdad se obtuvo
- [ ] T031 Actualizar `specs/README.md` con la 006 planificada y sus artefactos
- [ ] T032 [US1] Antes de dar por cumplido FR-008, comprobar que Vercel despliega una integración a `main` cuyo autor **no** es el dueño de la cuenta de Vercel; si la bloquea, aplicar una de las salidas de research.md D13 y avisar a D. Soto

---

## Dependencies & Execution Order

### Phase Dependencies

- **Fase 1 (Setup)**: hecha.
- **Fase 2 (Foundational)**: T004 escribe el procedimiento; T005 lo ejecuta. Bloquea la historia 1, porque sin esquema en producción la API no responde.
- **Fase 3 (US1)**: depende de la Fase 2. T007, T008 y T009 son de paneles distintos y van en paralelo; T010 necesita T007 y T009; T011 a T014 necesitan T010.
- **Fase 4 (US2)**: T015 no depende de la Fase 3, pero T017 y T018 sí necesitan producción publicada.
- **Fase 5 (US3)**: T020 y T021 son de paneles y van en cualquier momento; T022 necesita las direcciones de T007 y T008.
- **Fase 6 (US4)**: independiente de todo lo demás; puede correr en paralelo desde el principio.
- **Fase 7 (Polish)**: depende de que las historias estén cerradas. T026 y T027 no dependen de nada y conviene hacerlas ya.

### Dentro de cada historia

- Los paneles antes que las variables, y las variables antes del primer despliegue.
- La medición de RNF-P-3 (T017) necesita al menos tres integraciones reales: no se puede adelantar.
- La vuelta atrás (T018) se prueba **antes** de E3 o no cuenta.

### Parallel Opportunities

- T007, T008 y T009: tres paneles distintos.
- T020 y T021: facturación y cuota.
- T023 a T025 con cualquier otra fase: el entorno local no compite con producción.
- T026, T027 y T028: tres avisos a tres personas.

---

## Parallel Example: User Story 1

```text
En paralelo, tres personas o tres pestañas:
  T007  Proyecto de Vercel de la API
  T008  Proyecto de Vercel de la PWA
  T009  Bucket de R2 y su token

Después, en orden:
  T010  Variables en Vercel  →  T011 /health  →  T012 PWA en el teléfono  →  T013 CORS  →  T014 oferta real
```

---

## Implementation Strategy

### MVP primero (solo la historia 1)

1. Fase 2: base de producción con el esquema aplicado.
2. Fase 3: los dos proyectos publicados y la oferta real de prueba.
3. **PARAR Y VALIDAR**: `quickstart.md` §1 completo.

Con eso la E3 ya tiene software en ejecución, que es lo que evalúa. Las historias 2 y 3 son igual de P1 porque sin ellas `main` se rompe y las credenciales quedan expuestas, pero se pueden solapar con la 1.

### Entrega incremental

1. Fase 2 → base lista.
2. Historia 1 → producción arriba.
3. Historia 2 → `main` protegida, medición y vuelta atrás.
4. Historia 3 → secretos y costos verificados, documentación para el equipo.
5. Historia 4 → entorno local verificado, que además es el plan de respaldo de la demostración.

### Orden de recorte si el 17 se acerca

Se recorta de abajo hacia arriba, y lo recortado se dice en voz alta:

1. **T023 a T025** (entorno local): el equipo ya lo usa a diario; lo que falta es la prueba en máquina limpia.
2. **T021** (cuota de Actions): informativo; la purga no corre en E3.
3. **T018** (vuelta atrás): se documenta igual y se prueba después de E3.
4. **T017** (medición de RNF-P-3): queda como "Por confirmar" en la documentación; no se inventa la cifra.
5. **Nunca** se recorta T011 a T013: sin `/health`, PWA y CORS no hay demostración.

---

## Notes

- [P] = archivos o paneles distintos, sin dependencia pendiente.
- Las tareas de paneles no las puede ejecutar un agente; quedan asignadas a M. Figueroa (PRD §14.3).
- Ninguna cifra de este documento está medida: las mediciones se llenan al correr `quickstart.md` (constitución V).
- Commit por cambio coherente; no se integra con el CI en rojo.
