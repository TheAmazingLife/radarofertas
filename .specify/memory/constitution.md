# Constitución de RadarOfertas

RadarOfertas es una PWA comunitaria para publicar y encontrar rebajas presenciales de corta duración en el Gran Concepción. Esta constitución fija lo que ninguna especificación, plan ni tarea puede contradecir. El detalle del producto está en `docs/prd/PRD.md` y las instrucciones para agentes en `AGENTS.md`.

## Principios

### I. Costo US$ 0

Solo se usan niveles gratuitos: Vercel Hobby, Supabase Free, Cloudflare R2 y GitHub Actions. Ningún plan puede agregar un servicio pagado ni una dependencia que exija tarjeta. Las fotos van a R2 y nunca a la base de datos, para cuidar la cuota de egress de Supabase.

Razón: el proyecto no tiene presupuesto durante el semestre ni después (PRD §10).

### II. Minimización de datos personales

- De una cuenta se guardan solo el correo y el hash de la contraseña (bcrypt o Argon2). Nunca nombre, RUT, teléfono, edad ni dirección.
- La posición de quien consulta el mapa no se persiste: no va a la base de datos, a los logs ni a la URL de las solicitudes.
- Los logs no contienen datos personales ni contraseñas.

Razón: la Ley 21.719 rige desde el 01-12-2026, durante el piloto (PRD §11).

### III. Fotos limpias desde el cliente

La foto se comprime y se limpia de metadatos EXIF en el navegador antes de subirla: WebP en Android, JPEG en iPhone, 500 KB como máximo. El servidor nunca recibe una foto con GPS. Ninguna tarea puede mover este procesamiento al servidor.

Razón: una foto tomada en la casa o el trabajo revelaría la ubicación de quien publica (PRD RF-1, RNF-S-4).

### IV. Caducidad y purga en 25 h o menos

Toda consulta pública excluye las ofertas vencidas. La purga borra físicamente las ofertas, sus reportes, sus confirmaciones y sus fotos a más tardar 25 h después de la creación, sin intervención humana.

Razón: las rebajas duran horas; la información obsoleta es parte del problema que el producto resuelve (PRD RF-10, RB-1).

### V. El PRD manda y no se inventan datos

- Antes de especificar o implementar un requisito, se lee en el PRD. Si el PRD lo marca "Por confirmar" o lo lista entre las preguntas abiertas (P-n), se pregunta al equipo; no se decide por cuenta propia.
- No se inventan cifras, mediciones, resultados de pruebas ni resultados de validaciones con usuarios. Si un dato no está en `docs/`, se escribe "Por confirmar".
- Todo dato que se escriba en la documentación cita su fuente.

Razón: el curso trata un dato inventado como falta a la integridad académica.

### VI. Alcance acotado por el calendario

El alcance lo fija la línea de corte del PRD (§14.2). Si una tarea amenaza una fecha de entrega, se avisa y se recorta; no se amplía el alcance. Sacar un requisito Must del MVP se anota en el registro de cambios del PRD con su causa.

Razón: las entregas del curso son fijas y la E3 evalúa los criterios de reducción de alcance.

## Stack y estándares de calidad

- **Stack decidido** (PRD §9): PWA en React + Leaflet con Leaflet.markercluster; API en FastAPI, serverless en Vercel y sin estado; PostgreSQL + PostGIS en Supabase; fotos y respaldos en Cloudflare R2; purga y respaldo desde GitHub Actions. Cambiarlo exige un ADR.
- **Estructura**: `apps/web`, `apps/api`, `db/migrations`, `db/seeds`, `.github/workflows`.
- **Seguridad**: todas las consultas SQL van parametrizadas y todos los campos de entrada se validan por esquema (RNF-S-5). La API consulta el estado de la cuenta en cada publicación.
- **Calidad**: cero errores de lint (ESLint, Flake8) y pruebas en verde en CI antes de integrar. La lógica de negocio y los cálculos apuntan a 75 % de cobertura (RNF-M-1).
- **Observabilidad**: cada solicitud a la API deja una línea JSON con identificador, ruta, código y latencia, sin datos sensibles (RNF-M-3).
- **Entorno local**: se levanta con Docker Compose (API + PostGIS), sin cuentas en la nube (RNF-P-1).

## Flujo de trabajo

- Documentación, mensajes de commit y textos de la interfaz van en español de Chile. Los identificadores del código siguen lo que ya exista en el archivo.
- Cada funcionalidad tiene su especificación en `specs/` y su rama. Las especificaciones citan los RF, RNF y RB del PRD en vez de reescribirlos.
- Commits pequeños, uno por cambio coherente. Los agentes no hacen commit ni push sin que se les pida.
- Lo que varias ramas comparten (esquema de la base de datos, contrato de la API, estructura del proyecto) se integra a `main` antes de dividir el trabajo.
- Las decisiones de arquitectura nuevas se registran como ADR en `docs/adr/`. Cada cambio de diseño respecto del SRS de E1 se anota en el registro de cambios del PRD con su causa.

## Gobernanza

Esta constitución prevalece sobre especificaciones, planes y tareas: si uno la contradice, se corrige ese documento, no la constitución. Ante una contradicción entre la constitución y el PRD, se avisa al equipo y se resuelve en ambos.

Se enmienda por acuerdo del equipo, con el cambio y su causa en el mensaje de commit. La versión sigue el versionado semántico: mayor si se elimina o redefine un principio, menor si se agrega un principio o una sección, parche si solo cambia la redacción.

Toda revisión de código verifica que el cambio cumpla los seis principios.

**Versión**: 1.0.0 | **Ratificada**: 2026-11-12 | **Última enmienda**: 2026-11-12
