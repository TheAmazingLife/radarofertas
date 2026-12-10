# Feature Specification: Purga y respaldo

**Feature Branch**: `009-purga-respaldo`

**Created**: 2026-12-07

**Status**: Backlog — no planificada

**Input**: User description: "Caducidad y purga (RF-10) y respaldo horario (RNF-D-2) del PRD. Cada 30 minutos, GitHub Actions invoca la purga de ofertas vencidas; una vez por hora, el mismo job hace el `pg_dump` a un bucket privado de R2, de modo que nada sobreviva más de 25 h después de su creación y el RPO no supere 60 minutos."

**Fuentes**: PRD §4.2 (RF-10 Must; `pg_dump` horario y purga cada 30 min), §5 (RF-10), §5.1 (RF-10 EX-1), §6.2 (RNF-D-1, RNF-D-2), §7 (RB-1), §8.4 (retención), §9.2 (endpoint de purga), §13.5 (P-3, P-14, P-39), §14.2 y §15 C-15; ADR-007 (el respaldo incluye solo lo que persiste); constitución, principios IV y VI; `AGENTS.md` (purga ≤ 25 h). Esta especificación cita los requisitos del PRD y no los reemplaza.

**Contexto**: se escribe el 07-12-2026, al cierre del proyecto, para dejar documentado el alcance Must que no alcanzó a construirse antes de la entrega final del 10-12-2026 (PRD §14.2; informe de E4). El PRD C-15 ya pedía una especificación propia para la purga. No tiene `plan.md` ni `tasks.md`: se generan con `/speckit-plan` y `/speckit-tasks` cuando el equipo priorice el piloto. Las preguntas que tenía se cerraron en el PRD §13.5.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Purga de ofertas vencidas (Priority: P1)

Cada ejecución borra físicamente las ofertas vencidas junto con sus reportes y confirmaciones, y elimina su foto del almacenamiento. Una oferta no sobrevive más de 25 h desde su creación.

**Why this priority**: RF-10 es Must y la constitución lo declara no negociable. Hoy las consultas excluyen lo vencido, pero nada borra: el límite de 25 h no se cumple.

**Independent Test**: crear una oferta con `expires_at` en el pasado, ejecutar la purga y comprobar que no quedan filas ni foto.

**Acceptance Scenarios**:

1. **Given** una oferta con 24 h y 1 s, **When** se consulta el mapa o la lista, **Then** no aparece (RF-10; ya implementado por el filtro de `expires_at`).
2. **Given** una oferta vencida, **When** corre la purga, **Then** se borran la oferta, sus reportes, sus confirmaciones y su foto (RF-10; constitución IV y VI).
3. **Given** una oferta pendiente o rechazada de hace 24 h, **When** corre la purga, **Then** también se borra con su foto (PRD §13.5, P-3).
4. **Given** una oferta de hace 25 h, **When** termina la purga, **Then** no queda ningún registro ni archivo suyo (RF-10; `AGENTS.md`).
5. **Given** una oferta vigente, **When** corre la purga, **Then** no se toca.
6. **Given** eventos de `evento_emisor` de hace 91 días, **When** corre la purga, **Then** se borran; los de 89 días se conservan (PRD §13.5, P-14).

---

### User Story 2 - Respaldo horario a R2 (Priority: P1)

Un `pg_dump` horario guarda en un bucket privado de R2 solo las tablas que persisten: `usuario`, `evento_emisor` y `categoria`. Se conservan siete días de copias y una restauración debe caber en 30 minutos.

**Why this priority**: RNF-D-2 es parte del MVP y Supabase Free no tiene respaldos. Sin esto, un error de la base pierde cuentas, categorías y eventos.

**Independent Test**: ejecutar el job, comprobar el archivo en el bucket privado y cronometrar una restauración.

**Acceptance Scenarios**:

1. **Given** la base en producción, **When** corre el job horario, **Then** queda un `pg_dump` en el bucket privado con `usuario`, `evento_emisor` y `categoria` (RNF-D-2; ADR-007).
2. **Given** copias de siete días, **When** se revisa el bucket, **Then** hay 168 copias y las más antiguas se eliminan (PRD §6.2).
3. **Given** una copia, **When** se restaura en una base limpia, **Then** el proceso tarda 30 minutos o menos (RTO; RNF-D-2).
4. **Given** el respaldo, **When** se inspecciona, **Then** no contiene ofertas, reportes ni confirmaciones (ADR-007).

---

### User Story 3 - Fallas y reintentos (Priority: P2)

Si falla el borrado de una foto o el respaldo, el sistema reintenta en la siguiente ejecución y avisa cuando los fallos se repiten.

**Why this priority**: un fallo silencioso deja datos personales más allá de las 25 h o deja la base sin respaldo; el PRD exige alerta.

**Independent Test**: simular un fallo de R2 y comprobar el reintento y el aviso.

**Acceptance Scenarios**:

1. **Given** una foto que no se pudo borrar, **When** corre la purga siguiente, **Then** se reintenta el borrado (RF-10 EX-1).
2. **Given** tres fallos consecutivos de borrado de una foto, **When** ocurre el tercero, **Then** se emite una alerta (RF-10 EX-1).
3. **Given** un respaldo fallido, **When** falla dos veces seguidas, **Then** se emite una alerta (**propuesta**, P-16).

### Edge Cases

- La purga se ejecuta dos veces seguidas: debe ser idempotente y no fallar por filas ya borradas.
- Una oferta vence y se publica de nuevo con el mismo `id`: no aplica; los `id` no se reutilizan.
- R2 no responde: la oferta ya es invisible por el filtro de `expires_at`; el borrado queda para la siguiente ejecución.
- La base no responde: el job falla y se reintenta. Si la base no responde al empezar, no se borra nada. La foto se borra antes que la fila (research D3): si la base falla entre una cosa y la otra, la fila queda vencida e invisible y la siguiente ejecución la borra. Si falla la foto, la fila no se borra y sirve de cola de reintento. Nunca queda una foto sin una fila que la recuerde.
- El repositorio es privado y la cuota de minutos de Actions es limitada (P-21): una ejecución cada 30 min son 1.440 al mes y debe caber en la cuota; el respaldo corre una vez por hora.
- Un respaldo de 7 días no debe conservar ofertas: si se respaldara `oferta`, la copia rompería el límite de 25 h (ADR-007).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La API DEBE exponer un endpoint de purga protegido con un token, invocable desde GitHub Actions (PRD §9.2).
- **FR-002**: La purga DEBE borrar físicamente las ofertas vencidas y sus reportes y confirmaciones (RF-10; constitución IV).
- **FR-003**: La purga DEBE borrar la foto de cada oferta eliminada, en el backend de almacenamiento que corresponda (`local` o `r2`) (RF-10).
- **FR-004**: La purga DEBE ser idempotente y poder reintentarse sin efectos dobles (RF-10 EX-1).
- **FR-005**: Si falla el borrado de una foto, DEBE reintentarse en la ejecución siguiente; tras tres fallos consecutivos, DEBE emitir una alerta (RF-10 EX-1).
- **FR-006**: Ninguna oferta, reporte, confirmación ni foto DEBE sobrevivir más de 25 h desde su creación (constitución VI; `AGENTS.md`).
- **FR-007**: La purga DEBE correr cada 30 min, de modo que un atraso del cron no acerque el borrado a las 25 h (PRD §13.5, P-39).
- **FR-008**: Un workflow de GitHub Actions DEBE invocar la purga cada 30 min y el respaldo una vez por hora (PRD §4.2; `.github/workflows/`).
- **FR-009**: El respaldo DEBE ser un `pg_dump` horario a un bucket privado de R2, con retención de siete días (RNF-D-2; PRD §6.2).
- **FR-010**: El respaldo DEBE incluir solo `usuario`, `evento_emisor` y `categoria`; NO DEBE incluir `oferta`, `reporte` ni `confirmacion` (ADR-007).
- **FR-011**: La restauración de una copia DEBE caber en 30 minutos o menos y medirse al construir el job (RNF-D-2).
- **FR-012**: El respaldo DEBE alertar si falla dos veces seguidas (**propuesta**, P-16).
- **FR-013**: Las credenciales de R2 y el token de purga DEBEN vivir en los secretos de GitHub Actions, nunca en el repositorio (constitución; `AGENTS.md`).
- **FR-014**: La purga NO DEBE registrar contenido de ofertas, correos ni posiciones en sus logs (RNF-M-3; constitución II).
- **FR-015**: El costo DEBE mantenerse en US$ 0: solo niveles gratuitos de GitHub Actions y R2 (constitución I; P-21).
- **FR-016**: La purga DEBE borrar las ofertas pendientes y rechazadas a las 24 h, igual que las aprobadas, junto con su foto (PRD §13.5, P-3).
- **FR-017**: La purga DEBE borrar los eventos de `evento_emisor` de más de 90 días (PRD §13.5, P-14).

### Key Entities

- **Oferta vencida**: oferta con `expires_at` anterior al momento de la purga, en cualquier estado (`pendiente`, `aprobada`, `rechazada` u `oculta`); se borra con su foto (PRD §13.5, P-3).
- **Copia de respaldo**: archivo `pg_dump` de `usuario`, `evento_emisor` y `categoria`, guardado en un bucket privado con retención de siete días.
- **Ejecución de purga**: registro de cuántas ofertas, fotos y eventos se borraron, sin datos personales.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Tras una ejecución, el 100 % de las ofertas con más de 25 h desde su creación no tiene filas ni foto.
- **SC-002**: Ninguna oferta vigente se borra por error.
- **SC-003**: Existen 168 copias de respaldo con retención de siete días y ninguna contiene ofertas.
- **SC-004**: Una restauración completa tarda 30 minutos o menos (RTO) y la copia más reciente tiene 60 minutos o menos (RPO).
- **SC-005**: Una foto que falla al borrarse se reintenta y, al tercer fallo, genera una alerta.
- **SC-006**: El job corre con la cuota gratuita de Actions y el bucket de R2 no genera cobro.

## Assumptions

- Depende de la 003 (ofertas y fotos) y de la 006 (workflows, secretos y despliegue). El endpoint de purga no existe todavía.
- El PRD C-15 dejó la purga y el respaldo fuera de E3 con una especificación propia pendiente; esta es esa especificación.
- Las preguntas que tenía esta especificación quedaron cerradas en el PRD §13.5: pendientes y rechazadas a las 24 h (P-3), retención de 90 días para `evento_emisor` (P-14) y purga cada 30 min (P-39).
- La frecuencia de respaldo sigue siendo horaria (RNF-D-2; RPO 60 min), independiente de la purga cada 30 min.
- La alarma tras dos fallos de respaldo sigue como **propuesta** de P-16: el PRD no la adoptó.
- La restauración se cronometra al construir el job, no antes (PRD §6.2).
- El bucket de respaldos es distinto del bucket público de fotos y es privado (ADR-007; `specs/006-despliegue-ci/research.md`, D1).
- **Por confirmar** en el plan, no en el PRD: si `pg_dump` desde GitHub Actions alcanza la base de Supabase Free, y si el cron diario de Vercel como respaldo de la purga (PRD §9.2) se mantiene o se descarta.
