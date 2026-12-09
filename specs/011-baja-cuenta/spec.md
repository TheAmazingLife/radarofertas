# Feature Specification: Baja voluntaria de cuenta

**Feature Branch**: `011-baja-cuenta`

**Created**: 2026-12-09

**Status**: Implementada e integrada a `main` el 09-12-2026 (PR #39). La pantalla `/cuenta` llegó con el rediseño visual (ADR-010, PR #42). Las dos están en producción desde el segundo release (PR #45, 09-12-2026): sin sesión, `DELETE /auth/cuenta` responde 401 y `/cuenta` carga (006 quickstart, registro). Falta el recorrido con sesión en un navegador y en teléfonos (T014)

**Input**: User description: "Baja voluntaria de cuenta. Quien tiene cuenta puede eliminarla desde la PWA reingresando su contraseña. Se borran de inmediato y físicamente la cuenta, sus ofertas con sus fotos, sus reportes, sus confirmaciones y sus eventos. Tras la baja, la sesión que tenía deja de servir."

**Fuentes**: PRD §8.4 (retención: "Cuentas · Mientras estén activas o hasta la baja voluntaria", SRS §5.3), §11 (conservación y derechos del titular: "baja de cuenta y retiro inmediato de una foto a pedido", SRS §5.3), §13 P-31 (la baja voluntaria la promete SRS §5.3) y el cierre del PRD, que declara que "la baja de cuenta no existe" en el MVP; RF-14 (cuentas); constitución II (minimización, Ley 21.719, que rige desde el 01-12-2026) y IV (purga de fotos); ADR-007 (respaldos de `usuario` por 7 días). Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: el PRD promete la baja voluntaria (§8.4 y §11) pero el MVP solo tiene registro, inicio de sesión y `/auth/yo`. La Ley 21.719 da a la persona el derecho de supresión de sus datos. P-31 sigue abierta en lo que toca a verificación de correo y recuperación de contraseña; esta especificación cubre solo la baja, que el SRS ya promete. No se hicieron preguntas de clarificación: las decisiones que faltaban se tomaron como supuestos (ver **Assumptions**) y las que dependen del equipo quedan **Por confirmar**.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Eliminar mi cuenta (Priority: P1)

Una persona con sesión abierta decide dejar de usar RadarOfertas. Entra a su cuenta, elige "Eliminar mi cuenta", reingresa su contraseña para confirmar y la cuenta desaparece junto con todo lo que publicó y votó. La aplicación cierra la sesión y la devuelve al mapa con un aviso de que la cuenta se eliminó.

**Why this priority**: es el derecho de supresión de la Ley 21.719 y la retención que declara el PRD §8.4 ("hasta la baja voluntaria"). Sin esta historia el PRD declara un plazo que el sistema no puede cumplir.

**Independent Test**: crear una cuenta, publicar una oferta con foto, reportar y confirmar otra oferta, y eliminar la cuenta con la contraseña correcta; comprobar que no queda ninguna fila asociada a esa cuenta ni la foto de su oferta, y que la sesión anterior ya no sirve.

**Acceptance Scenarios**:

1. **Given** una persona con sesión abierta, **When** pide eliminar su cuenta con su contraseña correcta, **Then** la cuenta se elimina y la respuesta indica éxito sin contenido.
2. **Given** una cuenta con ofertas en cualquier estado (pendiente, aprobada, rechazada u oculta), **When** se elimina, **Then** sus ofertas y sus fotos dejan de existir y la oferta deja de aparecer en el mapa, la lista y la ficha.
3. **Given** una cuenta que reportó o confirmó ofertas de otras personas, **When** se elimina, **Then** sus reportes y sus confirmaciones dejan de existir.
4. **Given** una cuenta con eventos de publicación, advertencia o suspensión, **When** se elimina, **Then** esos eventos dejan de existir.
5. **Given** una cuenta eliminada, **When** se usa la sesión que tenía abierta en cualquier solicitud que exige cuenta, **Then** se rechaza como sesión no válida.
6. **Given** una cuenta eliminada, **When** se intenta iniciar sesión con su correo y su contraseña, **Then** se rechaza igual que un correo que no existe.
7. **Given** una cuenta eliminada, **When** alguien se registra con el mismo correo, **Then** se crea una cuenta nueva, sin nada de la anterior.
8. **Given** una persona en la PWA, **When** la baja termina, **Then** la sesión local se cierra y vuelve al mapa con un aviso de que su cuenta se eliminó.

---

### User Story 2 - Confirmar con la contraseña (Priority: P1)

La baja es irreversible, así que la persona debe confirmarla reingresando su contraseña. Una contraseña errada no elimina nada y no cierra la sesión.

**Why this priority**: evita que alguien con el teléfono desbloqueado y la sesión abierta, o un toque accidental, borre una cuenta ajena o propia sin querer.

**Independent Test**: pedir la baja con una contraseña errada y comprobar que la cuenta y sus datos siguen intactos y que la sesión sigue sirviendo.

**Acceptance Scenarios**:

1. **Given** una persona con sesión abierta, **When** pide la baja con una contraseña errada, **Then** se rechaza con un mensaje claro y no se borra nada.
2. **Given** ese rechazo, **When** la persona sigue usando la aplicación, **Then** su sesión sigue abierta.
3. **Given** una solicitud de baja sin sesión o con una sesión no válida, **When** llega a la API, **Then** se rechaza como sesión no válida y no se borra nada.
4. **Given** una solicitud de baja sin contraseña, **When** llega a la API, **Then** se rechaza como datos no válidos.

---

### User Story 3 - Baja de cuentas suspendidas y de moderadores (Priority: P2)

El derecho de supresión no depende del estado ni del rol de la cuenta. Una cuenta suspendida y una cuenta moderadora también pueden darse de baja.

**Why this priority**: la suspensión limita publicar (RF-13), no los derechos del titular. Es un caso menos frecuente que la historia 1.

**Independent Test**: eliminar una cuenta suspendida y una cuenta moderadora que revisó ofertas; comprobar que ambas desaparecen y que las ofertas que el moderador revisó siguen existiendo sin la referencia a quien las revisó.

**Acceptance Scenarios**:

1. **Given** una cuenta suspendida (a mano o por advertencias), **When** pide la baja con su contraseña correcta, **Then** se elimina igual que una activa.
2. **Given** una cuenta moderadora que aprobó o rechazó ofertas de otras personas, **When** se elimina, **Then** esas ofertas siguen existiendo y pierden solo la referencia a quien las revisó.
3. **Given** la única cuenta moderadora, **When** pide la baja, **Then** se elimina igual (supuesto; **Por confirmar** con el equipo).

### Edge Cases

- **Falla el borrado de una foto**: la cuenta se elimina igual. La foto queda sin oferta y la purga la borra como huérfana en la primera ejecución después de que cumpla 24 h en el almacén (especificación 009, D5): con la purga cada 30 min, a más tardar ~24,5 h después de su subida, igual que si la oferta hubiera vencido. Mientras tanto ninguna oferta la enlaza y su dirección no es adivinable (003, D5).
- **La persona publica justo mientras se da de baja**: si la publicación ya estaba en curso, la baja la espera y borra esa oferta con su foto; si llega después, falla porque la cuenta ya no existe.
- **Dos solicitudes de baja simultáneas de la misma cuenta**: una elimina la cuenta; la otra encuentra la cuenta ya eliminada y se rechaza como sesión no válida, sin error del servidor.
- **Reportes que la cuenta hizo sobre ofertas de otras personas**: el reporte se borra, pero lo que ese reporte ya causó (una oferta oculta, una advertencia) no se revierte: el contador de reportes de la oferta no se recalcula. La oferta ajena vence y se purga en ≤ 25 h igual.
- **Respaldos**: el respaldo horario guarda `usuario` y `evento_emisor` por 7 días (ADR-007). Una cuenta eliminada sigue en las copias de hasta 7 días antes y vuelve si se restaura una de ellas. Cómo reaplicar las bajas tras una restauración queda **Por confirmar**.
- **Re-registro para evadir una suspensión**: una cuenta suspendida puede darse de baja y registrarse de nuevo con el mismo correo, sin el historial de advertencias. Es un riesgo aceptado (el mismo de P-31: hoy basta otro correo) y queda **Por confirmar** con el equipo.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La baja DEBE exigir una sesión válida de una cuenta que existe (RF-14).
- **FR-002**: La baja DEBE exigir que la persona reingrese su contraseña; si no coincide, NO DEBE borrarse nada y la sesión NO DEBE cerrarse.
- **FR-003**: Con la contraseña correcta, el sistema DEBE borrar físicamente y de inmediato la cuenta, sus ofertas en cualquier estado, las fotos de esas ofertas, sus reportes, sus confirmaciones y sus eventos (PRD §8.4; constitución II).
- **FR-004**: Las fotos de las ofertas de la cuenta DEBEN borrarse del almacén antes de borrar las filas. Si una foto no se puede borrar, la baja DEBE completarse igual y la foto DEBE quedar a cargo del barrido de huérfanas de la purga (009).
- **FR-005**: Las ofertas de otras personas que la cuenta revisó como moderadora DEBEN conservarse, sin la referencia a quien las revisó.
- **FR-006**: Tras la baja, cualquier sesión de esa cuenta DEBE rechazarse como no válida en toda solicitud que exige cuenta, aunque el token no haya vencido.
- **FR-007**: Una cuenta suspendida DEBE poder darse de baja.
- **FR-008**: Una cuenta moderadora DEBE poder darse de baja, aunque sea la última (supuesto; **Por confirmar**).
- **FR-009**: Tras la baja, el correo DEBE quedar libre: iniciar sesión con él se rechaza igual que un correo inexistente y registrarse con él crea una cuenta nueva.
- **FR-010**: La baja NO DEBE dejar en los registros de operación el correo, el identificador de la cuenta, la contraseña ni el token (constitución II).
- **FR-011**: La PWA DEBE ofrecer "Eliminar mi cuenta" a quien tiene sesión, explicar qué se borra y que no se puede deshacer, y pedir la contraseña antes de confirmar.
- **FR-012**: Al terminar la baja, la PWA DEBE cerrar la sesión local y volver al mapa con un aviso de que la cuenta se eliminó.
- **FR-013**: Si la contraseña es errada, la PWA DEBE mostrar el mensaje de la API y mantener la sesión abierta.

### Key Entities

- **Cuenta** (`usuario`): correo, hash de la contraseña, rol y estado (RNF-S-1). Es lo que se elimina.
- **Oferta**: de la cuenta (se borra con su foto) o revisada por la cuenta como moderadora (se conserva sin esa referencia).
- **Foto**: objeto en el almacén cuya clave guarda la oferta. No está en la base de datos (constitución I).
- **Reporte, confirmación y evento emisor**: filas de la cuenta que se borran con ella.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Tras una baja exitosa, el 100 % de las filas asociadas a la cuenta (cuenta, ofertas, reportes, confirmaciones y eventos) dejan de existir.
- **SC-002**: Tras una baja exitosa con el almacén disponible, el 100 % de las fotos de las ofertas de la cuenta dejan de existir; si el almacén falla, la cuenta se elimina igual y ninguna foto queda más de 25 h desde su subida (la cota de la purga).
- **SC-003**: Con una contraseña errada, el 100 % de los intentos dejan la cuenta y sus datos intactos y la sesión abierta.
- **SC-004**: El 100 % de las solicitudes con la sesión de una cuenta eliminada se rechazan como sesión no válida.
- **SC-005**: Ningún registro de operación de la baja contiene el correo, el identificador de la cuenta, la contraseña ni el token.
- **SC-006**: Una persona con sesión llega a "Eliminar mi cuenta" desde su pantalla de cuenta y completa la baja sin salir de la aplicación. El tiempo que toma queda **Por confirmar** (no se ha medido con usuarios).

## Assumptions

Supuestos fijados por el coordinador del equipo al encargar la especificación, sin ronda de clarificación:

- **Endpoint**: una solicitud autenticada de baja de la cuenta propia que exige reingresar la contraseña. La forma exacta (método, ruta y códigos) se fija en el plan ([research.md](research.md), D1 y D2).
- **Borrado físico e inmediato** de la cuenta, sus ofertas con sus fotos, sus reportes, sus confirmaciones y sus eventos. No queda nada en la base (minimización, Ley 21.719) y no se guarda un registro con el correo.
- **Una cuenta suspendida también puede darse de baja** (derecho de supresión). El riesgo de que se dé de baja y se registre de nuevo con el mismo correo para evadir la suspensión es un **riesgo aceptado**, **Por confirmar** con el equipo.
- **Un moderador puede darse de baja**, aunque sea el último. **Por confirmar** con el equipo: si no queda ningún moderador, las ofertas pendientes no se aprueban hasta que alguien asigne el rol en la base.
- **PWA**: la opción "Eliminar mi cuenta" vive en la pantalla de cuenta (perfil, `/cuenta`), con confirmación por contraseña; cierra la sesión local y vuelve al mapa con un aviso. **Esa pantalla la construye el rediseño visual (ADR-010)**, no esta rama, por decisión del coordinador del 09-12-2026, para no chocar con él. Esta rama entrega la API; el cliente (`apps/web/src/cuenta/baja.ts`) también es del rediseño. FR-011, FR-012, FR-013 y SC-006 se verifican sobre esa pantalla.
- **Esquema**: las claves foráneas de la `0001` ya borran en cascada `oferta`, `reporte`, `confirmacion` y `evento_emisor` al borrar `usuario`, y ponen en nulo `oferta.revisado_por`. No se necesita migración.
- **Respaldos**: la baja no toca los respaldos de R2, que caducan a los 7 días (ADR-007). Esta retención residual hay que declararla en la política de privacidad; el texto lo redacta el equipo (**Por confirmar**).
- **Fuera de alcance**: verificación de correo y recuperación de contraseña (P-31), eliminación de cuentas inactivas (P-43), retiro de una sola foto a pedido (PRD §11) y portabilidad (P-27).
