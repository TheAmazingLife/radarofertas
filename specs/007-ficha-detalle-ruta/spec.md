# Feature Specification: Ficha de detalle y ruta al local

**Feature Branch**: `007-ficha-detalle-ruta`

**Created**: 2026-12-07

**Status**: Implementada el 07-12-2026 y validada en navegador el 09-12-2026; prueba en teléfonos pendiente

**Input**: User description: "Ficha de detalle y ruta al local (RF-7 del PRD). Cualquier persona, sin cuenta, abre una oferta desde el mapa o la lista, ve su detalle y puede abrir la aplicación de navegación con las coordenadas del local."

**Fuentes**: PRD §4.2 (RF-7 Must), §5 (RF-7), §5.1 (RF-7), §7 (RB-1, RB-9), §13.3 (P-2, P-9); `specs/005-mapa-lista/spec.md` (FR-011 y supuesto de que RF-7 queda después de E3); ADR-003 (explorar sin cuenta). Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: se escribió el 07-12-2026, al cierre del proyecto, para dejar documentado el alcance Must que no alcanzó a construirse antes de la entrega final del 10-12-2026 (PRD §14.2; informe de E4). Ese mismo día se planificó e implementó: `plan.md`, `research.md`, `data-model.md`, `contracts/` y `tasks.md`. Las pruebas de integración pasan contra el PostGIS local y el 09-12-2026 se recorrieron los escenarios del `quickstart` en un navegador; la prueba en teléfonos quedó pendiente y se registra en `tasks.md`. Las decisiones marcadas **Por confirmar** no se resuelven aquí.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Abrir la ficha de una oferta (Priority: P1)

Una persona que explora el mapa o la lista toca una oferta y ve su ficha: foto, categoría, descripción o precio, cuánto tiempo lleva publicada y cuánto le queda antes de vencer. La ficha se ve sin cuenta.

**Why this priority**: RF-7 es Must y es el paso previo a la acción útil para el usuario: decidir si va al local. Sin ficha, el mapa y la lista solo muestran datos sueltos.

**Independent Test**: con una oferta aprobada publicada hace 3 h, abrir su ficha desde el mapa y desde la lista y comprobar los datos y los tiempos.

**Acceptance Scenarios**:

1. **Given** una oferta aprobada y vigente, **When** la persona la toca en el mapa o en la lista, **Then** se abre su ficha con foto, categoría, descripción o precio y la advertencia "La disponibilidad no está garantizada" (RF-7; SRS §7.1).
2. **Given** una oferta publicada hace 3 h, **When** se abre su ficha, **Then** muestra "hace 3 h" y "quedan 21 h" (RF-7; P-2 decidida: las 24 h corren desde la creación).
3. **Given** una persona sin cuenta, **When** abre la ficha, **Then** la ve completa (ADR-003).
4. **Given** ofertas pendientes, rechazadas o vencidas, **When** se consulta su ficha, **Then** no se entrega su detalle (RB-9, RB-1).

---

### User Story 2 - Ir al local (Priority: P1)

Desde la ficha, la persona toca "Ir al local" y se abre su aplicación de navegación con las coordenadas de la oferta. Si no tiene una app de navegación, se abre Google Maps en el navegador.

**Why this priority**: es la acción que convierte el hallazgo en una visita al local; sin ella, RF-7 no cumple su propósito.

**Independent Test**: abrir la ficha en un teléfono con y sin app de navegación y comprobar el destino.

**Acceptance Scenarios**:

1. **Given** una ficha abierta, **When** la persona toca "Ir al local", **Then** se abre la aplicación de navegación con la latitud y la longitud de la oferta (RF-7).
2. **Given** un teléfono sin aplicación de navegación, **When** la persona toca "Ir al local", **Then** se abre Google Maps en el navegador con el mismo destino (RF-7 EX-2).

---

### User Story 3 - La oferta deja de estar disponible (Priority: P2)

Si la oferta vence o se oculta mientras la ficha está abierta, la persona ve un aviso claro en vez de datos viejos.

**Why this priority**: evita que alguien camine a un local por una oferta que ya no existe; depende de RF-9 y RF-10, que tampoco están construidos.

**Independent Test**: abrir una ficha, hacer vencer u ocultar la oferta y recargar.

**Acceptance Scenarios**:

1. **Given** una ficha abierta, **When** la oferta vence o se oculta, **Then** al recargar se muestra "Esta oferta ya no está disponible" (RF-7 EX-1).

### Edge Cases

- La foto no carga: se muestra el resto de la ficha sin romper la vista.
- La oferta pertenece a otra persona: la ficha nunca muestra datos de la cuenta que la publicó (RNF-S-1).
- La persona denegó la ubicación: "Ir al local" usa las coordenadas de la oferta, no las del dispositivo (RF-2, RF-7).
- La oferta se abre desde una dirección guardada: se aplica el mismo control de estado y vigencia.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La ficha DEBE verse sin cuenta (ADR-003).
- **FR-002**: La API DEBE entregar el detalle solo de ofertas en estado `aprobada` y no vencidas; para cualquier otra, una respuesta genérica que no revele su existencia (RB-9, RB-1).
- **FR-003**: La ficha DEBE mostrar el tiempo transcurrido desde `created_at` y el tiempo restante hasta `expires_at` (RF-7; P-2).
- **FR-004**: La ficha DEBE mostrar foto, categoría, descripción o precio y la advertencia "La disponibilidad no está garantizada" (RF-7; SRS §7.1).
- **FR-005**: "Ir al local" DEBE abrir la aplicación de navegación con las coordenadas de la oferta (RF-7).
- **FR-006**: Si no hay aplicación de navegación, DEBE abrirse Google Maps en el navegador (RF-7 EX-2).
- **FR-007**: Si la oferta vence o se oculta con la ficha abierta, al recargar DEBE mostrarse "Esta oferta ya no está disponible" (RF-7 EX-1).
- **FR-008**: La ficha NO DEBE mostrar ni registrar datos de la cuenta que publicó (constitución II; RNF-S-1).
- **FR-009**: La foto DEBE servirse por la dirección pública no adivinable que ya usa el mapa (P-9 decidida; `specs/005-mapa-lista/spec.md`, FR-011). Nunca se entrega la dirección de una foto pendiente o rechazada.
- **FR-010**: La ficha DEBE ser accesible desde el mapa y desde la lista, y sus controles DEBEN medir al menos 48 × 48 px CSS, con textos en español de Chile (RNF-U-3).

### Key Entities

- **Oferta publicada**: los datos públicos de una oferta aprobada y vigente: foto, categoría, descripción o precio, ubicación, fecha de publicación y de vencimiento. Nunca incluye datos de la cuenta que la publicó.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100 % de las fichas entregadas corresponde a ofertas aprobadas y vigentes.
- **SC-002**: "hace 3 h" y "quedan 21 h" coinciden con `created_at` y `expires_at` en el 100 % de los casos revisados.
- **SC-003**: "Ir al local" abre el destino correcto en Android y en iPhone, con y sin app de navegación.
- **SC-004**: Ninguna respuesta ni registro de la ficha contiene datos de la cuenta que publicó.

## Assumptions

- Depende de la 005: la ficha se abre desde el mapa y la lista, que ya existen. La 005 dejó RF-7 explícitamente fuera (PRD §14.2).
- Depende de la 003 para tener ofertas aprobadas con foto y de la 004 para que estén aprobadas.
- La ficha es una ruta propia, `/oferta/:id`, enlazada desde el mapa y la lista; el PO la eligió el 07-12-2026 (research D1). No tiene botón de compartir: el PRD no lo pide.
- P-9 (dirección pública de la foto) y P-2 (24 h desde la creación) ya están decididas en el PRD §13.3.
- La dirección de la ficha existe porque es una ruta de React Router, pero no se promociona para compartir. Si se quisiera compartir, hay que revisar la vigencia y el control de estado.
