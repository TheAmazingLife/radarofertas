---
description: "Lista de tareas de la especificación 007 — Ficha de detalle y ruta al local"
---

# Tasks: Ficha de detalle y ruta al local

**Input**: Design documents from `/specs/007-ficha-detalle-ruta/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se escriben pruebas para el endpoint y para los módulos puros (tiempo, enlace y cliente), como en las especificaciones 003 y 005. La pantalla se valida a mano con el [quickstart](quickstart.md): el proyecto no tiene entorno de pruebas de componentes.

**Organization**: las tareas se agrupan por historia de usuario. La historia 2 y la 3 se montan sobre la pantalla de la historia 1, que es la que entrega el detalle.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md a la que pertenece la tarea
- Cada tarea indica el archivo exacto donde se trabaja

## Path Conventions

- API: `apps/api/app/` y `apps/api/tests/`
- PWA: `apps/web/src/`

---

## Phase 1: Setup

**Purpose**: confirmar que el entorno local sirve para validar la funcionalidad.

- [ ] T001 Comprobar que `docker compose up db` responde, que la API levanta en `http://localhost:8000/health` y que la PWA levanta en `http://localhost:5173`, según `AGENTS.md`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: endpoint, cliente, formato y enlace que las tres historias comparten.

**⚠️ CRITICAL**: ninguna historia se puede validar sin estas tareas.

- [x] T002 [P] Añadir en `apps/api/tests/test_consultas.py` las pruebas del detalle: 200 con oferta `aprobada` y vigente; 404 con el mismo texto para `pendiente`, `rechazada`, vencida, id inexistente e id con formato inválido; `Cache-Control: no-store`; y que la respuesta no traiga `user_id`, correo ni `imagen_key`. El estado `oculta` no se prueba porque todavía no existe en el esquema (lo agrega la 008); la condición `estado = 'aprobada'` ya lo excluirá
- [x] T003 Implementar `GET /ofertas/{id}` en `apps/api/app/routers/consultas.py`: modelo `DetalleOferta` con `id`, `descripcion`, `categoria`, `foto_url`, `created_at`, `expires_at`, `lat` y `lon`; consulta por clave primaria con `estado = 'aprobada' and expires_at > now()`; 404 genérico con "Esta oferta ya no está disponible."; 503 si la base falla
- [x] T004 [P] Añadir `formatearTiempoTranscurrido(createdAt, ahora)` en `apps/web/src/mapa/formato.ts` —"hace un momento" bajo 1 min, "hace N min" bajo 1 h, "hace N h" desde ahí— con sus casos en `apps/web/src/mapa/formato.test.ts`
- [x] T005 [P] Crear `apps/web/src/ficha/api.ts` con el tipo `OfertaDetalle` y `obtenerOferta(id)`, que distingue 404 ("Esta oferta ya no está disponible"), 503 y fallo de red; cubrirlo en `apps/web/src/ficha/api.test.ts`
- [x] T006 [P] Crear `apps/web/src/ficha/enlace.ts` con `enlaceNavegacion(lat, lon)`, que devuelve `https://www.google.com/maps/dir/?api=1&destination={lat},{lon}`, y sus casos en `apps/web/src/ficha/enlace.test.ts` (coordenadas negativas y decimales)

**Checkpoint**: el endpoint responde y los módulos puros tienen pruebas en verde. *(En este entorno no había base local: las pruebas de integración del endpoint quedaron omitidas; ver T015.)*

---

## Phase 3: User Story 1 - Abrir la ficha de una oferta (Priority: P1) 🎯 MVP

**Goal**: cualquier persona, sin cuenta, abre una oferta desde el mapa o la lista y ve foto, categoría, descripción, tiempos y la advertencia de disponibilidad.

**Independent Test**: con una oferta aprobada y vigente, abrir `/oferta/{id}` y comprobar los datos; abrirla también desde el mapa y desde la lista.

### Implementation for User Story 1

- [x] T007 [US1] Crear `apps/web/src/ficha/Ficha.tsx`: leer el `id` de la ruta, llamar a `obtenerOferta`, y mostrar foto, categoría, descripción, "hace X", "quedan Y" y "La disponibilidad no está garantizada"; estados de carga, error con reintento y oferta no disponible
- [x] T008 [US1] Registrar la ruta `/oferta/:id` en `apps/web/src/App.tsx`, una línea, como pide el plan de desarrollo §4
- [x] T009 [US1] Enlazar la tarjeta del mapa a la ficha en `apps/web/src/mapa/TarjetaOferta.tsx`, sin romper el botón de cerrar ni el arrastre del mapa
- [x] T010 [US1] Envolver cada oferta de `apps/web/src/lista/Lista.tsx` en un enlace a `/oferta/{id}`, manteniendo el diseño de la tarjeta y el área táctil de 48 × 48 px

**Checkpoint**: la ficha se abre desde las tres vías y muestra solo ofertas aprobadas y vigentes. *(Implementado; falta la comprobación manual con datos reales.)*

---

## Phase 4: User Story 2 - Ir al local (Priority: P1)

**Goal**: desde la ficha, un botón abre Google Maps con las coordenadas de la oferta, en la aplicación o en el navegador.

**Independent Test**: abrir la ficha en un teléfono con y sin Google Maps y comprobar el destino.

### Implementation for User Story 2

- [x] T011 [US2] Añadir el botón "Ir al local" en `apps/web/src/ficha/Ficha.tsx` con `enlaceNavegacion`, como enlace normal, sin bloquear cuando la oferta está vencida
- [ ] T012 [US2] Verificar el destino en Android, iPhone y escritorio, y anotar los resultados reales en el escenario 7 y 8 de `specs/007-ficha-detalle-ruta/quickstart.md`

**Checkpoint**: "Ir al local" abre el destino correcto en las tres plataformas. *(No verificado: no había teléfonos disponibles.)*

---

## Phase 5: User Story 3 - La oferta deja de estar disponible (Priority: P2)

**Goal**: si la oferta vence o se oculta con la ficha abierta, la persona ve un aviso claro y no datos viejos.

**Independent Test**: abrir una ficha, vencer u ocultar la oferta y volver a la pestaña.

### Implementation for User Story 3

- [x] T013 [P] [US3] Crear `apps/web/src/ficha/estado.ts` con `haVencido(expiresAt, ahora)` y sus casos en `apps/web/src/ficha/estado.test.ts`
- [x] T014 [US3] Volver a consultar al recuperar visibilidad y mostrar "Esta oferta ya no está disponible" cuando el endpoint responde 404 o cuando `haVencido` es verdadero, en `apps/web/src/ficha/Ficha.tsx`

**Checkpoint**: una oferta vencida u oculta deja de mostrarse al recargar o al volver a la pestaña. *(Implementado; falta la comprobación manual.)*

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: verificación final y cierre documental.

- [x] T015 Ejecutar `python -m pytest` y `python -m flake8` en `apps/api`, y `npm run lint`, `npm run typecheck`, `npm test` y `npm run build` en `apps/web`; corregir lo que falle. Resultado del 07-12-2026: Flake8 limpio; Pytest 59 aprobadas y 99 omitidas (sin base local, las de integración se omiten); ESLint, TypeScript, Vitest (142 pruebas) y el build, en verde
- [ ] T016 Recorrer los diez escenarios de `specs/007-ficha-detalle-ruta/quickstart.md` en local y anotar solo los resultados observados
- [x] T017 Actualizar el estado de `specs/007-ficha-detalle-ruta/spec.md` y la tabla de `specs/README.md`; avisar a D. Soto para reflejar en el PRD §14.4 y §15 que RF-7 quedó construido *(la actualización de documentos está hecha; el aviso al PO queda pendiente)*

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Fase 1)**: sin dependencias.
- **Foundational (Fase 2)**: depende de T001 y bloquea las tres historias.
- **User Stories (Fases 3 a 5)**: dependen de la Fase 2. La historia 2 y la 3 se montan sobre la pantalla de la historia 1, así que en la práctica van después de T007.
- **Polish (Fase 6)**: depende de las historias que se quieran entregar.

### User Story Dependencies

- **US1 (P1)**: única que se puede cerrar sola; entrega la ficha completa.
- **US2 (P1)**: necesita la pantalla de US1 (T007) para colocar el botón, pero el enlace (T006) es independiente.
- **US3 (P2)**: necesita la pantalla de US1 y el endpoint de la Fase 2.

### Within Each User Story

- Las pruebas y los módulos puros van antes de la pantalla.
- El endpoint antes que la pantalla que lo consume.
- La pantalla antes de los enlaces desde el mapa y la lista.

### Parallel Opportunities

- T002, T004, T005 y T006 tocan archivos distintos y pueden ir en paralelo.
- T009 y T010 tocan archivos distintos y pueden ir en paralelo después de T008.
- T013 es independiente de la pantalla y puede ir en paralelo con T011.

---

## Parallel Example: Fase 2

```bash
# Pruebas del endpoint, formato, cliente y enlace, en archivos distintos:
Task: "Pruebas del detalle en apps/api/tests/test_consultas.py"
Task: "formatearTiempoTranscurrido en apps/web/src/mapa/formato.ts"
Task: "Cliente obtenerOferta en apps/web/src/ficha/api.ts"
Task: "enlaceNavegacion en apps/web/src/ficha/enlace.ts"
```

---

## Implementation Strategy

### MVP First (User Story 1)

1. Completar Fase 1 y Fase 2.
2. Completar Fase 3: la ficha se abre desde el mapa y la lista.
3. **Parar y validar** con el quickstart.
4. La historia 2 (ir al local) es el complemento inmediato: sin ella RF-7 no cumple su propósito, pero la ficha ya es útil.

### Incremental Delivery

1. Fase 2 → endpoint y módulos con pruebas.
2. US1 → ficha visible.
3. US2 → botón "Ir al local".
4. US3 → aviso de oferta no disponible.
5. Fase 6 → verificación y cierre.

---

## Resultado al 07-12-2026

Se implementaron 14 de las 17 tareas. Las tres abiertas son verificaciones que necesitan la base local o teléfonos reales:

- **T001**: este entorno de trabajo no tiene Docker ni una base PostgreSQL local; no se pudo comprobar `docker compose up db`. La PWA se verificó con Vitest y el build, y la API con Flake8 y las pruebas que no tocan la base.
- **T012**: no había un Android ni un iPhone disponibles para probar "Ir al local". El enlace se cubrió con pruebas unitarias, no en un dispositivo.
- **T016**: los escenarios del quickstart que dependen de una oferta sembrada o de un teléfono no se recorrieron.

Las pruebas de integración del endpoint (`test_detalle_*` y las de la 005) quedaron **omitidas** en local por falta de base; corren en el CI, donde hay un PostGIS temporal. No se marcaron como aprobadas.

## Notes

- No se toca el esquema ni se agregan dependencias.
- Los cambios en `consultas.py`, `TarjetaOferta.tsx` y `Lista.tsx` son aditivos sobre archivos de la 005.
- El 404 genérico del detalle cambió el `GET /ofertas/cercanas` de la 005: antes respondía 405 y ahora 404, porque el camino cae en `/ofertas/{id}` (research D2). La posición de la URL se sigue ignorando.
- No se marca una tarea como hecha sin evidencia: los resultados de las validaciones se anotan tal como se observan (constitución V).
