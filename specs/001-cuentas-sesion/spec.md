# Feature Specification: Cuentas y sesión

**Feature Branch**: `001-cuentas-sesion`

**Created**: 2026-11-12

**Status**: Implementada en E3; cierre parcial al 07-12-2026 (quedan T032 y T033)

**Input**: User description: "Cuentas y sesión (RF-14 del PRD). Una persona crea una cuenta con correo y contraseña e inicia sesión para poder publicar ofertas; el resto del sistema reconoce quién hace cada solicitud y con qué rol (usuario o moderador). Alcance para E3 (PRD §14.2): registro e inicio de sesión mínimos, con aceptación expresa de términos y política de privacidad."

**Fuentes**: PRD §5 (RF-14), §6.3 (RNF-S-1), §8.1 (`USUARIO`), §11; constitución, principio II. Esta especificación cita los requisitos del PRD y no los reemplaza.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Crear una cuenta (Priority: P1)

Una persona que quiere publicar una rebaja abre la aplicación, entrega su correo y una contraseña, acepta los términos y la política de privacidad, y queda con una cuenta creada y la sesión abierta.

**Why this priority**: sin cuenta nadie puede publicar ni aprobar; las especificaciones 003 y 004 dependen de esta.

**Independent Test**: registrar un correo nuevo y comprobar que la persona queda con sesión abierta y que de ella solo se guardaron el correo y el hash de la contraseña.

**Acceptance Scenarios**:

1. **Given** un correo que no está registrado y una contraseña válida, **When** la persona acepta los términos y envía el formulario, **Then** se crea la cuenta con rol `usuario` y estado `activo`, y queda con una sesión autenticada (RF-14).
2. **Given** un correo que ya está registrado, sin importar mayúsculas, **When** intenta registrarse, **Then** no se crea una segunda cuenta y ve un mensaje que le sugiere iniciar sesión.
3. **Given** el formulario sin la casilla de términos marcada, **When** intenta enviarlo, **Then** no se crea la cuenta y se le indica que debe aceptarlos (PRD §11, consentimiento).
4. **Given** un correo mal formado o una contraseña demasiado corta, **When** envía el formulario, **Then** se le indica qué campo corregir y no se crea la cuenta.

---

### User Story 2 - Iniciar y cerrar sesión (Priority: P1)

Una persona con cuenta inicia sesión con su correo y su contraseña, usa las funciones que exigen cuenta y puede cerrar la sesión.

**Why this priority**: es la otra mitad de RF-14; sin ella la cuenta creada no sirve en una segunda visita.

**Independent Test**: iniciar sesión con una cuenta existente, hacer una solicitud que exige cuenta y cerrar sesión.

**Acceptance Scenarios**:

1. **Given** una cuenta existente, **When** entrega el correo y la contraseña correctos, **Then** queda con una sesión autenticada.
2. **Given** un correo inexistente o una contraseña incorrecta, **When** intenta iniciar sesión, **Then** ve el mismo mensaje genérico en ambos casos, sin revelar si el correo existe.
3. **Given** una sesión abierta, **When** cierra la sesión, **Then** las funciones que exigen cuenta vuelven a pedirle que inicie sesión.

---

### User Story 3 - El sistema reconoce a quien hace la solicitud (Priority: P1)

Las demás funcionalidades (publicar, aprobar) necesitan saber qué cuenta hace cada solicitud, su rol y su estado.

**Why this priority**: es el contrato del que dependen las especificaciones 003 y 004; conviene fijarlo primero.

**Independent Test**: hacer la misma solicitud protegida sin sesión, con sesión de `usuario`, con sesión de `moderador` y con una cuenta suspendida, y comprobar cada respuesta.

**Acceptance Scenarios**:

1. **Given** una solicitud sin sesión a una función que exige cuenta, **When** llega al sistema, **Then** se rechaza indicando que hay que iniciar sesión.
2. **Given** una sesión de rol `usuario`, **When** intenta una acción reservada al rol `moderador`, **Then** se rechaza por falta de permiso.
3. **Given** una cuenta que pasa a estado `suspendido` con una sesión todavía vigente, **When** intenta publicar, **Then** se rechaza: el estado de la cuenta se consulta en esa solicitud y no se confía solo en la sesión (PRD §6.3).
4. **Given** una credencial de sesión vencida o adulterada, **When** se presenta, **Then** se rechaza (PRD CI-2).
5. **Given** una persona sin cuenta, **When** abre el mapa, la lista o una ficha, **Then** los ve sin que se le pida iniciar sesión (ADR-003).

### Edge Cases

- Dos registros simultáneos con el mismo correo: solo uno crea la cuenta.
- Correo con mayúsculas o espacios alrededor: se trata como el mismo correo.
- Intentos repetidos de inicio de sesión fallidos: no deben revelar qué correos existen.
- El primer moderador: en el MVP el rol no se asigna desde la aplicación (ver Assumptions y P-1).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: El sistema DEBE permitir crear una cuenta con correo y contraseña, y dejar la sesión abierta al terminar (RF-14).
- **FR-002**: El sistema DEBE guardar de cada cuenta solo el correo, el hash de la contraseña, el rol, el estado y la fecha de creación. NO DEBE pedir ni guardar nombre, RUT, teléfono, edad ni dirección (RNF-S-1; constitución II).
- **FR-003**: El sistema DEBE guardar la contraseña únicamente como hash no reversible (RNF-S-1) y NUNCA escribirla en los registros de operación.
- **FR-004**: El sistema DEBE impedir dos cuentas con el mismo correo, comparando sin distinguir mayúsculas.
- **FR-005**: El registro DEBE exigir la aceptación expresa de los términos y de la política de privacidad (PRD §11).
- **FR-006**: El sistema DEBE permitir iniciar y cerrar sesión, y responder con un mensaje genérico ante credenciales incorrectas.
- **FR-007**: El sistema DEBE identificar la cuenta, el rol (`usuario` o `moderador`) y el estado (`activo` o `suspendido`) de toda solicitud que exija cuenta, y ofrecer esa identificación a las demás funcionalidades.
- **FR-008**: El sistema DEBE consultar el estado vigente de la cuenta en cada publicación, aunque la sesión siga abierta (PRD §6.3).
- **FR-009**: El sistema DEBE rechazar credenciales de sesión vencidas o adulteradas (CI-2).
- **FR-010**: La sesión DEBE vencer a los 7 días de iniciada (P-10, decidida el 12-11-2026). El estado de la cuenta se consulta igual en cada publicación (FR-008).
- **FR-011**: Ver el mapa, la lista y la ficha NO DEBE exigir cuenta (ADR-003).

### Key Entities

- **Usuario**: la cuenta. Correo (único), hash de la contraseña, rol, estado y fecha de creación (PRD §8.1). Persiste más allá de las 24 h de las ofertas.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: El 100 % de las cuentas creadas tiene solo los cinco datos de FR-002 y ninguna contraseña en claro, verificable revisando el esquema y los registros (RNF-S-1).
- **SC-002**: Una persona puede crear su cuenta y quedar con sesión abierta sin ayuda. El tiempo que toma se medirá en la validación de uso; el PRD aún no decide si cuenta dentro de los 30 s de la tarea T1 (P-41).
- **SC-003**: El 100 % de las solicitudes de publicación hechas por una cuenta suspendida se rechaza, incluso con sesión vigente.
- **SC-004**: El 100 % de las credenciales de sesión vencidas o adulteradas se rechaza en las pruebas automatizadas (CI-2).
- **SC-005**: El mapa, la lista y la ficha se pueden consultar sin cuenta.

## Assumptions

- **Fuera de alcance, con decisión pendiente del equipo**: verificación del correo, recuperación de contraseña y baja de cuenta (P-31); plazo de eliminación de cuentas inactivas (P-43). Sin recuperación, una contraseña olvidada deja la cuenta inaccesible; se acepta para E3.
- **Aceptación de términos**: no se guarda un registro aparte. Como el registro es imposible sin aceptarlos, la existencia de la cuenta y su fecha de creación lo acreditan. Así no se agrega un dato más a la cuenta.
- **Contraseña**: mínimo de 8 caracteres, sin otras reglas de composición. Es un valor por defecto de esta especificación; el PRD no lo fija.
- **Rol de moderador**: en el MVP lo asigna el equipo directamente en la base de datos; no hay pantalla de administración. Quiénes son los moderadores es la pregunta P-1.
- **Textos legales**: los términos y la política de privacidad deben existir como páginas enlazables antes del 01-12-2026 (PRD §11); su redacción no es parte de esta especificación.
- La suspensión de cuentas la produce RF-13, que queda para después de E3; aquí solo se respeta el estado.
