# Feature Specification: Publicar una oferta

**Feature Branch**: `003-publicar-oferta`

**Created**: 2026-11-12

**Status**: Implementada en E3; cierre parcial al 07-12-2026 (quedan T024 y T025)

**Input**: User description: "Publicar oferta (RF-3 del PRD). Con la foto y el pin listos (002) y la sesión abierta (001), quien publica elige la categoría, escribe la descripción o el precio y publica. La oferta nace pendiente y espera la aprobación de un moderador (004)."

**Fuentes**: PRD §5 (RF-3), §5.1, §7 (RB-1, RB-3, RB-4, RB-9), §8.1 (`OFERTA`, `CATEGORIA`, `EVENTO_EMISOR`), §9.3. Esta especificación cita los requisitos del PRD y no los reemplaza.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Publicar la rebaja (Priority: P1)

Con la foto y la ubicación confirmadas, quien publica elige una categoría, escribe la descripción o el precio, presiona "Publicar" y ve que su oferta quedó en revisión.

**Why this priority**: es el paso central del flujo principal que se demuestra en E3.

**Independent Test**: con una sesión abierta, una foto y un pin válidos, publicar y comprobar que la oferta queda `pendiente`, asociada a la cuenta, con su foto guardada.

**Acceptance Scenarios**:

1. **Given** foto y pin válidos y sesión activa, **When** la persona elige una categoría, escribe "Protector solar 2x1" y publica, **Then** la oferta se crea en estado `pendiente` y se le muestra "Tu oferta está en revisión" (RF-3; PRD §9.3).
2. **Given** una oferta recién publicada, **When** otra persona consulta el mapa o la lista, **Then** la oferta no aparece mientras no esté aprobada (RB-9).
3. **Given** una publicación aceptada, **When** se registra, **Then** queda anotado el evento de publicación de esa cuenta, sin su contenido (PRD §8.1, `EVENTO_EMISOR`).

---

### User Story 2 - Corregir antes de publicar (Priority: P1)

Si falta algo o algo está mal, quien publica se entera de qué es y puede corregirlo sin perder lo que ya hizo.

**Why this priority**: sin estos mensajes una publicación fallida obliga a empezar de nuevo frente a la góndola.

**Independent Test**: intentar publicar con cada dato faltante o inválido y comprobar el mensaje y que la foto y el pin se conservan.

**Acceptance Scenarios**:

1. **Given** la descripción vacía o sin categoría elegida, **When** presiona "Publicar", **Then** se indica el campo que falta y no se envía nada (RF-3 EX-1).
2. **Given** una descripción de más de 140 caracteres, **When** intenta publicar, **Then** se le indica el límite (RF-3).
3. **Given** un pin fuera del área de servicio, **When** publica, **Then** se rechaza con una explicación y puede mover el pin (RF-3 EX-2).
4. **Given** una falla de conexión al publicar, **When** ocurre, **Then** se avisa y se puede reintentar sin volver a tomar la foto.

---

### User Story 3 - Publicación bloqueada por la cuenta (Priority: P2)

Si la sesión venció o la cuenta está suspendida, la publicación se rechaza con un mensaje claro.

**Why this priority**: protege la regla de que solo publica una cuenta activa; depende del contrato de 001.

**Independent Test**: intentar publicar sin sesión y con una cuenta suspendida.

**Acceptance Scenarios**:

1. **Given** una persona sin sesión, **When** intenta publicar, **Then** se le pide iniciar sesión y, al hacerlo, no pierde la foto ni el pin.
2. **Given** una cuenta suspendida, **When** intenta publicar, **Then** se rechaza indicando que la cuenta no puede publicar (RF-11 EX-1; PRD §9.3).

### Edge Cases

- La foto se guarda pero falla el registro de la oferta: no debe quedar una foto huérfana que la purga nunca borre.
- Doble toque en "Publicar": se crea una sola oferta.
- Una foto que llega al servidor con más de 500 KB o con un formato distinto de WebP o JPEG: se rechaza, aunque el cliente debió impedirlo.
- Texto con HTML o scripts en la descripción: se guarda y se muestra como texto, nunca se ejecuta (RNF-S-5).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Solo una cuenta con sesión abierta y estado `activo` DEBE poder publicar (RF-3; depende de 001).
- **FR-002**: Toda oferta DEBE llevar foto, coordenadas, categoría y una descripción o precio de 1 a 140 caracteres (RF-3, RB-3, RB-4).
- **FR-003**: La oferta DEBE crearse en estado `pendiente` y NO DEBE aparecer en el mapa ni en la lista hasta que un moderador la apruebe (RB-9).
- **FR-004**: El sistema DEBE confirmar a quien publica con el mensaje "Tu oferta está en revisión" (PRD §9.3).
- **FR-005**: La foto DEBE guardarse en el almacenamiento de objetos y no en la base de datos (constitución I).
- **FR-006**: El sistema DEBE rechazar las fotos de más de 500 KB o de un formato distinto de WebP o JPEG.
- **FR-007**: El sistema DEBE validar en el servidor todos los campos por tipo y largo, aunque el cliente ya lo haga (RNF-S-5).
- **FR-008**: El sistema DEBE rechazar con una explicación las coordenadas fuera del área de servicio (RF-3 EX-2). El área de servicio es, de forma provisional para E3, un rectángulo que cubre el Gran Concepción (P-24, decidida el 12-11-2026); sus límites exactos se fijan en el plan y se anotan en el PRD.
- **FR-009**: La categoría DEBE ser una de las 7 del catálogo (RF-3). Para E3 se usa un catálogo **provisional** (decidido el 15-11-2026 por A. Bustos; P-25 sigue abierta): Alimentos y abarrotes, Frutas y verduras, Carnes, lácteos y congelados, Panadería y pastelería, Farmacias y cuidado personal, Hogar y limpieza, y Otros. Solo "Farmacias y cuidado personal" viene del SRS (RF-3); los otros seis nombres y cómo se excluyen los medicamentos con receta (RB-10) quedan por confirmar con el equipo (research.md D8).
- **FR-010**: Toda oferta DEBE tener una fecha de vencimiento a 24 h (RB-1), contadas desde la creación de la oferta, no desde su aprobación (P-2, decidida el 12-11-2026). El tiempo que la oferta espera en la cola se descuenta de su vigencia visible.
- **FR-011**: Cada publicación aceptada DEBE dejar un evento de publicación asociado a la cuenta, sin el contenido de la oferta (PRD §8.1).
- **FR-012**: Si falla un paso de la publicación, NO DEBE quedar una oferta sin foto ni una foto sin oferta.
- **FR-013**: Ante un error o una falla de conexión, quien publica DEBE poder corregir o reintentar sin repetir la foto ni el pin.

### Key Entities

- **Oferta**: descripción o precio, ubicación del local, referencia a su foto, categoría, cuenta que la publicó, estado, fecha de creación y de vencimiento (PRD §8.1).
- **Categoría**: catálogo fijo de 7 filas (PRD §8.1).
- **Evento del emisor**: registro de que una cuenta publicó, con su fecha; no guarda contenido (PRD §8.1).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Una persona con sesión abierta publica una oferta, desde que abre la cámara hasta ver "en revisión", con una mediana de 30 s o menos; se mide en la validación de uso (RNF-U-2).
- **SC-002**: El 100 % de las ofertas recién publicadas queda fuera del mapa y de la lista hasta su aprobación.
- **SC-003**: El 100 % de las ofertas guardadas tiene foto, coordenadas, categoría y descripción válidas.
- **SC-004**: El 100 % de los intentos de publicar sin sesión o con la cuenta suspendida se rechaza.
- **SC-005**: Tras una publicación fallida, quien publica puede reintentar sin volver a tomar la foto.

## Assumptions

- Depende de 001 (identidad y estado de la cuenta) y de 002 (foto procesada y coordenadas). Mientras 001 no esté lista, se puede avanzar con una cuenta de prueba.
- **Quedan para después de E3** (PRD §14.2): el límite de 3 publicaciones en 10 min (RF-11) y las advertencias (RF-13). El evento de publicación se registra desde ya para que RF-11 pueda apoyarse en él.
- El borrador sin conexión (RF-3 EX-3) es candidato a salir del MVP; aquí solo se garantiza que un reintento no pierde la foto ni el pin mientras la aplicación siga abierta.
- Para la demostración de E3 hace falta un catálogo de categorías y un área de servicio; si P-24 y P-25 no se resuelven a tiempo, se usan valores provisionales marcados como tales. Así se hizo el 15-11-2026: el área de servicio es un rectángulo aproximado de Tomé a Lota y el catálogo es provisional (research.md D7 y D8).
- "Descripción o precio" es un solo texto de 1 a 140 caracteres, como en el SRS (RF-3). Si el precio se guarda además como número queda a criterio del plan.
- Cómo ve quien publica el estado de sus ofertas, y si se le informa un rechazo, es la pregunta P-33: cerrada el 07-12-2026 con un aviso en la app, sin vista "Mis ofertas" ni motivo de rechazo (PRD §13.5). No se construye aquí.
