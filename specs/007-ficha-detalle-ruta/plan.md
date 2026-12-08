# Implementation Plan: Ficha de detalle y ruta al local

**Branch**: `007-ficha-detalle-ruta` | **Date**: 2026-12-07 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/007-ficha-detalle-ruta/spec.md`

## Summary

Cualquier persona, sin cuenta (ADR-003), abre una oferta desde el mapa o la lista y ve su ficha: foto, categoría, descripción o precio, el tiempo transcurrido y el que le queda, y la advertencia de que la disponibilidad no está garantizada (RF-7; SRS §7.1). Desde ahí, "Ir al local" abre Google Maps con las coordenadas de la oferta, en la aplicación si está instalada y en el navegador si no (RF-7 EX-2).

Enfoque: una ruta pública `GET /ofertas/{id}` en `consultas.py` que entrega el detalle solo si la oferta está `aprobada` y no vencida; para cualquier otro caso responde 404 con un texto genérico, sin revelar si la oferta existe (FR-002; RB-9, RB-1). La PWA agrega la ruta `/oferta/:id` con una pantalla propia; el mapa y la lista enlazan a ella. El enlace de navegación es la URL universal de Google Maps, que abre la aplicación cuando existe y el navegador cuando no. Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 y PostGIS (API). React 18, React Router y `lucide-react` (PWA), todas ya instaladas: ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS, solo lectura de `oferta` y `categoria`. Sin cambios de esquema ni migraciones: el detalle se busca por la PK. Las fotos se leen por `url_publica` (contrato de la 003, `specs/003-publicar-oferta/contracts/fotos.md`)

**Testing**: Pytest de integración con la base PostGIS real (fixtures `client`, `bd` y `crear_cuenta` de `conftest.py`), sembrando ofertas aprobadas, pendientes, rechazadas, ocultas y vencidas. Vitest en entorno `node` para los módulos puros (tiempo transcurrido y enlace de navegación). La pantalla se valida a mano en un teléfono ([quickstart.md](quickstart.md))

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: el PRD no fija una meta propia para el detalle. Es una lectura por clave primaria, sin `ST_Distance` ni ordenamiento; se mide junto con RNF-R-1 y queda **por confirmar**

**Constraints**: solo ofertas aprobadas y vigentes (constitución IV); la respuesta no trae datos de la cuenta que publicó ni la posición de quien consulta (constitución II); sin caché de borde (ADR-006); las rutas del mapa y la lista ya existen y solo se les agrega el enlace

**Scale/Scope**: una ruta nueva en la API, una pantalla nueva en la PWA (`/oferta/:id`) y dos enlaces. Pico de 150 ofertas en el radio (PRD §2.3)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. El enlace a Google Maps es una URL pública, sin clave de API ni cuota | Cumple |
| II. Minimización de datos | La respuesta no incluye `user_id` ni ningún dato de la cuenta (FR-008; RNF-S-1). La posición de quien consulta no interviene en la ficha y no se persiste ni se registra. El id de la oferta en la URL no es dato personal | Cumple |
| III. Fotos limpias | La 007 no procesa fotos: muestra la que ya subió la 003 por su dirección pública (P-9) | No aplica |
| IV. Caducidad y purga | El endpoint exige `estado = 'aprobada' and expires_at > now()`; si la oferta vence o se oculta, la ficha deja de entregarse (FR-002, FR-007). La 007 no borra nada: eso es la 009 | Cumple |
| V. El PRD manda | P-2 (24 h desde la creación) y P-9 (foto pública no adivinable) están decididas (PRD §13.3). La presentación de la ficha era decisión de plan y la eligió el PO el 07-12-2026: ruta propia, sin botón de compartir (research D1). El PRD no pide una dirección para compartir y no se agrega | Cumple |
| VI. Alcance acotado | La 007 cubre solo RF-7. Quedan fuera los reportes (RF-9), la purga (RF-10), las advertencias (RF-13), los filtros y la búsqueda (RF-6, RF-12). No se toca el esquema | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/007-ficha-detalle-ruta/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Qué se lee y qué se entrega
├── quickstart.md        # Cómo validar la funcionalidad
├── contracts/
│   └── detalle.openapi.yaml   # GET /ofertas/{id}
├── spec.md
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
apps/api/
├── app/routers/consultas.py   # + GET /ofertas/{id} (cambio aditivo; el POST no se toca)
└── tests/test_consultas.py    # + pruebas del detalle

apps/web/src/
├── App.tsx                    # + ruta /oferta/:id (una línea)
├── ficha/
│   ├── Ficha.tsx              # pantalla de la ficha
│   ├── api.ts                 # obtenerOferta(id): cliente sin sesión
│   ├── api.test.ts
│   ├── enlace.ts              # enlaceNavegacion(lat, lon)
│   ├── enlace.test.ts
│   ├── estado.ts              # haVencido(expiresAt, ahora)
│   └── estado.test.ts
├── mapa/
│   ├── formato.ts             # + formatearTiempoTranscurrido()
│   ├── formato.test.ts        # + casos de "hace X"
│   └── TarjetaOferta.tsx      # el cuerpo de la tarjeta enlaza a la ficha
└── lista/
    └── Lista.tsx              # cada oferta enlaza a la ficha
```

**Structure Decision**: se sigue la estructura existente. La carpeta `ficha/` es nueva y propia de la 007. Los cambios en `consultas.py`, `TarjetaOferta.tsx` y `Lista.tsx` son aditivos sobre archivos de la 005, que ya está integrada; no alteran el comportamiento actual ni el contrato de `/ofertas/cercanas`.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
