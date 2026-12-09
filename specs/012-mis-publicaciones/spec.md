# Feature Specification: Mis publicaciones (API)

**Feature Branch**: `012-mis-publicaciones`

**Created**: 2026-12-09

**Status**: Implementada e integrada a `main` el 09-12-2026 (PR #40). La pantalla `/mis-publicaciones` llegó con el rediseño visual (ADR-010, PR #42). Las dos están en producción desde el segundo release (PR #45, 09-12-2026): sin sesión, `GET /cuenta/ofertas` responde 401 y `/mis-publicaciones` carga (006 quickstart, registro). Falta el recorrido con sesión (T007)

**Input**: User description: "Un endpoint autenticado que devuelve las ofertas de la cuenta de la sesión en cualquier estado (pendiente, aprobada, rechazada, oculta), solo las que la purga todavía no borró (≤ 25 h). Solo la API: la pantalla 'Mis publicaciones' la construye la sesión del rediseño."

**Fuentes**: PRD §5 (RF-3, RF-9, RF-10, RF-13, RF-15), §6.3, §7 (RB-1, RB-7), §8 (modelo `oferta`), §13.5 (P-3, P-4, P-33, P-34) y decisiones de la 003 (D12, precio en la descripción); ADR-003 (la cuenta se pide para escribir); constitución II y IV. Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: el PRD cerró P-33 el 07-12-2026 con "aviso en la app, sin vista propia ni motivo de rechazo" (§13.5), y la 008 lo recogió en su FR-017. **El 09-12-2026 el usuario reabre P-33 y pide la vista "Mis publicaciones"**. Esta especificación agrega la vista; lo demás de P-33 no cambia: no hay motivo de rechazo (el modelo no lo guarda) y un rechazo no suma advertencia. Actualizar P-33 en el PRD §13.5, la FR-017 de la 008 y el informe queda a cargo del coordinador; esta rama no edita `docs/prd/PRD.md`.

Por encargo, no hubo ronda de clarificación: las decisiones se registran como supuestos y las que dependen del equipo quedan **Por confirmar**.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver el estado de mis publicaciones (Priority: P1)

Una persona con cuenta publica una oferta y quiere saber qué pasó con ella: si sigue esperando al moderador, si ya está en el mapa, si se rechazó o si la ocultaron los reportes. Abre "Mis publicaciones" y ve sus ofertas de las últimas horas, cada una con su estado.

**Why this priority**: hoy quien publica no tiene cómo saber si su oferta se aprobó (P-33 solo da un aviso de advertencias). Es lo único que pide esta especificación.

**Independent Test**: con una cuenta que tiene una oferta en cada estado, pedir la lista y comprobar que vienen las cuatro, con su estado, y ninguna de otra cuenta.

**Acceptance Scenarios**:

1. **Given** una cuenta con ofertas `pendiente`, `aprobada`, `rechazada` y `oculta`, **When** pide sus publicaciones, **Then** recibe las cuatro con su estado.
2. **Given** ofertas de otras cuentas, **When** una cuenta pide sus publicaciones, **Then** no recibe ninguna de ellas.
3. **Given** varias ofertas propias, **When** pide sus publicaciones, **Then** vienen de la más reciente a la más antigua.
4. **Given** una cuenta sin ofertas recientes, **When** pide sus publicaciones, **Then** recibe una lista vacía.
5. **Given** una persona sin sesión, **When** pide la lista, **Then** recibe 401.

---

### User Story 2 - Saber si una oferta oculta espera al moderador (Priority: P2)

Una oferta oculta por un reporte de contenido inapropiado queda a la espera de un moderador, que decide si suspende a quien la publicó (RB-5, P-34). Quien publicó ve que esa oferta está "en revisión", distinta de una oculta por tres reportes.

**Why this priority**: la 008 distingue los dos casos y el de la revisión puede terminar en una suspensión; avisarlo es parte del retorno que pedía P-33.

**Independent Test**: con una oferta oculta en revisión y otra oculta por cantidad, comprobar que solo la primera viene marcada.

**Acceptance Scenarios**:

1. **Given** una oferta propia oculta por contenido inapropiado y sin decisión del moderador, **When** pide sus publicaciones, **Then** la oferta viene marcada "en revisión".
2. **Given** una oferta propia oculta por tres reportes, o restaurada por el moderador, **When** pide sus publicaciones, **Then** no viene marcada "en revisión".
3. **Given** una oferta oculta, **When** pide sus publicaciones, **Then** la respuesta no dice quién reportó ni cuántos reportes tiene ni con qué motivos.

---

### User Story 3 - Ofertas vencidas y cuentas suspendidas (Priority: P2)

Una oferta vence a las 24 h y la purga la borra a más tardar a las 25 h (RF-10). Mientras no se borra, quien la publicó la sigue viendo, marcada como no vigente. Una cuenta suspendida no puede publicar, pero sí ver sus publicaciones.

**Why this priority**: sin esto la vista mostraría como vigente algo que ya no está en el mapa, y una cuenta suspendida no sabría qué oferta la llevó a la suspensión.

**Independent Test**: con una oferta vencida aún no purgada, otra de más de 25 h que sigue en la base (purga atrasada) y una cuenta suspendida, comprobar qué se devuelve.

**Acceptance Scenarios**:

1. **Given** una oferta propia vencida que la purga todavía no borró, **When** pide sus publicaciones, **Then** viene marcada como no vigente.
2. **Given** una oferta propia creada hace más de 25 h que sigue en la base porque la purga se atrasó, **When** pide sus publicaciones, **Then** no viene (constitución IV).
3. **Given** una cuenta suspendida (manualmente o por advertencias), **When** pide sus publicaciones, **Then** recibe la lista como cualquier cuenta.

### Edge Cases

- La purga borra una oferta entre dos consultas: simplemente deja de venir.
- Una moderadora pide sus publicaciones: recibe solo las suyas, nunca la cola (la cola es la 004).
- La sesión sigue vigente pero la cuenta ya no existe (por ejemplo, tras la baja de la 011): 401, como en el resto de la API.
- El reloj del teléfono está mal: si la oferta sigue vigente lo calcula la base, no el cliente.
- Una cuenta con muchas ofertas: la respuesta tiene un tope (research D5); con el límite de RF-11 no se espera alcanzarlo.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La lista DEBE exigir una cuenta con sesión; sin sesión o con una sesión no válida, 401 (ADR-003).
- **FR-002**: La lista DEBE aceptar cuentas suspendidas: la suspensión es de la capacidad de publicar (RF-11 EX-1, RF-13), no de ver lo propio.
- **FR-003**: La lista DEBE traer solo ofertas de la cuenta de la sesión, en cualquier estado (`pendiente`, `aprobada`, `rechazada`, `oculta`; P-4).
- **FR-004**: La lista NO DEBE traer ofertas creadas hace 25 h o más, aunque sigan en la base (constitución IV; RF-10).
- **FR-005**: Cada oferta DEBE indicar su estado, si espera la revisión de un moderador (P-34) y si sigue vigente según el reloj de la base.
- **FR-006**: La respuesta NO DEBE identificar a otras cuentas: ni quién reportó, ni quién moderó, ni el número o los motivos de los reportes (constitución II).
- **FR-007**: La respuesta NO DEBE incluir un motivo de rechazo: el modelo no lo guarda (P-33).
- **FR-008**: La lista DEBE ordenarse de la oferta más reciente a la más antigua.
- **FR-009**: La respuesta NO DEBE guardarse en cachés intermedias (ADR-006).
- **FR-010**: Si la base no responde, la API DEBE responder 503 con un texto listo para mostrar, sin datos de la cuenta en los logs (constitución II; RNF-M-3).

### Key Entities

- **Oferta**: la del PRD §8. Esta especificación la lee; no la cambia.
- **Cuenta**: la de la sesión. Solo se usa su id para filtrar; no se devuelve ningún dato de ella.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: En el 100 % de las pruebas, una cuenta recibe todas sus ofertas de menos de 25 h y ninguna de otra cuenta.
- **SC-002**: Ninguna oferta creada hace 25 h o más aparece en la lista, aunque la purga se atrase.
- **SC-003**: Ninguna respuesta ni línea de log contiene el id o el correo de quien reportó, de quien moderó o de quien consulta.
- **SC-004**: Una cuenta suspendida recibe su lista en el 100 % de los intentos.
- **SC-005**: La latencia de la consulta desplegada queda **Por confirmar**: no se ha medido.

## Assumptions

- **P-33 se reabre** por pedido del usuario el 09-12-2026, solo en lo de la vista propia. El motivo de rechazo sigue fuera (no hay columna) y el rechazo sigue sin sumar advertencia.
- Solo la API. La pantalla, la navegación y el cliente de la PWA los hace la sesión del rediseño (ADR-010) a partir del contrato de esta especificación.
- Sin migración: el modelo ya tiene `user_id`, `estado`, `revision_pendiente` y `expires_at` (`0001` y `0004`). Un índice por `user_id` queda **Por confirmar** (research D7).
- No hay precio aparte: la 003 guarda "descripción o precio" en un solo texto y deja `precio_ref` nulo (003 research D12). No hay nombre ni dirección del local: el modelo no los tiene (PRD §8).
- Depende de la 001 (sesión), la 003 (publicación), la 004 (aprobación y rechazo), la 008 (`oculta` y revisión) y la 009 (purga ≤ 25 h).
