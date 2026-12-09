# Implementation Plan: Purga y respaldo

**Branch**: `009-purga-respaldo` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/009-purga-respaldo/spec.md`

## Summary

Cada 30 minutos un workflow de GitHub Actions llama a `POST /purga` de la API con un token. La purga borra físicamente toda oferta con 24 h o más desde su creación (o con `expires_at` pasado), en cualquier estado, junto con sus reportes y confirmaciones (por `on delete cascade`) y su foto; borra los `evento_emisor` de más de 90 días y barre las fotos huérfanas del almacenamiento (RF-10, P-3, P-14, P-39; constitución IV). Una vez por hora, el mismo job hace un `pg_dump` de solo `usuario`, `evento_emisor` y `categoria` a un bucket privado de R2 y borra las copias de más de 7 días (RNF-D-2; ADR-007). Un fallo hace fallar el job y GitHub avisa por correo; una oferta que sigue en la base 40 minutos después de vencer levanta una alerta explícita (RF-10 EX-1).

Enfoque: la lógica vive en `apps/api/app/purga.py` y se prueba con Pytest contra PostGIS; el endpoint es un router nuevo. El workflow solo hace `curl` (purga) y `docker run postgres:17-alpine pg_dump` + `aws s3` (respaldo), para que cada ejecución quepa en un minuto facturable. Sin migración nueva: la fila de la oferta es su propia cola de reintentos. Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API); Bash y YAML de GitHub Actions (workflow y scripts de respaldo)

**Primary Dependencies**: FastAPI, psycopg 3 y boto3, ya instaladas: ninguna dependencia nueva. En el workflow, la imagen `postgres:17-alpine` (por `pg_dump` 17) y la AWS CLI que trae `ubuntu-latest`

**Storage**: PostgreSQL + PostGIS (borra en `oferta`, `reporte`, `confirmacion` y `evento_emisor`); fotos en R2 o disco (`fotos.Almacen`); respaldos en un bucket privado de R2 distinto del de fotos. **Sin migración**: la `0005` no se usa (research D3)

**Testing**: Pytest con la base PostGIS real (fixtures `client`, `bd`, `crear_cuenta`); almacén local en un directorio temporal y un almacén que falla para los reintentos. El respaldo y la restauración se validan con los scripts contra una base local ([quickstart.md](quickstart.md))

**Target Platform**: API serverless en Vercel; workflow en `ubuntu-latest` de GitHub Actions

**Project Type**: API web + automatización (workflow)

**Performance Goals**: cada ejecución del job ≤ 60 s para gastar 1 minuto facturable (research D6; **por confirmar** con ejecuciones reales). Restauración ≤ 30 min (RTO, RNF-D-2)

**Constraints**: ninguna oferta, reporte, confirmación ni foto sobrevive más de 25 h desde su creación (constitución IV); costo US$ 0 (cuota de Actions del repositorio privado, P-21); logs sin datos personales (RNF-M-3); el respaldo nunca contiene `oferta`, `reporte` ni `confirmacion` (ADR-007); no depende de la migración `0004` de la 008 (estado `oculta`)

**Scale/Scope**: ~150 ofertas vivas como máximo (RNF-R-1); 1 endpoint, 1 workflow, 2 scripts

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | GitHub Actions (cuota del repositorio privado, ~1.440 min/mes estimados, research D6), R2 gratuito (< 170 MB de respaldos, 2 operaciones por copia) y cron diario de Vercel Hobby. Sin dependencias nuevas | Cumple, cuota **por confirmar** |
| II. Minimización de datos | El log de la purga y la respuesta solo traen conteos. El respaldo contiene correos y hashes: bucket privado y token limitado a ese bucket (ADR-001, ADR-007) | Cumple |
| III. Fotos limpias | No procesa fotos; solo las borra | No aplica |
| IV. Caducidad y purga ≤ 25 h | Borra por `created_at ≤ now() − 24 h` o `expires_at ≤ now()`, en cualquier estado, cada 30 min, sin intervención humana; el respaldo excluye las ofertas | Cumple |
| V. El PRD manda | P-3, P-14 y P-39 cerradas (§13.5). P-16 sigue como propuesta: el aviso es el correo de fallo de GitHub. Lo no medido queda **por confirmar** | Cumple |
| VI. Alcance acotado | Fuera: panel de ejecuciones, alertas por otros canales, rol de base de datos de solo lectura para el respaldo (research D9) | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/009-purga-respaldo/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Qué borra la purga y qué guarda el respaldo
├── quickstart.md        # Cómo validar y cómo restaurar
├── contracts/
│   ├── purga.openapi.yaml   # POST /purga
│   └── respaldo.md          # Formato, nombre y retención de las copias
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
apps/api/
├── app/config.py               # + purga_token, cron_secret
├── app/fotos.py                # + borrar_varias() y anteriores_a() en ambos backends
├── app/purga.py                # NUEVO: lógica de la purga
├── app/routers/purga.py        # NUEVO: POST /purga (y GET para el cron de Vercel)
├── app/main.py                 # + include_router(purga.router)
├── vercel.json                 # + cron diario de respaldo
├── .env.example                # + PURGA_TOKEN, CRON_SECRET
└── tests/test_purga.py         # NUEVO

db/respaldo/
├── respaldar.sh                # NUEVO: pg_dump de las 3 tablas, subida y retención
└── restaurar.sh                # NUEVO: migraciones + pg_restore en una base limpia

.github/workflows/
└── purga-respaldo.yml          # NUEVO: cron :17 y :47
```

**Structure Decision**: se sigue la estructura existente (`apps/api`, `db/`, `.github/workflows/`). La PWA no cambia.

## Complexity Tracking

| Desvío | Por qué | Alternativa descartada |
|---|---|---|
| `fotos.py` (archivo de la 003) recibe dos métodos | La purga necesita borrar en lote (una sola llamada a R2) y listar las fotos antiguas para barrer huérfanas (contrato `fotos.md`, fila "Purga") | Llamar `borrar()` una por una: hasta ~150 llamadas a R2 por ejecución dentro de una función serverless |
