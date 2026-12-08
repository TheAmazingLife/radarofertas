# Feature Specification: Cola de aprobación

**Feature Branch**: `004-cola-aprobacion`

**Created**: 2026-11-12

**Status**: Implementada en E3; cierre parcial al 07-12-2026 (quedan T014 y T017; T001 y T002 son de entorno)

**Input**: User description: "Cola de aprobación (RF-15 del PRD). Un usuario con rol moderador ve las ofertas pendientes ordenadas por antigüedad y las aprueba o rechaza; recién aprobada, la oferta aparece en el mapa. Alcance mínimo para E3 (PRD §14.2)."

**Fuentes**: PRD §5 (RF-15), §5.1, §7 (RB-9, RB-10), §8.2 (relación `aprueba`), §9.3, §12 (R-15, R-4). Esta especificación cita los requisitos del PRD y no los reemplaza.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Revisar la cola y aprobar (Priority: P1)

Un moderador abre la cola, ve las ofertas pendientes de la más antigua a la más nueva, con su foto, descripción, categoría y ubicación, y aprueba la que corresponde.

**Why this priority**: sin aprobación ninguna oferta llega al mapa; es el paso que cierra el flujo principal de E3.

**Independent Test**: con dos ofertas pendientes de prueba, abrir la cola como moderador, aprobar una y comprobar que pasa a `aprobada` con quién y cuándo, y que ya la devuelven las consultas públicas.

**Acceptance Scenarios**:

1. **Given** varias ofertas pendientes, **When** el moderador abre la cola, **Then** las ve ordenadas por antigüedad, la más antigua primero (RF-15).
2. **Given** una oferta pendiente, **When** el moderador la aprueba, **Then** pasa a `aprobada` y se registra qué moderador la revisó y cuándo (RF-15).
3. **Given** una oferta recién aprobada, **When** otra persona consulta el mapa, **Then** la oferta aparece en 5 s o menos desde la aprobación (RF-3).
4. **Given** la cola sin ofertas pendientes, **When** el moderador la abre, **Then** ve un mensaje que lo indica.

---

### User Story 2 - Rechazar una oferta (Priority: P1)

El moderador rechaza las ofertas que no deben publicarse: fotos con rostros o patentes, spam evidente, medicamentos con receta.

**Why this priority**: es la razón de ser de la aprobación previa (trade-off T3 del PRD): que no lleguen al mapa datos de terceros ni spam.

**Independent Test**: rechazar una oferta pendiente y comprobar que nunca aparece en el mapa ni en la lista.

**Acceptance Scenarios**:

1. **Given** una oferta pendiente cuya foto muestra un rostro o una patente, **When** el moderador la rechaza, **Then** pasa a `rechazada`, se registra quién y cuándo, y ninguna consulta pública la devuelve (RF-15; R-4).
2. **Given** una oferta ya aprobada o rechazada, **When** alguien intenta revisarla otra vez, **Then** la acción se rechaza y la oferta conserva su estado.

---

### User Story 3 - Solo los moderadores revisan (Priority: P1)

La cola y las acciones de aprobar y rechazar están reservadas al rol `moderador`.

**Why this priority**: sin esta restricción cualquier cuenta podría aprobar sus propias ofertas y la aprobación previa no serviría.

**Independent Test**: intentar ver la cola y aprobar sin sesión y con una cuenta de rol `usuario`.

**Acceptance Scenarios**:

1. **Given** una persona sin sesión o con rol `usuario`, **When** intenta ver la cola o revisar una oferta, **Then** se rechaza (RB-9; depende de 001).
2. **Given** una persona con rol `usuario`, **When** usa la aplicación, **Then** no ve el acceso a la cola.

### Edge Cases

- Dos moderadores revisan la misma oferta a la vez: gana la primera decisión y la segunda recibe un aviso.
- Una oferta que vence mientras espera en la cola: deja de mostrarse en ella.
- Un moderador revisa una oferta publicada por él mismo: el PRD no lo prohíbe; se permite y queda registrado quién aprobó.
- Una cuenta de moderador que pasa a `suspendido`: deja de poder revisar.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Solo una cuenta con rol `moderador` y estado `activo` DEBE poder ver la cola y revisar ofertas (RB-9; depende de 001).
- **FR-002**: La cola DEBE mostrar las ofertas en estado `pendiente` y no vencidas, ordenadas por antigüedad (RF-15).
- **FR-003**: Cada oferta de la cola DEBE mostrar su foto, descripción, categoría, ubicación y hace cuánto se publicó, que es lo necesario para decidir.
- **FR-004**: El moderador DEBE poder aprobar una oferta pendiente; la oferta pasa a `aprobada` (RF-15).
- **FR-005**: El moderador DEBE poder rechazar una oferta pendiente; la oferta pasa a `rechazada` y ninguna consulta pública la devuelve (RF-15).
- **FR-006**: Cada revisión DEBE registrar qué moderador la hizo y cuándo (RF-15; PRD §8.2).
- **FR-007**: Una oferta ya revisada NO DEBE poder revisarse de nuevo.
- **FR-008**: La cola NO DEBE mostrar el correo ni otro dato de la cuenta que publicó; el moderador decide por el contenido.
- **FR-009**: La interfaz DEBE recordar al moderador los criterios de rechazo: rostros o patentes en la foto (R-4), spam evidente (R-2) y medicamentos con receta (RB-10).
- **FR-010**: El rechazo NO registra un motivo ni se informa a quien publicó, y no suma advertencia a su cuenta (P-33, ampliada el 07-12-2026; PRD §13.5).
- **FR-011**: Los moderadores son integrantes del equipo, por turnos, durante E3 y el piloto (P-1, decidida el 12-11-2026). El actor se llama "Moderador". El calendario de turnos lo fija el equipo y no es parte del sistema.

### Key Entities

- **Oferta**: cambia de `pendiente` a `aprobada` o `rechazada`; guarda quién la revisó y cuándo (PRD §8.1 y §8.2).
- **Usuario con rol moderador**: la cuenta que revisa (PRD §8.1).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100 % de las ofertas que aparecen en el mapa y en la lista fue aprobado por un moderador.
- **SC-002**: Una oferta aprobada se ve en el mapa de otro teléfono en 5 s o menos desde la aprobación (RF-3). El método de medición está pendiente (P-23).
- **SC-003**: El 100 % de los intentos de revisar hechos sin el rol `moderador` se rechaza.
- **SC-004**: El 100 % de las ofertas revisadas tiene registrado quién la revisó y cuándo.
- **SC-005**: La espera entre la publicación y la revisión se puede calcular con los datos guardados, para vigilar el disparador de R-15 (mediana de espera de 15 min, valor propuesto en el PRD).

## Assumptions

- Depende de 001 (rol y estado de la cuenta) y necesita ofertas pendientes, que crea 003. Mientras tanto se prueba con ofertas sembradas en la base de datos.
- El rol `moderador` se asigna directamente en la base de datos (ver 001); no hay pantalla de administración.
- **Fuera de alcance para E3**: avisar al moderador que hay ofertas pendientes (P-32). El moderador abre la cola por su cuenta; para la demostración basta.
- Qué pasa con las ofertas rechazadas y su foto hasta la purga es la pregunta P-3, cerrada el 07-12-2026: se borran a las 24 h como las demás (PRD §13.5).
- El rechazo del moderador no suma advertencia a quien publicó (P-33; PRD §13.5).
- Como `revisado_por` se borra junto con la oferta a las 24 h, no queda registro de auditoría permanente de las revisiones (P-42).
