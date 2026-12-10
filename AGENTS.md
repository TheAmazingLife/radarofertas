# AGENTS.md

Instrucciones para agentes de código que trabajen en este repositorio.

## Qué es el proyecto

RadarOfertas es una PWA comunitaria para publicar y encontrar rebajas presenciales de corta duración en el Gran Concepción. Es el proyecto semestral de Proyecto Informático (Ingeniería Civil Informática, UdeC), hecho por un equipo de seis estudiantes. La fase de diseño está cerrada; ahora se construye el MVP.

Flujo principal: un usuario con cuenta fotografía una rebaja, ubica el local en el mapa y publica. La oferta nace `pendiente`, un moderador (un usuario con rol) la aprueba y recién entonces aparece en el mapa. Cada oferta vive 24 h y una purga cada 30 min la borra junto con su foto.

## Dónde está cada cosa

| Ruta | Contenido |
|---|---|
| `docs/prd/PRD.md` | **Fuente de verdad del producto**: requisitos, reglas de negocio, modelo de datos, alcance del MVP, preguntas abiertas |
| `docs/plan-desarrollo.md` | **Cómo se trabaja hasta E3**: quién hace qué, de quién es cada archivo, contratos entre especificaciones y reglas para integrar |
| `specs/` | Una especificación de Spec Kit por funcionalidad, con su plan y sus tareas |
| `docs/e2/` | **Fuente de verdad del diseño**: presentación de E2 (arquitectura, matriz de decisión, PoC, riesgos), guía y guion |
| `docs/e1/` | SRS de E1. Histórico: donde contradiga a E2 o al PRD, mandan estos |
| `docs/curso/` | Enunciado y rúbricas. Definen qué se evalúa en E3, E4 y E5 |
| `docs/adr/` | Registros de decisiones de arquitectura (ADR) |
| `docs/arquitectura/` | Diagramas C4 y de secuencia |
| `docs/poc/` | Prueba de concepto y sus resultados |
| `apps/web/` | PWA en React + Leaflet, con estilos en Tailwind CSS (ADR-008) |
| `apps/api/` | API en FastAPI (serverless en Vercel) |
| `db/migrations/` | Esquema de PostgreSQL + PostGIS (Supabase). Se aplica en Supabase al hacer el release (ADR-009) |
| `db/seeds/` | Datos sintéticos para la base local y la demostración. Nunca se cargan en Supabase ni en el CI |
| `db/respaldo/` | `respaldar.sh` y `restaurar.sh`: copia de solo datos de `usuario`, `evento_emisor` y `categoria` (ADR-007) y su restauración desde las migraciones |
| `.github/workflows/` | `ci.yml` (integración continua) y `purga-respaldo.yml` (purga cada 30 min, RF-10, y `pg_dump` horario a R2) |

Antes de implementar un requisito, léelo en el PRD. Si el PRD lo marca como "Por confirmar" o lo lista en las preguntas abiertas, pregunta antes de decidir por tu cuenta.

## Restricciones que no se negocian

- **Costo US$ 0.** Solo niveles gratuitos (Vercel Hobby, Supabase Free, Cloudflare R2, GitHub Actions). No agregues servicios pagados ni dependencias que exijan tarjeta. Cuida la cuota de egress de Supabase: las fotos van a R2, no a la base.
- **Ley 21.719 y minimización de datos.** La ley rige desde el 01-12-2026, durante el piloto.
  - De una cuenta solo se guardan el correo y el hash de la contraseña (bcrypt o Argon2). Nada de nombre, RUT, teléfono, edad ni dirección.
  - La posición de quien consulta el mapa no se persiste.
  - No se registran datos personales ni contraseñas en los logs.
- **EXIF borrado en el cliente.** La foto se comprime y se limpia de metadatos en el navegador antes de subirla (WebP en Android, JPEG en iPhone, ≤ 500 KB). El servidor nunca recibe una foto con GPS.
- **Purga ≤ 25 h.** Las consultas públicas excluyen lo vencido; la purga borra físicamente ofertas, votos, reportes y fotos a más tardar 25 h después de la creación.
- **MVP en la semana 13.** Todos los RF Must desplegados y validados con 3 a 5 usuarios antes de E3 (semana 14). Si algo amenaza esa fecha, avisa en vez de ampliar el alcance.

## Convenciones

- Documentación, mensajes de commit y textos de la interfaz en español de Chile. Los identificadores del código pueden ir en inglés o en español; sigue lo que ya exista en el archivo.
- Commits pequeños, uno por cambio coherente. No hagas commit ni push sin que te lo pidan.
- No inventes cifras, mediciones, resultados de pruebas ni resultados de validaciones con usuarios. El curso lo trata como falta a la integridad académica. Si un dato no está en `docs/`, escribe "Por confirmar" o pregunta.
- Cita la fuente cuando escribas un dato en la documentación (por ejemplo, "SRS §4.1" o "E2, lámina 7").
- Cada cambio de diseño respecto del SRS de E1 se registra en el registro de cambios del PRD con su causa. La E4 exige justificar cada uno.
- Las decisiones de arquitectura nuevas van como ADR en `docs/adr/`.

## Comandos

Requisitos: Python 3.12 o superior, Node 22 o superior y Docker (para la base de datos local).

### Entorno local

```bash
docker compose up --build        # PostGIS en :5432, API en :8000 y PWA en :5173; aplica db/migrations
docker compose down -v           # borra el volumen para reaplicar las migraciones
```

### API (`apps/api`)

```bash
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements-dev.txt   # Windows
.venv/bin/python -m pip install -r requirements-dev.txt       # macOS y Linux
cp .env.example .env                       # y completar JWT_SECRET

python -m uvicorn app.main:app --reload    # http://localhost:8000/health
python -m flake8
python -m pytest --cov=app
```

Los tres últimos comandos se corren con el Python del entorno virtual.

`JWT_SECRET` es la clave con que se firman las sesiones: 32 caracteres o más, distinta en cada entorno y nunca en el repositorio. Sin ella la API no emite ni valida sesiones.

`PURGA_TOKEN` y `CRON_SECRET` protegen `/purga`: el workflow de purga llama con el primero y el cron diario de Vercel con el segundo. Sin ninguno de los dos, `/purga` responde 503; con un token que no coincide, 401.

Las pruebas de integración necesitan la base de datos (`docker compose up db`). Si no responde, en local se omiten y Pytest lo informa como "skipped"; en CI fallan.

### PWA (`apps/web`)

```bash
npm install
cp .env.example .env.local
npm run dev        # http://localhost:5173
npm run lint
npm run typecheck
npm test
npm run build      # también verifica los tipos
```

La PWA se escribe en TypeScript (`.ts` y `.tsx`), con `strict` activado.

### Integración continua

`.github/workflows/ci.yml` corre Flake8 y Pytest para la API, y ESLint, la verificación de tipos, Vitest y el build para la PWA, en cada push a `main` y en cada pull request.

La API se prueba contra un PostGIS temporal con las migraciones aplicadas. Después, el paso "Respaldo y restauración" hace una copia con `db/respaldo/respaldar.sh`, la restaura en una base nueva con `restaurar.sh` y comprueba que traiga solo `usuario`, `evento_emisor` y `categoria`, sin ofertas.

`.github/workflows/purga-respaldo.yml` corre a las :17 (purga y respaldo) y a las :47 (solo purga) de cada hora, y se puede lanzar a mano. GitHub ejecuta los `schedule` solo desde `main`, y el workflow falla si faltan sus secretos (`specs/009-purga-respaldo/quickstart.md` §1). GitHub avisa por correo cuando falla.

La protección de `main` (exigir los dos trabajos antes de integrar) todavía no está configurada. El registro de lo que se ha validado está en `specs/006-despliegue-ci/quickstart.md`.

### Producción

Integrar a `main` **no** publica nada. Producción se publica desde la rama `production` (ADR-009):

1. Un release es un pull request `main → production` que integra el dueño de la cuenta de Vercel con *Create a merge commit*. Vercel Hobby solo despliega los commits de su dueño en un repositorio privado.
2. Antes de integrarlo, se aplican en Supabase las migraciones pendientes, en orden (`db/migrations/README.md`). Toda migración debe ser compatible hacia atrás.
3. La vuelta atrás es *Instant Rollback* de Vercel, que devuelve el código pero no la base.

Vercel solo despliega la rama `production` (`git.deploymentEnabled` en el `vercel.json` de cada app, desde el 09-12-2026). Las demás ramas y los pull requests no generan vistas previas, porque Vercel Hobby limita los despliegues por día y ese día se agotó el cupo. Para revisar una rama antes del release, se prueba en local. Si el despliegue de un release queda limitado ("Deployment rate limited"), se relanza desde el panel de Vercel o con su API (`create_deployment` sobre la rama `production`), sin abrir otro pull request; así se hizo con el segundo release.

ADR-009 quedó aceptado por el equipo el 10-12-2026. El primer release (PR #35) se integró el 09-12-2026 con la 007, la 008, la 009 y la PWA instalable (`specs/006-despliegue-ci/quickstart.md`, registro; `db/migrations/README.md`); el segundo (PR #45, merge `a67df86`) llevó las 010 a 012 y el rediseño de ADR-010, sin migraciones, y quedó publicado el mismo día, a las 20:52 UTC, tras relanzar el despliegue a mano (mismo registro).

| Aplicación | Dirección | Proyecto de Vercel |
|---|---|---|
| PWA | <https://radarofertas-web.vercel.app> | `radarofertas-web`, directorio raíz `apps/web` |
| API | <https://radarofertas-api.vercel.app> (`/health` para comprobar que está arriba) | `radarofertas-api`, directorio raíz `apps/api` |

Las variables se cargan en el panel de cada proyecto de Vercel (*Settings → Environment Variables*), nunca en un archivo del repositorio:

- **API**: `DATABASE_URL` (pooler de Supabase, puerto 6543), `JWT_SECRET`, `CORS_ORIGINS` (la dirección de la PWA), `FOTOS_BACKEND=r2`, `FOTOS_URL_BASE` (la dirección pública del bucket), `R2_ENDPOINT_URL`, `R2_BUCKET`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `PURGA_TOKEN` y `CRON_SECRET`. Son secretas `DATABASE_URL`, `JWT_SECRET`, las dos claves de R2 y los dos tokens de la purga (`CRON_SECRET` quedó cargado el 10-12-2026). El proyecto necesita además el acceso a las variables de sistema de Vercel, para que exista `VERCEL`.
- **PWA**: `VITE_API_URL` (la dirección de la API). Vite la incrusta al compilar: cambiarla exige volver a desplegar.

El detalle de cada variable (valor en local, en CI y en producción, y de dónde sale) está en `specs/006-despliegue-ci/contracts/entornos.md`.

### Spec Kit

El trabajo por funcionalidad sigue el flujo de Spec Kit: especificar, planificar, generar tareas e implementar. La constitución está en `.specify/memory/constitution.md` y las especificaciones en `specs/`. Los scripts están en Python y necesitan que `python` esté en la terminal.

El proyecto tiene dos integraciones de Spec Kit instaladas (`.specify/integration.json`), con los mismos pasos pero distinto nombre de invocación:

- **OpenCode** (`.opencode/commands/`): `/speckit.specify`, `/speckit.plan`, `/speckit.tasks` y `/speckit.implement`. Además acepta `/speckit.clarify`, `/speckit.analyze`, `/speckit.checklist`, `/speckit.constitution` y `/speckit.converge`.
- **Claude Code** (`.claude/skills/`, integración predeterminada): los mismos pasos con guion, `/speckit-specify`, `/speckit-plan`, etc.

Usa la invocación del agente con que estés trabajando. Para actualizar Spec Kit: `specify integration upgrade <integración>`.

### Por definir

- Observar una ejecución del cron diario de Vercel (su `CRON_SECRET` quedó cargado el 10-12-2026) y validar una copia real del respaldo: `pg_restore --list`, RTO cronometrado, minutos por ejecución y 168 copias a los 7 días (`specs/009-purga-respaldo/quickstart.md` §4.3 a §4.6). El bucket, el token y los cinco secretos de GitHub quedaron cargados el 10-12-2026.
