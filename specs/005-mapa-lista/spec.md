# Feature Specification: Mapa y lista de ofertas

**Feature Branch**: `005-mapa-lista`

**Created**: 2026-11-12

**Status**: Implementada en E3; cierre parcial al 07-12-2026 (quedan T018 y T019)

**Input**: User description: "Mapa y lista (RF-4 y RF-5 del PRD). Cualquier persona, sin cuenta, abre la aplicación y ve las ofertas aprobadas y vigentes cerca suyo en un mapa con marcadores agrupados y en una lista ordenada por cercanía."

**Fuentes**: PRD §5 (RF-4, RF-5), §5.1, §6.1 (RNF-R-1), §7 (RB-1, RB-8, RB-9), §9.6 (CI-1); constitución, principios II y IV. Esta especificación cita los requisitos del PRD y no los reemplaza.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver las ofertas cercanas en el mapa (Priority: P1)

Una persona abre la aplicación, sin cuenta, y ve en el mapa las ofertas aprobadas y vigentes dentro de 5 km. Donde hay varias juntas ve un grupo con su número y lo abre al tocarlo.

**Why this priority**: es la vista principal y el final del flujo que se demuestra en E3: lo publicado y aprobado aparece aquí.

**Independent Test**: con ofertas sembradas en distintos estados, abrir el mapa y comprobar que aparecen solo las aprobadas y vigentes del radio, y que 8 ofertas muy cercanas forman un grupo.

**Acceptance Scenarios**:

1. **Given** una persona sin cuenta, **When** abre la aplicación, **Then** ve el mapa con las ofertas aprobadas y vigentes a 5 km o menos de su posición (RF-4, RB-8, ADR-003).
2. **Given** 8 ofertas aprobadas a menos de 50 m entre sí, **When** el mapa está en zoom 14, **Then** se ve un grupo con el número 8 y, al tocarlo, los 8 pines (RF-4).
3. **Given** ofertas pendientes, rechazadas o con más de 24 h, **When** se consulta el mapa, **Then** ninguna aparece (RB-9, RB-1).
4. **Given** el mapa cargado, **When** la persona lo mueve fuera del radio cargado, **Then** se consultan las ofertas de la zona nueva (RF-4 FA-1).

---

### User Story 2 - Ver la lista ordenada por cercanía (Priority: P1)

La persona cambia a la vista de lista y ve las mismas ofertas como tarjetas, de la más cercana a la más lejana, con la distancia a cada una.

**Why this priority**: es la segunda mitad de la exploración (RF-5) y donde se aplica la ciencia de la ingeniería CI-1.

**Independent Test**: con ofertas a 300 m, 1,2 km y 4,8 km, abrir la lista y comprobar el orden y la distancia mostrada.

**Acceptance Scenarios**:

1. **Given** ofertas a 300 m, 1,2 km y 4,8 km, **When** la persona abre la lista, **Then** aparecen en ese orden y la distancia mostrada difiere 0,5 % o menos de la geodésica de referencia (RF-5).
2. **Given** una tarjeta de la lista, **When** se muestra, **Then** incluye miniatura, categoría, descripción o precio, distancia y tiempo restante (SRS RF-5).

---

### User Story 3 - Explorar sin dar la ubicación (Priority: P2)

Si la persona no da permiso de ubicación, igual puede explorar: el mapa parte en la Plaza de la Independencia y las distancias se calculan desde ahí, indicándolo.

**Why this priority**: la denegación del GPS es un riesgo del registro (R-1); la aplicación no puede quedar inútil sin el permiso.

**Independent Test**: denegar la ubicación y comprobar el centro del mapa y el aviso de la lista.

**Acceptance Scenarios**:

1. **Given** el permiso de ubicación denegado, **When** se abre la aplicación, **Then** el mapa se centra en la Plaza de la Independencia y muestra las ofertas alrededor de ese punto (RF-4).
2. **Given** el permiso denegado, **When** se abre la lista, **Then** las distancias se calculan desde el centro predefinido y se indica esa referencia (RF-5 FA-1).

---

### User Story 4 - Cuando no hay nada que mostrar (Priority: P2)

Si no hay ofertas cerca o el mapa base no carga, la persona entiende qué pasa.

**Why this priority**: el mapa vacío es un riesgo declarado de la validación (R-3); el mensaje evita que parezca una falla.

**Independent Test**: consultar una zona sin ofertas y simular la caída del proveedor del mapa base.

**Acceptance Scenarios**:

1. **Given** ninguna oferta en el radio, **When** se abre el mapa o la lista, **Then** se muestra "No hay ofertas cerca" con una invitación a publicar (RF-4 EX-1).
2. **Given** una falla del proveedor del mapa base, **When** ocurre, **Then** se usa el proveedor alternativo (RF-4 EX-2, R-6).

### Edge Cases

- Una oferta vence mientras el mapa está abierto: desaparece en la siguiente consulta.
- Más ofertas de las esperadas en el radio (pico de 150, PRD §2.3): el mapa sigue siendo usable gracias a la agrupación.
- Posición del dispositivo fuera del Gran Concepción: se muestra el mapa en esa posición, probablemente vacío, con el mensaje de "No hay ofertas cerca".

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El mapa y la lista DEBEN verse sin cuenta (ADR-003).
- **FR-002**: Las consultas públicas DEBEN devolver solo ofertas en estado `aprobada` y no vencidas (RB-9, RB-1; constitución IV).
- **FR-003**: La consulta inicial DEBE cubrir un radio de 5 km desde la posición de la persona o, sin ella, desde el centro predefinido (RB-8).
- **FR-004**: El mapa DEBE agrupar los marcadores cercanos en un grupo numerado que se abre al tocarlo (RF-4).
- **FR-005**: Al mover el mapa fuera del radio cargado, DEBEN consultarse las ofertas de la zona nueva (RF-4 FA-1).
- **FR-006**: La lista DEBE ordenar las ofertas de menor a mayor distancia y mostrar la distancia en metros o kilómetros (RF-5).
- **FR-007**: La distancia mostrada DEBE diferir 0,5 % o menos de la distancia geodésica de referencia (RF-5, CI-1). La distancia que muestra la lista se calcula en el cliente con la fórmula de Haversine y se valida contra la distancia geodésica que entrega la base de datos (P-40, decidida el 12-11-2026).
- **FR-008**: La posición de la persona NO DEBE guardarse en la base de datos ni en los registros de operación, ni viajar en la dirección de la solicitud (constitución II; P-37).
- **FR-009**: Sin ofertas en el radio, el sistema DEBE mostrar "No hay ofertas cerca" con una invitación a publicar (RF-4 EX-1).
- **FR-010**: Si falla el proveedor del mapa base, el sistema DEBE usar el proveedor alternativo (RF-4 EX-2).
- **FR-011**: Cada oferta DEBE mostrar su foto. Para E3 las fotos se sirven por una dirección pública con un nombre que no se puede adivinar (P-9, decidida el 12-11-2026). Las consultas públicas nunca entregan la dirección de una foto pendiente o rechazada.
- **FR-012**: Una oferta aprobada DEBE verse en el mapa de otro teléfono en 5 s o menos desde su aprobación (RF-3), contados desde que la persona recarga: el mapa se actualiza al volver a la aplicación y con un botón de recarga manual. Las respuestas con ofertas NO DEBEN pasar por una caché de borde (P-36, decidida el 12-11-2026).
- **FR-013**: Las respuestas con ofertas DEBEN seguir el formato GeoJSON (RNF-C-2).
- **FR-014**: El mapa DEBE mostrar la atribución que exige la licencia de los datos del mapa base (PRD §11).

### Key Entities

- **Oferta publicada**: los datos públicos de una oferta aprobada y vigente: foto, categoría, descripción o precio, ubicación, fecha de publicación y de vencimiento. Nunca incluye datos de la cuenta que la publicó.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100 % de las ofertas mostradas está aprobado y vigente.
- **SC-002**: Una persona a 1 km de una oferta la ve en el mapa y en la lista en menos de 2 s (PRD §3.2, prueba de aceptación 2).
- **SC-003**: Las consultas de un radio de 5 km responden en 400 ms o menos (p95) con 10 usuarios concurrentes sobre 150 ofertas (RNF-R-1).
- **SC-004**: Con 200 marcadores agrupados el mapa se mantiene en 30 FPS o más, el umbral de la PoC (PRD §9.5).
- **SC-005**: La distancia mostrada difiere 0,5 % o menos de la geodésica de referencia (CI-1).
- **SC-006**: Ningún registro de operación contiene la posición de quien consulta.

## Assumptions

- No depende de 001. Necesita ofertas aprobadas: mientras 003 y 004 no estén listas se prueba con ofertas sintéticas sembradas alrededor del Campus Concepción (PRD §8.5).
- **Quedan para después de E3** (PRD §14.2): la ficha de detalle y la ruta al local (RF-7), los filtros (RF-6) y la búsqueda (RF-12). Tocar un pin o una tarjeta no abre todavía la ficha.
- El índice espacial es una decisión provisional; se mide con y sin él (CI-1), después de E3.
- Los controles miden al menos 48 × 48 px y los textos van en español de Chile (RNF-U-3).
- El límite de 60 consultas por minuto por IP para el mapa sin cuenta lo adoptó ADR-003 (P-15, PRD §13.3), pero se construye después de E3 y no aquí.
