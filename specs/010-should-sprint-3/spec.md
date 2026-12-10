# Feature Specification: Filtros, confirmaciones y búsqueda

**Feature Branch**: `010-should-sprint-3`

**Created**: 2026-12-07

**Status**: Historia 2 (RF-8) planificada e implementada en la rama `010-confirmaciones` e integrada a `main` el 09-12-2026 (PR #38) y publicada en producción con el segundo release (PR #45, 09-12-2026). Historias 1 (RF-6) y 3 (RF-12) fuera de este plan: las construyó en el cliente el rediseño de ADR-010, integrado a `main` el 09-12-2026 (PR #42, merge `4409c82`), y publicadas con el mismo release

**Input**: User description: "Filtros por categoría y radio (RF-6), confirmación 'Sigue disponible' (RF-8) y búsqueda por texto (RF-12) del PRD. Son los requisitos Should que el SRS Anexo D asignaba al sprint 3, después de E3."

**Fuentes**: PRD §4.3 (fuera del MVP, prioridad Should, sprint 3), §5 (RF-6, RF-8, RF-12), §7 (RB-8), §8.2 (relación `confirma`), §13.3; ADR-003 (la cuenta se pide para confirmar). Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: se escribe el 07-12-2026, al cierre del proyecto, para dejar documentado el alcance Should que no alcanzó a construirse antes de la entrega final del 10-12-2026 (PRD §4.3; informe de E4). El 09-12-2026 se generan `plan.md` y `tasks.md` **solo para la Historia 2** (RF-8, "Sigue disponible"); los supuestos que eso exigió están en [Clarifications](#clarifications) y en [research.md](research.md).

**Alcance del plan**: la Historia 1 (RF-6, filtros) y la Historia 3 (RF-12, búsqueda) las construyó en el cliente el rediseño visual de ADR-010, integrado a `main` el 09-12-2026 (PR #42). Quedan fuera de `plan.md` y `tasks.md`; sus escenarios y requisitos (FR-001, FR-002, FR-006 a FR-009) se mantienen aquí como referencia. El estado de cada historia está en su sección.

## Clarifications

### Session 2026-12-09

Supuestos para la Historia 2, tomados al planificar sin consulta al equipo. Ninguno contradice el PRD; cualquiera se puede revisar sin cambiar el esquema. Detalle y razones en [research.md](research.md).

- Q: ¿Qué responde un voto repetido? → A: 409 "Ya confirmaste esta oferta.", igual que el reporte duplicado de la 008 (008 research D2). El contador no cambia.
- Q: ¿Qué pasa si la oferta vence, se oculta o deja de estar aprobada justo al confirmar? → A: el voto se rechaza con 404 "Esta oferta ya no está disponible.", el mismo texto de la ficha (007 D4). El caso borde queda resuelto así.
- Q: ¿Puede quien publicó confirmar su propia oferta? → A: no, 403, igual que el autorreporte (008 research D4). El PRD no lo dice; es un supuesto.
- Q: ¿Puede confirmar una cuenta suspendida? → A: sí. La suspensión es de la capacidad de publicar (RF-13), como en el reporte (008 research D2).
- Q: ¿Cómo se presenta el contador? → A: en la ficha, con un botón "Sigue disponible" y el texto "N personas dicen que sigue disponible"; la advertencia "La disponibilidad no está garantizada" no se toca (FR-010). No se agrega al mapa ni a la lista.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Filtrar por categoría y radio (Priority: P3)

Una persona que explora el mapa o la lista acota las ofertas por categoría y por radio: 1, 3, 5 o 10 km.

**Estado (09-12-2026)**: construida en el cliente con el rediseño de ADR-010 e integrada a `main` (PR #42); en producción desde el segundo release (PR #45, 09-12-2026), sin recorrido con sesión ni en teléfonos. En producción, `POST /ofertas/cercanas` con `radio_km` 3 respondió 200 (006 quickstart, registro). El radio viaja a la API en la consulta existente (`radio_km`, solo 1, 3, 5 o 10); la categoría se filtra en el cliente sobre lo que la API devolvió, así que solo filtra lo que ya llegó dentro del radio (`apps/web/src/mapa/filtros.ts`; ADR-010, "Consecuencias"). En `sessionStorage` se guardan solo el radio y la categoría, nunca la posición (PR #42). Las pruebas de `filtros.test.ts` cubren la categoría y la lectura de los filtros guardados; el PR #42 informa Vitest 258 de 258. **Pendiente**: la prueba del hook `useOfertasCercanas`, que lleva el radio a la API, porque el proyecto no tiene jsdom.

**Why this priority**: RF-6 es Should. Mejora la exploración cuando hay muchas ofertas, pero el MVP funciona sin él.

**Independent Test**: con ofertas a distintas distancias y categorías, aplicar un radio de 1 km y una categoría y comprobar que solo quedan las que cumplen.

**Acceptance Scenarios**:

1. **Given** ofertas a 800 m y a 2 km, **When** se elige un radio de 1 km, **Then** la de 2 km no aparece (RF-6).
2. **Given** ofertas de dos categorías, **When** se elige una, **Then** solo se muestran las de esa categoría (RF-6).
3. **Given** un filtro aplicado, **When** se combina con otro, **Then** se aplican ambos (RF-6).

---

### User Story 2 - Confirmar que una oferta sigue disponible (Priority: P3)

Un usuario con cuenta toca "Sigue disponible" en una oferta y el contador sube en uno. Una misma cuenta no puede confirmar dos veces la misma oferta.

**Why this priority**: RF-8 es Should. Da señal de vigencia, pero el MVP ya controla la caducidad con las 24 h.

**Independent Test**: confirmar una oferta con dos cuentas y comprobar el contador y el rechazo del voto repetido.

**Acceptance Scenarios**:

1. **Given** una oferta aprobada y vigente, **When** un usuario con cuenta la confirma, **Then** el contador sube en 1 (RF-8).
2. **Given** un usuario que ya confirmó una oferta, **When** vuelve a confirmarla, **Then** el segundo voto se rechaza y no altera el contador (RF-8).
3. **Given** una persona sin cuenta, **When** intenta confirmar, **Then** se le pide iniciar sesión (ADR-003).

---

### User Story 3 - Buscar por texto (Priority: P3)

Una persona escribe "leche" y ve solo las ofertas que tienen "leche" en la descripción, ordenadas por distancia, eventualmente combinadas con los filtros.

**Estado (09-12-2026)**: construida en el cliente con el rediseño de ADR-010 e integrada a `main` (PR #42); en producción desde el segundo release (PR #45, 09-12-2026). Busca en la descripción sin distinguir mayúsculas ni tildes y conserva el orden por distancia con que llega la lista; se combina con la categoría (`apps/web/src/mapa/filtros.ts` y sus pruebas). Filtra solo las ofertas que ya llegaron dentro del radio. El texto buscado no sale del navegador.

**Why this priority**: RF-12 es Should. Es útil con muchas ofertas, pero no es necesario para demostrar el flujo principal.

**Independent Test**: sembrar ofertas con y sin la palabra buscada y comprobar el resultado y el orden.

**Acceptance Scenarios**:

1. **Given** ofertas con y sin "leche" en la descripción, **When** se busca "leche", **Then** solo aparecen las que la contienen (RF-12).
2. **Given** resultados de una búsqueda, **When** se muestran, **Then** están ordenados por distancia (RF-12).
3. **Given** una búsqueda y un filtro de categoría, **When** se aplican juntos, **Then** se respetan ambos (RF-12).

### Edge Cases

- La búsqueda no distingue mayúsculas ni tildes: se decide en el plan; el PRD no lo especifica.
- Una búsqueda sin resultados muestra el mismo estado vacío que el mapa (RF-4 EX-1).
- El contador de confirmaciones no debe usarse para prometer disponibilidad: la advertencia "La disponibilidad no está garantizada" sigue visible (SRS §7.1).
- Confirmar una oferta que vence en ese momento: el voto se rechaza con 404 (decidido en el plan, research D3).
- Una oferta oculta por reportes no aparece ni en filtros ni en búsqueda (RB-9).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El mapa y la lista DEBEN permitir filtrar por categoría y por radio de 1, 3, 5 o 10 km (RF-6; RB-8).
- **FR-002**: Los filtros DEBEN poder combinarse entre sí (RF-6).
- **FR-003**: Confirmar una oferta DEBE exigir una cuenta con sesión activa (RF-8; ADR-003).
- **FR-004**: Una cuenta NO DEBE poder confirmar dos veces la misma oferta; la PK compuesta lo impide (RF-8; PRD §8.2).
- **FR-005**: Cada confirmación DEBE sumar 1 al contador de la oferta (RF-8).
- **FR-006**: La búsqueda DEBE filtrar por texto en la descripción y devolver los resultados ordenados por distancia (RF-12).
- **FR-007**: La búsqueda DEBE poder combinarse con los filtros de RF-6 (RF-12).
- **FR-008**: Los filtros y la búsqueda NO DEBEN devolver ofertas pendientes, rechazadas, ocultas o vencidas (RB-9, RB-1).
- **FR-009**: La búsqueda y los filtros NO DEBEN registrar el texto buscado ni la posición de quien consulta (constitución II).
- **FR-010**: La confirmación NO DEBE mostrarse como garantía de disponibilidad; la advertencia del SRS §7.1 sigue vigente.

### Key Entities

- **Confirmación**: una fila por cuenta y oferta, con la fecha. La PK compuesta impide duplicados.
- **Filtro**: categoría y radio elegidos por quien consulta; no se persiste.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Con un radio de 1 km, el 100 % de las ofertas más lejanas queda excluido (RF-6).
- **SC-002**: Un segundo voto de la misma cuenta se rechaza en el 100 % de los casos y el contador no cambia.
- **SC-003**: Buscar "leche" devuelve solo las ofertas que la contienen, ordenadas por distancia (RF-12).
- **SC-004**: Filtros y búsqueda respetan el estado y la vigencia en el 100 % de las consultas.
- **SC-005**: Ninguna consulta de búsqueda o filtro persiste el texto buscado ni la posición.

## Assumptions

- Depende de la 005 (mapa, lista y consultas) y de la 001 (cuenta para confirmar).
- La relación `confirma` ya está en el esquema de la migración `0001`; no hace falta una migración nueva para RF-8, salvo que el plan decida otra cosa.
- La búsqueda (RF-12) no usa la base: el rediseño de ADR-010 la hace en el cliente, por subcadena sin tildes ni mayúsculas, sobre las ofertas ya cargadas (PR #42). Si la API llega a paginar, habrá que llevarla al servidor (ADR-010, "Consecuencias"). La presentación del contador de confirmaciones quedó decidida en el plan (research D5).
- Supuestos de la Historia 2 (09-12-2026, ver Clarifications): voto repetido 409; oferta no disponible 404; autoconfirmación 403; una cuenta suspendida sí confirma; el contador se ve solo en la ficha.
- La distinción visual de ofertas muy confirmadas es un Could del PRD §4.3 y no forma parte de esta especificación.
