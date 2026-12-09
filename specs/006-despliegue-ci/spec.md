# Feature Specification: Despliegue e integración continua

**Feature Branch**: `006-despliegue-ci`

**Created**: 2026-11-12

**Status**: Implementada; el despliegue del 17-11-2026 está registrado en `quickstart.md` e integrado a `main` el 09-12-2026 (pull request #18)

**Input**: User description: "Despliegue y CI. El equipo necesita que la aplicación y la API estén publicadas en internet con su base de datos y su almacenamiento de fotos, todo en niveles gratuitos, y que cada cambio integrado a main se verifique y se despliegue solo. Es la base de la demostración en vivo de E3."

**Fuentes**: PRD §6.2 (RNF-D-1), §6.3 (RNF-S-3), §6.7 (RNF-P-1, RNF-P-3), §9.2, §10 y §10.1; constitución, principio I. Esta especificación cita los requisitos del PRD y no los reemplaza.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - La aplicación está publicada (Priority: P1)

Cualquier persona abre una dirección pública desde su teléfono y carga la aplicación, que se comunica con la API y esta con la base de datos de producción.

**Why this priority**: la E3 exige software en ejecución y la validación de uso necesita teléfonos reales; sin esto solo existe en los computadores del equipo.

**Independent Test**: abrir la dirección pública en un teléfono con datos móviles y comprobar que carga el mapa y que la API responde su chequeo de salud.

**Acceptance Scenarios**:

1. **Given** la dirección pública de la aplicación, **When** una persona la abre en su teléfono, **Then** carga por HTTPS y muestra el mapa.
2. **Given** la API publicada, **When** se consulta su chequeo de salud, **Then** responde correctamente sin consultar la base de datos (RNF-D-1).
3. **Given** la base de datos de producción recién creada, **When** se aplican las migraciones, **Then** queda con el mismo esquema que el entorno local.
4. **Given** la aplicación publicada, **When** llama a la API, **Then** la llamada se acepta; desde otro origen no autorizado, se rechaza.

---

### User Story 2 - Cada cambio se verifica y se despliega solo (Priority: P1)

Un integrante abre un pull request, ve si pasa las verificaciones y, al integrarlo a `main`, el cambio queda publicado sin pasos manuales.

**Why this priority**: seis personas integran en paralelo durante cinco días; sin esto `main` se rompe y nadie se entera. La E3 además evalúa la integración continua funcionando.

**Independent Test**: abrir un pull request con un error de lint y otro correcto; integrar el correcto y medir cuánto tarda en estar publicado.

**Acceptance Scenarios**:

1. **Given** un pull request, **When** se abre o se actualiza, **Then** corren el lint, las pruebas y la compilación de la aplicación y de la API, y el resultado se ve en el pull request (RNF-M-2).
2. **Given** un pull request con una verificación fallida, **When** se intenta integrar, **Then** `main` queda protegida: no se puede integrar.
3. **Given** un cambio integrado a `main`, **When** pasan 5 minutos, **Then** está publicado en producción (RNF-P-3).

---

### User Story 3 - Los secretos y los costos están bajo control (Priority: P1)

El equipo tiene sus credenciales fuera del repositorio y puede comprobar que ningún servicio genera costo.

**Why this priority**: costo US$ 0 es una restricción no negociable (constitución I) y una credencial filtrada en un repositorio compromete los datos de las cuentas.

**Independent Test**: revisar el repositorio en busca de credenciales y los paneles de facturación de cada proveedor.

**Acceptance Scenarios**:

1. **Given** el repositorio, **When** se revisa su contenido y su historial, **Then** no contiene ninguna credencial; solo archivos de ejemplo sin valores reales.
2. **Given** los servicios contratados, **When** se revisan sus paneles, **Then** todos están en su nivel gratuito y sin tarjeta asociada.
3. **Given** un integrante nuevo, **When** sigue la documentación, **Then** sabe qué variables de entorno necesita y dónde se configuran.

---

### User Story 4 - El entorno local funciona en cualquier sistema (Priority: P2)

Un integrante levanta la API y la base de datos en su computador, en Windows, macOS o Linux, sin cuentas en la nube.

**Why this priority**: el `docker-compose` y la migración de la base común no se han probado (se escribieron en una máquina sin Docker); hay que verificarlos antes de que el equipo dependa de ellos.

**Independent Test**: en una máquina limpia, seguir la documentación y medir el tiempo hasta que la API responde.

**Acceptance Scenarios**:

1. **Given** una máquina con los requisitos instalados, **When** se sigue la documentación, **Then** la API y la base de datos quedan arriba en 15 minutos o menos, con el esquema aplicado (RNF-P-1).

### Edge Cases

- Un despliegue que falla a medias: producción sigue con la versión anterior.
- Una migración que falla en producción: se detecta antes de que la API nueva quede publicada.
- El proyecto de base de datos se pausa por inactividad (R-13): mientras no exista el trabajo horario de purga, hay que vigilarlo a mano.
- Se agota una cuota gratuita: el servicio se detiene en vez de cobrar.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: La aplicación y la API DEBEN estar publicadas en direcciones públicas, por HTTPS (RNF-S-3).
- **FR-002**: Todo servicio usado DEBE estar en su nivel gratuito y no exigir tarjeta (constitución I; PRD §10).
- **FR-003**: DEBE existir una base de datos de producción con el esquema de las migraciones del repositorio, y un procedimiento documentado para aplicar migraciones nuevas.
- **FR-004**: DEBE existir un almacenamiento de objetos para las fotos, separado de la base de datos (constitución I).
- **FR-005**: La API DEBE aceptar llamadas desde la aplicación publicada y desde el entorno local, y rechazar otros orígenes.
- **FR-006**: Cada pull request y cada integración a `main` DEBE ejecutar el lint, las pruebas y la compilación de ambas partes (RNF-M-2).
- **FR-007**: `main` DEBE estar protegida: no se integra un cambio con verificaciones fallidas.
- **FR-008**: Un cambio integrado a `main` DEBE quedar publicado en 5 minutos o menos, sin pasos manuales (RNF-P-3).
- **FR-009**: Ninguna credencial DEBE estar en el repositorio; las variables de entorno necesarias DEBEN estar documentadas con archivos de ejemplo.
- **FR-010**: El entorno local DEBE levantarse en Windows, macOS y Linux en 15 minutos o menos siguiendo la documentación (RNF-P-1).
- **FR-011**: La documentación de comandos (`AGENTS.md`) DEBE actualizarse con el despliegue y las direcciones públicas.
- **FR-012**: La base de datos de producción DEBE crearse en la región de São Paulo, por latencia (P-8, decidida el 12-11-2026). Queda pendiente confirmar que el acuerdo de tratamiento de datos del proveedor cubre la transferencia internacional (Ley 21.719).
- **FR-013**: El repositorio es privado (P-21, decidida el 15-11-2026; PRD §13.3). La cuota de minutos de la integración continua se administra con ese supuesto y se invita a quien necesite acceso.

### Key Entities

- **Entorno de producción**: aplicación, API, base de datos y almacenamiento de fotos publicados.
- **Entorno local**: API y base de datos en el computador de cada integrante, con datos sintéticos.
- **Secretos**: credenciales de la base de datos y del almacenamiento; viven en la configuración de cada proveedor, nunca en el repositorio.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: La aplicación carga desde un teléfono con datos móviles en la dirección pública.
- **SC-002**: El 100 % de los pull requests muestra el resultado de sus verificaciones antes de integrarse.
- **SC-003**: Un cambio integrado a `main` está publicado en 5 minutos o menos (RNF-P-3).
- **SC-004**: La facturación de todos los proveedores es US$ 0 (PRD §3.2).
- **SC-005**: El repositorio y su historial no contienen credenciales.
- **SC-006**: El entorno local se levanta en 15 minutos o menos en una máquina limpia (RNF-P-1).

## Assumptions

- Los proveedores son los decididos en el PRD §9 (Vercel, Supabase, Cloudflare R2, GitHub Actions); esta especificación no los reabre.
- La base común ya tiene un flujo de integración continua y una configuración de despliegue de la API que no se han probado en la nube; verificarlos es parte de este trabajo.
- **Quedan para después de E3** (PRD §14.2): la purga horaria (RF-10), el respaldo `pg_dump` (RNF-D-2) y el monitoreo de disponibilidad (RNF-D-1).
- Crear las cuentas en los proveedores lo hace un integrante del equipo; un agente no puede hacerlo. El PRD asigna la infraestructura a M. Figueroa (§14).
- La versión de PostgreSQL del entorno local se iguala a la del proyecto de producción cuando este se cree.
- Se usa el subdominio gratuito del proveedor; el dominio propio es un Could (PRD §4.3).
