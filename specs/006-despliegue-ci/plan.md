# Implementation Plan: Despliegue e integración continua

**Branch**: `006-despliegue-ci` | **Date**: 2026-11-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/006-despliegue-ci/spec.md`

## Summary

La aplicación y la API quedan publicadas en el subdominio gratuito de Vercel, con su base en Supabase y sus fotos en Cloudflare R2, y cada integración a `main` se verifica y se publica sola en cinco minutos o menos. Es la base de la demostración en vivo de la E3: sin esto el flujo solo existe en los computadores del equipo.

Enfoque: dos proyectos de Vercel —uno para la PWA y otro para la API— que ya tienen su `vercel.json`; la base de producción en Supabase `sa-east-1` con el esquema de `db/migrations/`, aplicado con un procedimiento escrito; el bucket de R2 público por `r2.dev`, con clave no adivinable, que la 003 ya consume por `FOTOS_URL_BASE`; el CI que ya existe más la verificación de tipos que trajo esta rama; y `main` protegida con esas dos verificaciones. La purga (RF-10) y el `pg_dump` (RNF-D-2) quedan fuera y se registran como C-15 en el PRD. Las decisiones y sus alternativas están en [research.md](research.md), y lo que se entrega a las demás especificaciones, en [contracts/entornos.md](contracts/entornos.md).

## Technical Context

**Language/Version**: Python 3.12 (API; la versión del CI) y TypeScript 5 con `strict` (PWA); Node 22 para el build de Vite

**Primary Dependencies**: las ya instaladas. No se agrega ninguna dependencia de código: el despliegue usa Vercel, Supabase, Cloudflare R2 y GitHub Actions, que ya están decididos (PRD §9, constitución, "Stack y estándares")

**Storage**: PostgreSQL 17 + PostGIS 3.3.7 en Supabase (verificado el 15-11-2026; el entorno local usa PostGIS 3.5), `sa-east-1` (FR-012; el código ya declara `regions: ["gru1"]` en `apps/api/vercel.json`). Fotos en un bucket de R2 público por `r2.dev` (research D5; [contracts/fotos.md de la 003](../003-publicar-oferta/contracts/fotos.md))

**Testing**: las pruebas que ya existen —Flake8, Pytest con PostGIS, ESLint, `tsc --noEmit`, Vitest y build— corren en el CI y son la puerta de `main`. El despliegue se valida con [quickstart.md](quickstart.md): dirección pública, salud, CORS, tiempo de despliegue y vuelta atrás

**Target Platform**: API serverless en Vercel `gru1`; PWA estática en Vercel; navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`), un proyecto de Vercel por cada uno

**Performance Goals**: un cambio integrado a `main` queda publicado en 5 min o menos, medido (RNF-P-3, SC-003; research D11). El entorno local se levanta en 15 min o menos (RNF-P-1, SC-006)

**Constraints**: costo US$ 0 y ningún servicio con tarjeta (constitución I); nada de credenciales en el repositorio ni en su historial (FR-009); repositorio privado, así que los minutos de Actions y de compilación son un recurso a administrar (P-21); la posición de quien consulta no puede quedar en la URL ni en los registros de la plataforma (constitución II; research D10); solo se editan los archivos de la 006 (plan de desarrollo §4)

**Scale/Scope**: dos proyectos de Vercel, un proyecto de Supabase, un bucket público de R2, un workflow con dos trabajos y dos contratos nuevos para el equipo

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Vercel Hobby, Supabase Free, R2 Free y GitHub Actions, los cuatro ya decididos. No se contrata nada ni se agrega dependencia con tarjeta. El bucket es uno solo y público; el de respaldos llega con el `pg_dump` | Cumple |
| II. Minimización de datos | No se activa reenvío de registros y se deja escrito que la posición no viaja en la URL (research D10). La 005 ya envía la posición en el cuerpo de un `POST` (pull request #8), así que no llega a los registros de la plataforma | Cumple |
| III. Fotos limpias desde el cliente | La API no procesa la foto; solo la guarda en R2. Nada de este plan mueve el procesamiento al servidor | Cumple |
| IV. Caducidad y purga en 25 h o menos | **No se cumple en E3**: la purga (RF-10) se difiere, como ya fija el PRD §14.2. Se mitiga registrando la salida del MVP como C-15 en el §15, que es lo que exige el principio VI (research D1) | Excepción justificada |
| V. El PRD manda y no se inventan datos | Todo dato del proveedor que no está en `docs/` queda "Por confirmar" (D3, D5, D11, D12). Las decisiones nuevas de P-9, P-37 y C-15 se envían a D. Soto para el §13.3 y el §15; no se editan aquí | Cumple |
| VI. Alcance acotado | Purga, respaldo y monitoreo quedan fuera de la línea de corte y escritos como tales. Si algo amenaza el 17, el orden de recorte está en tasks.md | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios. Los dos contratos solo describen entornos y procedimientos; no agregan código ni servicios.

## Project Structure

### Documentation (this feature)

```text
specs/006-despliegue-ci/
├── plan.md              # Este archivo
├── research.md          # Doce decisiones y sus alternativas
├── data-model.md        # Inventario de entornos, variables y secretos
├── quickstart.md        # Cómo se valida el despliegue, paso a paso
├── contracts/
│   ├── entornos.md      # Matriz de variables: local, CI y producción (lo que la 006 entrega al equipo)
│   └── despliegue.md    # Direcciones, flujo de integración, migraciones y vuelta atrás
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
.github/workflows/
└── ci.yml                       # Ya existe. Esta rama agrega `npm run typecheck` en el trabajo de la PWA

apps/api/
├── vercel.json                  # Ya tiene regions: ["gru1"] y el rewrite a /api/index
└── api/index.py                 # Ya expone la app ASGI

apps/web/
└── vercel.json                  # Ya tiene el rewrite a /index.html

db/migrations/
└── README.md                    # NUEVO: procedimiento de aplicación y registro de lo aplicado en producción

docker-compose.yml               # Corregido en el pull request #11: `extensions` en la ruta de búsqueda

AGENTS.md                        # + las direcciones públicas y las variables de cada entorno
```

**Structure Decision**: la 006 es una especificación de infraestructura: casi no escribe código, configura el que ya existe. El plan de desarrollo §4 le asigna `.github/workflows/`, los `vercel.json`, `docker-compose.yml` y la sección de despliegue de `AGENTS.md`; todo lo demás son documentos nuevos dentro de `specs/006-despliegue-ci/`. El único archivo fuera de lo propio es `db/migrations/README.md`, que el §4 comparte (§7) y que por eso se escribe allá y no aquí.

**Lo que esta especificación le entrega a las demás** (plan de desarrollo §5):

- **Las direcciones públicas** de la PWA y de la API, en `AGENTS.md` y en [contracts/despliegue.md](contracts/despliegue.md). Sin ellas nadie puede probar desde un teléfono.
- **La matriz de variables por entorno**, en [contracts/entornos.md](contracts/entornos.md): qué variable va en local, en el CI y en Vercel, cuáles son secretas y cómo se obtiene cada una. Es lo que evita publicar con `FOTOS_BACKEND=local`.
- **`FOTOS_URL_BASE` de producción**: la dirección pública del bucket, que la 003 usa en `url_publica()` y que la 004 y la 005 necesitan para mostrar las fotos.
- **El aviso de CORS**: la lista de orígenes aceptados son dos y no incluye previews (research D6). Si la 005 monta un servidor de desarrollo en otro puerto, hay que agregarlo.
- **El aviso de la posición en la URL** (research D10): ninguna especificación debe mandar coordenadas como parámetros de una solicitud `GET`. La 005 ya lo cumple.
- **El procedimiento de migraciones** en `db/migrations/README.md`: lo aplica M. Figueroa en Supabase y lo registra en la tabla del mismo archivo.

**Orden de entrega**:

1. Documentos: contratos, modelo y guía de validación (este plan).
2. Cuentas y proyectos: Vercel ×2, bucket de R2 y variables de entorno (M. Figueroa).
3. Migraciones aplicadas en Supabase y registradas.
4. `main` protegida y primera medición del despliegue.
5. `AGENTS.md` actualizado con las direcciones y la matriz de variables.
6. C-15 en el PRD §15 (D. Soto).

## Complexity Tracking

> **Solo se llena si la comprobación de la constitución tiene violaciones que justificar.**

| Violación | Por qué es necesaria | Alternativa más simple descartada |
|---|---|---|
| IV. La purga (RF-10) no se construye en E3 | El flujo principal desplegado es lo que la E3 evalúa y lo que la línea de corte del PRD §14.2 compromete; la purga exige endpoint propio, borrado en R2 y workflow horario, y no cabe en los dos días que quedan | Construir una purga mínima obliga a tocar el endpoint de la 003 y el almacenamiento de fotos con la fecha encima, y arriesga la demostración. Se acepta el riesgo, se dice en E3 y se registra como C-15 |
