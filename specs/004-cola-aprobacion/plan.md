# Implementation Plan: Cola de aprobación

**Branch**: `004-cola-aprobacion` | **Date**: 2026-11-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/004-cola-aprobacion/spec.md`

## Summary

Un moderador abre `/moderacion`, ve las ofertas `pendiente` y vigentes de la más antigua a la más nueva, con foto, descripción, categoría, ubicación y hace cuánto se publicaron, y las aprueba o rechaza (RF-15). La oferta aprobada pasa a `aprobada` y las consultas públicas de la 005 la devuelven de inmediato; la rechazada no llega nunca al mapa ni a la lista. Cada revisión guarda quién y cuándo (`revisado_por`, `revisado_at`). Es el paso que cierra el flujo publicar → aprobar → ver que se demuestra en E3 (plan de desarrollo §1.3).

Enfoque: tres rutas bajo `/moderacion`, todas con la dependencia `moderador` de la 001: `GET /cola`, `POST /ofertas/{id}/aprobar` y `POST /ofertas/{id}/rechazar`. La revisión es un único `UPDATE` condicionado a `estado = 'pendiente'` y a que la oferta no haya vencido: si dos moderadores deciden a la vez gana el primero y el segundo recibe un 409 (FR-007). La respuesta de la cola no incluye ningún dato de quien publicó (FR-008). La PWA agrega la pantalla `/moderacion`, protegida con `<RequiereSesion soloModerador>`, y un enlace "Moderación" visible solo para moderadores. Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 y PostGIS (API); React 18 y React Router (PWA), todas ya instaladas: ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS, lectura y actualización de `oferta` (columnas `estado`, `revisado_por` y `revisado_at`, que ya existen en `0001`) y lectura de `categoria`. **Sin migración**: el número `0004` reservado a esta especificación (plan de desarrollo §7) queda sin usar. Las fotos se muestran con `url_publica` (contrato de la 003, `specs/003-publicar-oferta/contracts/fotos.md`)

**Testing**: Pytest con la base PostGIS real (fixtures `client`, `bd` y `crear_cuenta` de `conftest.py`): acceso por rol, orden, filtros, aprobar, rechazar, doble revisión y revisión simultánea con hilos. Vitest en entorno `node` para el cliente de la API y el formato de la espera. La pantalla se valida a mano ([quickstart.md](quickstart.md))

**Target Platform**: API serverless en Vercel; PWA en los navegadores de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: aprobada → visible en el mapa en 5 s o menos (SC-002, RF-3). Como la consulta pública lee `estado` directamente de la base y no hay caché (ADR-006), el retraso es el de la propia solicitud; el método de medición sigue **por confirmar** (P-23)

**Constraints**: solo el rol `moderador` activo (RB-9); la cola no entrega datos de la cuenta que publicó (constitución II); ningún dato personal en los logs; solo se editan archivos de la 004 (plan de desarrollo §4) y `App.tsx` (ver Complexity Tracking)

**Scale/Scope**: 3 rutas en la API; 1 pantalla en la PWA. Equipo de moderadores pequeño (P-1: integrantes del equipo, por turnos)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. El enlace "Ver ubicación" abre OpenStreetMap en otra pestaña: no usa claves ni cuenta | Cumple |
| II. Minimización de datos | La cola y las respuestas no traen correo ni id de la cuenta que publicó (FR-008, con prueba). Los logs solo guardan el tipo de error de la base, nunca el id del moderador ni el contenido de la oferta (con prueba) | Cumple |
| III. Fotos limpias | La 004 no procesa fotos: muestra las que la 003 ya subió sin EXIF | No aplica |
| IV. Caducidad y purga | Una oferta vencida no se muestra en la cola ni se puede revisar. La purga de pendientes y rechazadas y de sus fotos sigue en P-3, después de E3 | Cumple, con P-3 abierta |
| V. El PRD manda | P-1 y P-33 están decididas (PRD §13.3). P-32 (aviso al moderador) y P-42 (auditoría) quedan fuera, anotadas en la especificación. El tope de 100 ofertas por respuesta es un valor propuesto, **por confirmar** (research D2) | Cumple |
| VI. Alcance acotado | Fuera: motivo de rechazo y aviso a quien publica (P-33, RF-13), notificación al moderador (P-32), pantalla de administración de roles, deshacer una revisión | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/004-cola-aprobacion/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Qué se lee, qué se escribe y qué se entrega
├── quickstart.md        # Cómo validar la funcionalidad
├── contracts/
│   └── moderacion.openapi.yaml   # GET /moderacion/cola y POST aprobar / rechazar
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
apps/api/
├── app/routers/moderacion.py   # cola, aprobar y rechazar
└── tests/test_moderacion.py    # NUEVO

apps/web/src/
├── App.tsx                     # + ruta /moderacion y enlace "Moderación" (ver abajo)
└── moderacion/
    ├── api.ts                  # obtenerCola(), aprobarOferta(), rechazarOferta(); + api.test.ts
    ├── espera.ts               # "Hace 12 min"; + espera.test.ts
    ├── Cola.tsx                # pantalla
    └── cola.css
```

**Structure Decision**: se sigue la estructura existente. Los archivos son los que el plan de desarrollo §4 asigna a la 004 (`routers/moderacion.py` y `moderacion/`).

## Complexity Tracking

| Desvío | Por qué | Alternativa descartada |
|---|---|---|
| `App.tsx` recibe dos cambios en vez de uno: la ruta `/moderacion` (la línea reservada, plan de desarrollo §4) y un enlace "Moderación" en la barra, solo para el rol `moderador` | La historia 3 exige que una cuenta `usuario` no vea el acceso y que el moderador lo tenga a mano; sin un enlace tendría que escribir la dirección | Dejar solo la ruta: el moderador entraría escribiendo `/moderacion`. Es válido para la demostración, pero incumple el escenario 2 de la historia 3. **Avisar al equipo antes de integrar**, porque `App.tsx` es un archivo compartido |
