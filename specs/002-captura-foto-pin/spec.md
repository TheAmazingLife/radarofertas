# Feature Specification: Captura de foto y ubicación

**Feature Branch**: `002-captura-foto-pin`

**Created**: 2026-11-12

**Status**: Implementada en E3; cierre parcial al 07-12-2026 (quedan T001, T024, T025, T026 y T028)

**Input**: User description: "Captura de foto y pin (RF-1 y RF-2 del PRD). Quien publica toma o elige una foto, que se comprime y se limpia de metadatos en su teléfono, y fija la ubicación del local con el GPS y ajuste manual del pin. Todo ocurre en el cliente; el resultado alimenta la publicación (003)."

**Fuentes**: PRD §5 (RF-1, RF-2), §5.1, §6.1 (RNF-R-2), §6.3 (RNF-S-4), §9.5 (PoC); constitución, principio III. Esta especificación cita los requisitos del PRD y no los reemplaza.

## Clarifications

### Session 2026-11-13

- Q: ¿Cómo se aplica el "máximo 1280 × 720" de RF-1 a una foto vertical? → A: El límite es de 1280 px en el lado mayor, sea la foto horizontal o vertical. Precisa RF-1; se anota en el PRD §13.3.
- Q: Con una precisión peor que 50 m, ¿se obliga a mover el pin? → A: No. Se muestra el aviso y la persona puede mover el pin o confirmar que está bien donde quedó.
- Q: ¿Qué pasa si hay permiso pero el GPS no entrega posición en 5 s? → A: Lo mismo que con el permiso denegado: mapa en la Plaza de la Independencia y pin manual, con la opción de reintentar la detección.
- Q: ¿La 002 advierte un pin fuera del Gran Concepción? → A: No. Lo valida solo la publicación (003, RF-3 EX-2).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Tomar la foto de la rebaja (Priority: P1)

Frente a la góndola, quien publica toma una foto del cartel con la cámara de su teléfono y ve una vista previa lista para confirmar. La foto ya salió comprimida y sin metadatos.

**Why this priority**: toda oferta lleva foto (RB-4) y la foto nunca puede salir del teléfono con GPS (constitución III).

**Independent Test**: cargar una foto de 4,5 MB con GPS en sus metadatos y comprobar que el resultado pesa 500 KB o menos y no tiene etiquetas de GPS.

**Acceptance Scenarios**:

1. **Given** una foto de 4,5 MB, **When** la persona la captura, **Then** se procesa en el teléfono: 1280 px como máximo en su lado mayor, en WebP en Android o JPEG en iPhone, con 500 KB o menos y sin etiquetas EXIF de GPS (RF-1).
2. **Given** la foto procesada, **When** termina el procesamiento, **Then** se muestra una vista previa y la persona puede confirmarla o repetirla.
3. **Given** la pantalla de captura, **When** se abre, **Then** se muestra un aviso para no fotografiar rostros ni patentes (R-4).

---

### User Story 2 - Fijar la ubicación del local (Priority: P1)

Quien publica pide detectar su ubicación, ve el pin en el mapa con el radio de precisión y lo arrastra hasta la entrada del local si hace falta.

**Why this priority**: ninguna oferta se registra sin coordenadas (RB-3).

**Independent Test**: con ubicación simulada concedida, denegada, sin respuesta y de baja precisión, comprobar dónde queda el pin y qué se le pide a la persona.

**Acceptance Scenarios**:

1. **Given** el GPS activo, **When** la persona pide detectar su ubicación, **Then** en 5 s o menos el pin queda en la posición del dispositivo y se muestra el radio de precisión (RF-2).
2. **Given** una precisión peor que 50 m, **When** se muestra el pin, **Then** se avisa de la baja precisión y la persona puede mover el pin o confirmar que está bien donde quedó (RF-2).
3. **Given** el permiso de ubicación denegado, **When** se abre el paso de ubicación, **Then** el mapa se centra en la Plaza de la Independencia y se exige poner el pin a mano (RF-2 EX-1).
4. **Given** el pin en el mapa, **When** la persona lo arrastra y confirma, **Then** las coordenadas confirmadas son las del pin, no las del GPS.
5. **Given** el permiso concedido pero sin posición a los 5 s, **When** se cumple ese plazo, **Then** el mapa se centra en la Plaza de la Independencia, se exige poner el pin a mano y se ofrece reintentar la detección.

---

### User Story 3 - Elegir una foto de la galería (Priority: P2)

Si la persona ya tomó la foto, o la cámara falla, la elige desde su galería y recibe el mismo tratamiento.

**Why this priority**: es el flujo alterno de RF-1 y la salida de emergencia para Safari iOS (R-7); sin él, una falla de cámara bloquea la publicación.

**Independent Test**: elegir una imagen de la galería y comprobar que sale con las mismas garantías que una capturada.

**Acceptance Scenarios**:

1. **Given** el paso de foto, **When** la persona elige una imagen de su galería, **Then** se procesa igual que una captura (RF-1 FA-1).
2. **Given** que la cámara no abre, **When** ocurre la falla, **Then** se ofrece el selector de galería (R-7).
3. **Given** un archivo corrupto o de un formato que el teléfono no puede leer, **When** se carga, **Then** se avisa del problema y se pide otra foto (RF-1 EX-1).

### Edge Cases

- Una foto que, aun comprimida, supera los 500 KB: se reduce más la calidad hasta cumplir; nunca se envía una foto por sobre el límite.
- Una foto de la galería tomada en otro lugar: su GPS se borra igual. La ubicación de la oferta siempre sale del pin, no de la foto (Guía E2 C4, hallazgo de la PoC).
- Teléfono de gama baja: el procesamiento no debe bloquear la pantalla.
- Pin fuera del Gran Concepción: lo valida la publicación (003, RF-3 EX-2); aquí no se advierte.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La persona DEBE poder capturar una foto con la cámara o elegirla de su galería (RF-1, FA-1).
- **FR-002**: La foto DEBE procesarse en el teléfono antes de cualquier envío: 1280 px como máximo en su lado mayor, WebP en Android o JPEG en iPhone, y 500 KB o menos (RF-1, RNF-R-2).
- **FR-003**: La foto procesada NO DEBE contener etiquetas EXIF de GPS. El servidor nunca recibe una foto con GPS (RNF-S-4; constitución III).
- **FR-004**: El sistema DEBE mostrar una vista previa y permitir repetir la foto.
- **FR-005**: El sistema DEBE avisar al capturar que no se fotografíen rostros ni patentes (R-4).
- **FR-006**: Ante un archivo ilegible, el sistema DEBE avisar y pedir otra foto (RF-1 EX-1); si la cámara falla, DEBE ofrecer la galería (R-7).
- **FR-007**: El sistema DEBE ubicar el pin en la posición del dispositivo en 5 s o menos y mostrar el radio de precisión (RF-2).
- **FR-008**: Si la precisión es peor que 50 m, el sistema DEBE avisarlo y pedir que la persona ajuste el pin o confirme que está bien ubicado; no se obliga a moverlo (RF-2).
- **FR-009**: Sin permiso de ubicación, o si el dispositivo no entrega una posición en 5 s, el sistema DEBE centrar el mapa en la Plaza de la Independencia y exigir el pin manual (RF-2 EX-1); en el segundo caso DEBE ofrecer reintentar la detección.
- **FR-010**: La persona DEBE poder arrastrar el pin; las coordenadas que se entregan a la publicación son las del pin confirmado.
- **FR-011**: La posición del dispositivo NO DEBE guardarse ni enviarse por separado; solo se entregan las coordenadas del pin, que corresponden al local.
- **FR-012**: El resultado (foto procesada y coordenadas confirmadas) DEBE quedar disponible para la publicación (003).

### Key Entities

- **Foto procesada**: imagen lista para subir, con su formato y peso; sin metadatos de ubicación.
- **Ubicación confirmada**: latitud y longitud del pin; el radio de precisión solo se muestra, no se guarda.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 0 % de las fotos procesadas conserva etiquetas EXIF de GPS (RNF-S-4).
- **SC-002**: El 100 % de las fotos procesadas pesa 500 KB o menos (RNF-R-2).
- **SC-003**: El procesamiento de una foto toma menos de 2 s (p95), el umbral de la PoC (PRD §9.5).
- **SC-004**: Con GPS activo, el pin aparece en 5 s o menos (RF-2).
- **SC-005**: Con el permiso de ubicación denegado, la persona igual puede confirmar una ubicación.

## Assumptions

- Esta especificación es solo de cliente y no necesita la API; puede avanzar en paralelo con 001.
- Los controles miden al menos 48 × 48 px y los textos van en español de Chile (RNF-U-3).
- El ajuste de calidad con fotos más pesadas en iOS quedó pendiente de la PoC (E2 L7); se resuelve aquí midiendo en un iPhone real.
- El borrador sin conexión (RF-3 EX-3) es candidato a salir del MVP (PRD §14.2) y no se construye aquí.
- La PoC ya midió este procesamiento en 7 teléfonos (PRD §9.5), pero su código y sus resultados no están en el repositorio (P-20).
