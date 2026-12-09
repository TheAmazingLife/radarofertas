# Implementation Plan: Confirmación "Sigue disponible" (RF-8)

**Branch**: `010-confirmaciones` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/010-should-sprint-3/spec.md`, **solo la Historia 2**

## Summary

Un usuario con cuenta toca "Sigue disponible" en la ficha de una oferta aprobada y vigente, y el contador sube en uno; un segundo voto de la misma cuenta se rechaza (RF-8). Sin sesión, la ficha lleva a ingresar (ADR-003).

Enfoque: sin migración. La tabla `confirmacion` ya existe en la `0001`, con PK (`user_id`, `oferta_id`) que impide el voto repetido y `on delete cascade` hacia `oferta`, así que la purga de la 009 ya la borra. El contador no se guarda: es `count(*)` sobre `confirmacion` al consultar. Un router nuevo, `confirmaciones.py`, expone `POST /ofertas/{id}/confirmaciones` (con sesión) y `GET /ofertas/{id}/confirmaciones` (sin cuenta; con sesión dice además si la cuenta ya confirmó). En la PWA, un componente nuevo `ficha/Confirmar.tsx` que `Ficha.tsx` solo monta. Las decisiones están en [research.md](research.md).

**Fuera de este plan**: la Historia 1 (RF-6) y la Historia 3 (RF-12). Las construye en el cliente el rediseño de ADR-010, en otra rama (spec, "Alcance del plan").

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 (API). React 18, React Router, `lucide-react` y Tailwind (PWA, ADR-008). Ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS. Sin migración: `confirmacion` de la `0001` tal como está (research D1). La `0005` queda libre

**Testing**: Pytest de integración contra PostGIS (fixtures `client`, `bd`, `crear_cuenta`); en este equipo no hay Docker, así que la integración se valida en el CI. Vitest para el cliente de la PWA

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: el PRD no fija metas para RF-8. El conteo recorre `confirmacion`, que no tiene índice por `oferta_id` (la PK empieza por `user_id`); con la purga de 24 h la tabla es pequeña (P-11 menciona 600 confirmaciones como máximo, cifra sin origen). Latencia **por confirmar**

**Constraints**: una cuenta, un voto (PK); sin datos personales nuevos y sin identidad de quien confirma en respuestas o logs (constitución II); solo ofertas `aprobada` y vigentes (constitución IV); no editar `consultas.py` (005/007) ni más que el montaje en `Ficha.tsx`, que el rediseño de ADR-010 está cambiando

**Scale/Scope**: un router nuevo y su registro en `main.py`; en la PWA, un cliente y un componente nuevos y dos líneas en `Ficha.tsx`

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. Una consulta más por ficha abierta, dentro de Vercel Hobby y Supabase Free | Cumple |
| II. Minimización de datos | `confirmacion` ya existía y guarda solo cuenta, oferta y fecha. Las respuestas dan el número de confirmaciones y, a la propia cuenta, si ya confirmó; nunca quién confirmó. Los logs no llevan ids de cuenta | Cumple |
| III. Fotos limpias | No se procesan fotos | No aplica |
| IV. Caducidad y purga | Solo se confirman y cuentan ofertas `aprobada` y vigentes; confirmar no cambia `expires_at`. La purga de la 009 borra `confirmacion` por cascada (`apps/api/app/purga.py`, paso 3; `test_purga.py`) | Cumple |
| V. El PRD manda | RF-8, §8.2 (`confirma`) y ADR-003 tal como están. Lo que el PRD no dice (autoconfirmación, cuentas suspendidas, presentación) se registra como supuesto en la spec y en research.md. Las mediciones quedan **por confirmar** | Cumple |
| VI. Alcance acotado | Solo RF-8. Sin distinción visual de ofertas muy confirmadas (Could, PRD §4.3), sin contador en el mapa ni en la lista, sin retirar el voto | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/010-should-sprint-3/
├── spec.md
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── confirmaciones.openapi.yaml
└── tasks.md
```

### Source Code (repository root)

```text
apps/api/
├── app/routers/confirmaciones.py      # POST y GET /ofertas/{id}/confirmaciones
├── app/main.py                        # registra confirmaciones.router
└── tests/test_confirmaciones.py

apps/web/src/ficha/
├── confirmaciones.ts(+test)           # cliente y texto del contador
├── Confirmar.tsx                      # botón "Sigue disponible" y contador
└── Ficha.tsx                          # solo monta <Confirmar />
```

**Structure Decision**: estructura existente, con archivos nuevos. La confirmación va en un router propio, como el reporte de la 008, para no editar `consultas.py` (005/007). La ficha no cambia su contrato (`GET /ofertas/{id}`): el contador se pide aparte, así el rediseño de ADR-010 puede cambiar `Ficha.tsx` y `ficha/api.ts` sin chocar con esta rama (research D2).

## Complexity Tracking

Sin violaciones de la constitución que justificar.
