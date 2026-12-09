# Implementation Plan: Reportes, advertencias y límites por cuenta

**Branch**: `008-reportes-control-cuenta` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/008-reportes-control-cuenta/spec.md`

## Summary

Tres controles comunitarios Must del PRD, en orden de prioridad:

1. **RF-9** · Un usuario con cuenta reporta una oferta aprobada y vigente por uno de los cuatro motivos del PRD. Con tres reportes de cuentas distintas la oferta pasa a `oculta` (P-4); un reporte por contenido inapropiado la oculta de inmediato y la deja en revisión de un moderador (RB-5, P-34). La ficha de la PWA suma un botón "Reportar".
2. **RF-11** · Una cuenta publica como máximo 3 ofertas en una ventana deslizante de 10 min (§13.4). La cuarta recibe 429 con el tiempo restante en `Retry-After` y en el mensaje.
3. **RF-13** · Cada oferta propia ocultada por tres reportes suma una advertencia, salvo que todos sean "agotada" (RB-7). Las advertencias se cuentan en 24 h deslizantes (P-12); con dos se avisa en la app (P-33) y con la tercera se suspende la capacidad de publicar por 7 días, que se levanta sola (P-13). La suspensión por contenido inapropiado la aplica un moderador (P-34).

Enfoque: una migración `0004` que amplía el check de `oferta.estado` con `oculta` y agrega a `oferta` el contador atómico `n_reportes` y la marca `revision_pendiente`. La suspensión temporal es un evento `suspension` en `evento_emisor`: la cuenta está suspendida mientras exista uno de los últimos 7 días, sin tarea que la levante. Toda decisión que depende de contar (límite de RF-11, advertencias de RF-13) se toma con la fila de la cuenta bloqueada (`select … for update`), para que ráfagas concurrentes no se salten el tope. Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 (API). React 18, React Router, `lucide-react` y Tailwind (PWA, ADR-008). Ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS. Migración `0004_reportes_control_cuenta.sql`, en una transacción: check de `oferta.estado` con `oculta`, columnas `oferta.n_reportes`, `oferta.revision_pendiente` y `oferta.inapropiado_desestimado` (esta última, tras la revisión del PR #26; research D5). Sin tablas nuevas; `reporte` y `evento_emisor` se usan tal como están en la `0001`

**Testing**: Pytest de integración contra PostGIS (fixtures `client`, `bd`, `crear_cuenta`); en este equipo no hay Docker, así que la integración se valida en el CI (servicio PostGIS con las migraciones). Vitest para los clientes de la PWA

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: el PRD no fija metas propias; las consultas usan la PK de `reporte` y de `evento_emisor` (`user_id`, `created_at`). Latencias **por confirmar**

**Constraints**: concurrencia sin pérdidas (PRD §5.1; SC-003: 20 POST concurrentes → 3 aceptados y 17 con 429); sin datos personales nuevos ni identidad de quien reporta en respuestas públicas o logs (constitución II); la purga de la 009 borra ofertas en cualquier estado, `reporte` y `evento_emisor` > 90 días

**Scale/Scope**: un router nuevo (`reportes.py`), un módulo de reglas (`control_cuenta.py`), cambios acotados en `ofertas.py`, `identidad.py` y `auth.py`; en la PWA, reporte en la ficha, aviso de cuenta en Publicar y revisión de ocultas en la cola de moderación

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. Los contadores viven en PostgreSQL, sin Redis ni colas | Cumple |
| II. Minimización de datos | No se agregan datos a `usuario`. `reporte` y `evento_emisor` ya existían y no guardan contenido. Ninguna respuesta pública incluye quién reportó; la cola del moderador muestra cuántos reportes hay por motivo, no quién los hizo. Los logs no llevan ids de cuenta | Cumple |
| III. Fotos limpias | No se procesan fotos | No aplica |
| IV. Caducidad y purga | Solo se reportan ofertas `aprobada` y vigentes; un reporte nunca cambia `expires_at` ni resucita una oferta. `oculta` queda fuera de toda consulta pública porque esas consultas ya filtran `aprobada`. La purga es de la 009 | Cumple |
| V. El PRD manda | Se aplican P-4, P-12, P-13, P-14, P-33, P-34 y §13.4 tal como están. Lo que la spec dejaba al plan (autorreporte, forma de la suspensión, presentación del aviso) se decide en research.md. Las mediciones quedan **por confirmar** | Cumple |
| VI. Alcance acotado | Solo RF-9, RF-11 y RF-13. Sin "Mis ofertas" ni motivo de rechazo (P-33). RNF-S-6 queda fuera | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios. Se registra una contradicción menor del PRD (§5.1 RF-9 FA-1 frente a RB-5/P-34) y se resuelve por §13.5, que manda (research D5).

## Project Structure

### Documentation (this feature)

```text
specs/008-reportes-control-cuenta/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── reportes.openapi.yaml
├── spec.md
└── tasks.md
```

### Source Code (repository root)

```text
db/migrations/
└── 0004_reportes_control_cuenta.sql   # oculta, n_reportes, revision_pendiente

apps/api/
├── app/control_cuenta.py              # reglas: límite RF-11, advertencias y suspensión RF-13
├── app/identidad.py                   # estado efectivo (suspensión de 7 días) en cada solicitud
├── app/routers/auth.py                # /auth/yo y sesión devuelven el estado efectivo y el aviso
├── app/routers/ofertas.py             # 429 de RF-11 al publicar
├── app/routers/reportes.py            # POST /ofertas/{id}/reportes; revisión del moderador
├── app/main.py                        # registra reportes.router
└── tests/test_reportes.py, test_limite.py, test_advertencias.py

apps/web/src/
├── ficha/Reportar.tsx, ficha/reportes.ts(+test)   # botón y panel de reporte
├── sesion/api.ts                                  # Cuenta con advertencias y suspendida_hasta
├── publicar/AvisoCuenta.tsx, Publicar.tsx         # aviso P-33 y 429/403 legibles
└── moderacion/Revisiones.tsx, moderacion/api.ts   # ocultas por contenido inapropiado
```

**Structure Decision**: estructura existente. El reporte va en un router propio (`reportes.py`) para no editar `consultas.py` (005/007) ni `moderacion.py` (004) más allá de lo indispensable; las reglas de conteo van en `control_cuenta.py` para que `ofertas.py` y `reportes.py` las compartan.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
