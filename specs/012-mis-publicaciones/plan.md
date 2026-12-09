# Implementation Plan: Mis publicaciones (API)

**Branch**: `012-mis-publicaciones` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/012-mis-publicaciones/spec.md`

## Summary

Una ruta autenticada, `GET /cuenta/ofertas`, que devuelve las ofertas de la cuenta de la sesión en cualquier estado, creadas hace menos de 25 h, de la más reciente a la más antigua. Cada oferta trae su estado, si espera la revisión de un moderador y si sigue vigente; nada de otras cuentas. Acepta cuentas suspendidas. Es de solo lectura: sin migración ni cambios en otros routers. La pantalla la hace el rediseño (ADR-010). Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API)

**Primary Dependencies**: FastAPI, psycopg 3. Ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS. Solo lectura de `oferta` y `categoria`; sin migración (research D7)

**Testing**: Pytest. Pruebas sin base (401, 503) que corren siempre, y de integración contra PostGIS (fixtures `client`, `bd`, `crear_cuenta`), que en este equipo se omiten (no hay Docker) y corren en el CI

**Target Platform**: API serverless en Vercel

**Project Type**: aplicación web con API y cliente separados; esta especificación toca solo `apps/api`

**Performance Goals**: el PRD no fija una meta propia; latencia **Por confirmar** (SC-005). Sin índice por `user_id` (research D7)

**Constraints**: corte en 25 h aunque la purga se atrase (constitución IV); ningún dato de otras cuentas ni el id de quien consulta en respuestas o logs (constitución II); sin caché de borde (ADR-006)

**Scale/Scope**: un router nuevo (`mis_ofertas.py`), dos líneas en `main.py` y un archivo de pruebas

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. Una consulta por solicitud; las fotos siguen en R2 y solo viaja su URL | Cumple |
| II. Minimización de datos | No se guarda nada nuevo. La respuesta no trae `user_id`, `revisado_por`, conteo ni motivos de reportes. El log de error lleva solo el tipo de la excepción | Cumple |
| III. Fotos limpias | No se procesan fotos | No aplica |
| IV. Caducidad y purga | Corte explícito en 25 h desde la creación, independiente de la purga (research D2). Las consultas públicas no cambian | Cumple |
| V. El PRD manda | P-33 estaba cerrada "sin vista propia"; la reabre el usuario el 09-12-2026 y queda registrado en la spec. El PRD lo actualiza el coordinador. Tope y latencia **Por confirmar** | Cumple, con la reapertura registrada |
| VI. Alcance acotado | Solo la ruta de lectura. Sin pantalla, sin motivo de rechazo, sin paginación | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/012-mis-publicaciones/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── mis-ofertas.openapi.yaml
├── checklists/
│   └── requirements.md
├── spec.md
└── tasks.md
```

### Source Code (repository root)

```text
apps/api/
├── app/routers/mis_ofertas.py   # GET /cuenta/ofertas
├── app/main.py                  # import e include_router
└── tests/test_mis_ofertas.py
```

**Structure Decision**: estructura existente. Router propio para no editar `consultas.py` (005/007), `ofertas.py` (003), `moderacion.py` (004), `reportes.py` (008) ni `cuenta.py`/`auth.py` (011).

## Complexity Tracking

Sin violaciones de la constitución que justificar.
