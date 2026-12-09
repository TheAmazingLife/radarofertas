# Feature Specification: Reportes, advertencias y límites por cuenta

**Feature Branch**: `008-reportes-control-cuenta`

**Created**: 2026-12-07

**Status**: Implementada e integrada a `main` (PR #26, 09-12-2026). Pendiente: recorrido en navegador (T018) y aplicar la migración `0004` en Supabase en el próximo release (ADR-009)

**Input**: User description: "Reporte y ocultamiento (RF-9), límite de publicaciones por cuenta (RF-11) y advertencias con suspensión (RF-13) del PRD. Un usuario con cuenta reporta ofertas; las ofertas con tres reportes independientes dejan de mostrarse; cada cuenta tiene un tope de publicaciones y puede ser suspendida por acumular advertencias."

**Fuentes**: PRD §4.2 (RF-9, RF-11 y RF-13 Must), §5 (los tres requisitos), §5.1, §6.3 (RNF-S-2), §7 (RB-2, RB-5, RB-6, RB-7), §8 (modelo `reporte`, `confirmacion`, `evento_emisor`), §13.4 (ventana de RF-11) y §13.5 (P-3, P-4, P-12, P-13, P-14, P-33, P-34, P-39); ADR-003 (la cuenta se pide para escribir). Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: se escribe el 07-12-2026, al cierre del proyecto, para dejar documentado el alcance Must que no alcanzó a construirse antes de la entrega final del 10-12-2026 (PRD §14.2; informe de E4). El 09-12-2026 el equipo decidió construirla antes de la entrega: se planificó ([plan.md](plan.md), [research.md](research.md), [tasks.md](tasks.md)) y se implementó en el PR #26. Las preguntas que tenía se cerraron en el PRD §13.5; las decisiones de plan están en research.md.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Reportar una oferta (Priority: P1)

Un usuario con cuenta reporta una oferta por un motivo de la lista. Una misma cuenta no puede reportar dos veces la misma oferta. Cuando tres cuentas distintas la reportan, la oferta deja de aparecer en el mapa, la lista y la ficha.

**Why this priority**: RF-9 es Must y es el control comunitario que sostiene la calidad del contenido. Sin él, una oferta falsa sigue visible hasta que vence.

**Independent Test**: con tres cuentas distintas reportar la misma oferta y comprobar que desaparece de todas las consultas.

**Acceptance Scenarios**:

1. **Given** una oferta aprobada y vigente, **When** un usuario con cuenta la reporta por "agotada", "precio falso", "spam" o "contenido inapropiado", **Then** el reporte queda registrado (RF-9).
2. **Given** dos reportes de cuentas distintas, **When** una tercera cuenta distinta reporta, **Then** la oferta deja de aparecer en cualquier consulta (RF-9; RB-2).
3. **Given** un usuario que ya reportó una oferta, **When** vuelve a reportarla, **Then** el segundo reporte se rechaza y no cuenta (RF-9 EX-1).
4. **Given** una oferta reportada por contenido inapropiado o ilegal, **When** se registra el primer reporte, **Then** la oferta se oculta de inmediato y la suspensión de quien la publicó queda pendiente de la revisión de un moderador (RB-5, modificada; PRD §13.5).
5. **Given** una oferta ya oculta, **When** cualquier persona consulta el mapa, la lista o la ficha, **Then** no aparece (RB-2, RB-9).

---

### User Story 2 - Límite de publicaciones por cuenta (Priority: P1)

Una cuenta puede publicar hasta tres ofertas en diez minutos. La cuarta recibe un rechazo con el tiempo que falta para poder publicar de nuevo. Una cuenta suspendida no puede publicar.

**Why this priority**: RF-11 es Must y protege el mapa de ráfagas de spam de una sola cuenta; RNF-S-2 exige la ventana deslizante.

**Independent Test**: publicar cuatro ofertas seguidas con la misma cuenta y comprobar el 429 y el tiempo de espera; repetir con una cuenta suspendida y comprobar el 403.

**Acceptance Scenarios**:

1. **Given** tres publicaciones de la misma cuenta dentro de los diez minutos, **When** intenta la cuarta, **Then** recibe HTTP 429 con el tiempo restante (RF-11; RNF-S-2).
2. **Given** una cuenta que alcanzó el límite, **When** pasan diez minutos desde su primera publicación, **Then** la siguiente publicación se acepta (RF-11).
3. **Given** una cuenta suspendida, **When** intenta publicar, **Then** recibe HTTP 403 aunque su sesión siga vigente (RF-11 EX-1; PRD §6.3).

---

### User Story 3 - Advertencias y suspensión (Priority: P2)

Cada oferta propia ocultada por reportes suma una advertencia, salvo los reportes "agotada". Las advertencias se cuentan en una ventana deslizante de 24 h. Con dos advertencias la persona recibe un aviso en la aplicación; con la tercera se le suspende la capacidad de publicar por 7 días.

**Why this priority**: RF-13 es Must y da consecuencia al reporte. Depende de RF-9 y del aviso en la aplicación, que el PRD fijó en §13.5 (P-33).

**Independent Test**: ocultar tres ofertas de una misma cuenta por reportes de distinto tipo y comprobar las advertencias y la suspensión.

**Acceptance Scenarios**:

1. **Given** una oferta propia ocultada por reportes que no son "agotada", **When** se oculta, **Then** la cuenta suma una advertencia (RB-7).
2. **Given** una oferta propia ocultada solo por reportes "agotada", **When** se oculta, **Then** la cuenta no suma advertencia (RB-7).
3. **Given** dos advertencias dentro de las últimas 24 h, **When** se registra la segunda, **Then** la persona ve el aviso en la aplicación (PRD §13.5, P-33).
4. **Given** dos advertencias, **When** se oculta una tercera oferta propia, **Then** la cuenta queda suspendida para publicar durante 7 días (RF-13; RB-7; PRD §13.5).
5. **Given** una cuenta suspendida, **When** intenta publicar, **Then** recibe HTTP 403 (RF-11 EX-1).
6. **Given** una cuenta suspendida, **When** pasan los 7 días, **Then** la suspensión se levanta sola y puede publicar de nuevo (PRD §13.5, P-13).

### Edge Cases

- Dos reportes llegan al mismo tiempo y no deben perder la cuenta: el contador se actualiza de forma atómica (`UPDATE … SET n = n + 1 … RETURNING n`) (PRD §5.1; Guía E2 C2).
- Un usuario reporta su propia oferta: se decide en el plan; el PRD no lo prohíbe.
- La oferta vence entre el segundo y el tercer reporte: el tercer reporte no debe reabrir ni resucitar la oferta.
- La ventana de RF-11 (10 min) y la de RF-13 (24 h) son deslizantes y se calculan sobre marcas de tiempo: no dependen de la zona horaria ni se reinician a medianoche (PRD §13.4, §13.5).
- Un reporte de contenido inapropiado oculta la oferta de inmediato, pero la suspensión de quien publicó necesita la revisión de un moderador; si el moderador no la aplica, la cuenta sigue habilitada (PRD §13.5, P-34).
- La cuenta se suspende con un JWT vigente: la API consulta el estado en cada publicación (PRD §6.3).
- Un reporte por contenido inapropiado y otro por "agotada": solo el primero puede sumar advertencia (RB-7).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Reportar DEBE exigir una cuenta con sesión activa (ADR-003).
- **FR-002**: Los motivos de reporte DEBEN ser exactamente "agotada", "precio falso", "spam" y "contenido inapropiado" (RF-9).
- **FR-003**: Una cuenta NO DEBE poder reportar dos veces la misma oferta; el duplicado se rechaza y no suma (RF-9 EX-1; la unicidad la da la PK compuesta).
- **FR-004**: Tres reportes de cuentas distintas DEBEN ocultar la oferta de todas las consultas públicas (RF-9; RB-2).
- **FR-005**: Un reporte por contenido inapropiado o ilegal DEBE ocultar la oferta de inmediato; la suspensión de quien la publicó queda a la revisión de un moderador (RB-5, modificada; PRD §13.5, P-34).
- **FR-006**: El sistema DEBE representar la oferta ocultada con un estado `oculta`, distinto de `rechazada`, y las consultas públicas DEBEN excluirla (RB-2, RB-9; PRD §13.5, P-4).
- **FR-007**: Cada oferta propia ocultada por reportes DEBE sumar una advertencia, salvo cuando todos los reportes son "agotada" (RB-7).
- **FR-008**: Las advertencias DEBEN contarse en una ventana deslizante de 24 h (RF-13; PRD §13.5, P-12).
- **FR-009**: Con dos advertencias el sistema DEBE avisar a la persona en la aplicación y con la tercera suspender su capacidad de publicar por 7 días (RF-13; PRD §13.5, P-13 y P-33).
- **FR-010**: La cuenta suspendida DEBE recibir HTTP 403 al publicar, aunque su JWT siga vigente (RF-11 EX-1; PRD §6.3).
- **FR-011**: Una cuenta NO DEBE superar tres publicaciones en una ventana deslizante de 10 min (RF-11; RB-6; RNF-S-2; PRD §13.4).
- **FR-012**: La cuarta publicación dentro de la ventana DEBE recibir HTTP 429 con el tiempo restante (RF-11).
- **FR-013**: Pasada la ventana desde la primera publicación, la siguiente DEBE aceptarse (RF-11).
- **FR-014**: Los eventos de publicación, advertencia y suspensión DEBEN registrarse en `evento_emisor`, sin el contenido de la oferta, y purgarse a los 90 días (PRD §8; §13.5, P-14).
- **FR-015**: Ni los reportes ni los eventos DEBEN exponer la identidad de quien reportó en las consultas públicas (constitución II).
- **FR-016**: Los contadores de reportes DEBEN actualizarse de forma atómica para no perder reportes concurrentes (PRD §5.1).
- **FR-017**: Quien publica DEBE recibir el aviso en la aplicación, sin vista "Mis ofertas" ni motivo de rechazo; un rechazo del moderador NO DEBE sumar advertencia (PRD §13.5, P-33).
  - *Nota del 09-12-2026*: P-33 se reabrió en lo de la vista propia. La especificación [012](../012-mis-publicaciones/spec.md) agrega "Mis publicaciones" (`GET /cuenta/ofertas`, PR #40; la pantalla es del rediseño de ADR-010, sin integrar). Lo demás de esta FR sigue vigente: no hay motivo de rechazo y el rechazo no suma advertencia (PRD §13.5, C-22).

### Key Entities

- **Reporte**: una fila por cuenta y oferta, con el motivo y la fecha. La PK compuesta impide duplicados.
- **Evento emisor**: publicación, advertencia o suspensión de una cuenta, con `user_id` y `created_at`. No guarda el contenido de la oferta.
- **Cuenta**: correo, hash, rol y estado (`activo` / `suspendido`). No se agregan datos personales (RNF-S-1).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Con tres reportes de cuentas distintas, la oferta deja de aparecer en el 100 % de las consultas.
- **SC-002**: Un reporte duplicado de la misma cuenta se rechaza en el 100 % de los intentos y no altera el contador.
- **SC-003**: Una ráfaga de 20 publicaciones concurrentes de una cuenta deja 3 aceptadas y 17 con HTTP 429 (RNF-S-2; TC-08).
- **SC-004**: Una cuenta con tres ofertas ocultadas por reportes que no son "agotada" queda suspendida y recibe 403 al publicar.
- **SC-005**: Las ofertas ocultadas solo por reportes "agotada" no suman advertencias en el 100 % de los casos.
- **SC-006**: Ninguna respuesta pública ni registro de operación identifica a quien reportó.
- **SC-007**: Una cuenta suspendida recupera la capacidad de publicar al cumplirse los 7 días, sin intervención manual.
- **SC-008**: Quien publica ve el aviso de advertencias o suspensión en la aplicación, y un rechazo del moderador no altera su contador.

## Assumptions

- Depende de la 001 (cuenta y estado), de la 003 (publicación y `evento_emisor` de publicación) y de la 004 (aprobación). La 003 ya registra el evento de publicación para que RF-11 se apoye en él.
- La 003 dejó explícitamente fuera RF-11 y RF-13, y la 005 dejó fuera el ocultamiento; esta especificación es el destino natural de esos recortes (PRD §14.2).
- Las preguntas que tenía esta especificación quedaron cerradas en el PRD §13.5: estado `oculta` (P-4), ventana de 24 h (P-12), suspensión de 7 días (P-13), retención de 90 días (P-14), aviso en la app y rechazo sin advertencia (P-33) y revisión del moderador antes de suspender por contenido inapropiado (P-34).
- La ventana de RF-11 quedó resuelta en el PRD §13.4: 10 min deslizantes.
- Lo que quedaba para el plan se decidió en [research.md](research.md): la migración `0004` amplía el check de `estado` con `oculta` (D1); la suspensión se guarda como evento con duración de 7 días (D7); el aviso se muestra en Publicar a partir de `/auth/yo` (D9).
- El límite de 60 consultas por minuto por IP (RNF-S-6) es otra medida, ya adoptada en ADR-003, y no forma parte de esta especificación.
