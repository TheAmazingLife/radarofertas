# Implementation Plan: Cuentas y sesión

**Branch**: `001-cuentas-sesion` | **Date**: 2026-11-12 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-cuentas-sesion/spec.md`

## Summary

Registro e inicio de sesión con correo y contraseña (RF-14), y un contrato de identidad que las especificaciones 003 y 004 usan para saber qué cuenta hace cada solicitud, con qué rol y en qué estado.

Enfoque: la API guarda la contraseña como hash Argon2id y entrega un token firmado (JWT) que vence a los 7 días. El cliente lo guarda y lo envía en cada solicitud protegida. La API valida el token y **lee la cuenta de la base de datos en cada solicitud protegida**, de modo que el rol y el estado siempre están vigentes aunque el token siga siendo válido. No hace falta una migración: la tabla `usuario` ya existe. Las decisiones y sus alternativas están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3, pydantic; se agregan `argon2-cffi` (hash), `PyJWT` (token) y `email-validator` (formato del correo). En la PWA: React 18; se agrega `react-router-dom` para las pantallas

**Storage**: PostgreSQL + PostGIS (Supabase en producción, Docker en local). Tabla `usuario` de `db/migrations/0001_esquema_inicial.sql`; sin cambios de esquema

**Testing**: Pytest (unitarias del módulo de seguridad e integración de los endpoints contra una base PostGIS real) y Vitest (almacén de sesión y cliente de la API)

**Target Platform**: API como función serverless en Vercel; PWA en navegadores móviles (RNF-C-1)

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: sin meta propia en el PRD para estos endpoints. El costo del hash domina la latencia del registro y del inicio de sesión; se mide en Vercel al desplegar y se ajusta si hace falta (ver research.md, D1)

**Constraints**: solo correo y hash por cuenta (constitución II); cero datos personales o contraseñas en los logs; dependencias gratuitas (constitución I); API sin estado

**Scale/Scope**: ~500 cuentas en el piloto (PRD §2.3). Tres endpoints, un módulo de identidad compartido y cuatro pantallas (registro, inicio de sesión, términos y privacidad)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Las tres dependencias nuevas son de código abierto y no agregan servicios. No se usa un proveedor de correo: la verificación y la recuperación quedan fuera (P-31) | Cumple |
| II. Minimización de datos | No se agrega ninguna columna a `usuario`. La aceptación de términos no se guarda aparte. El token lleva solo el identificador de la cuenta, no el correo. El middleware de logs existente registra solo la ruta | Cumple |
| III. Fotos limpias desde el cliente | No aplica | — |
| IV. Caducidad y purga | No aplica: las cuentas persisten (PRD §8.4) | — |
| V. El PRD manda | La duración de la sesión viene de P-10 (decidida, PRD §13.3). P-31 y P-43 siguen abiertas y quedan fuera del alcance, no se deciden aquí | Cumple |
| VI. Alcance acotado | Solo lo mínimo de RF-14 para E3. Sin recuperación de contraseña, sin pantalla de administración, sin límite de intentos | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios. El contrato no expone el correo de otras cuentas y ningún artefacto agrega datos personales.

## Project Structure

### Documentation (this feature)

```text
specs/001-cuentas-sesion/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Entidad Usuario y reglas de validación
├── quickstart.md        # Cómo validar la funcionalidad de punta a punta
├── contracts/
│   ├── auth.openapi.yaml   # Endpoints de registro, sesión y cuenta propia
│   └── identidad.md        # Contrato interno para 003 y 004
└── tasks.md             # Lo genera /speckit-tasks
```

### Source Code (repository root)

```text
apps/api/
├── app/
│   ├── config.py            # + jwt_secret, duración de la sesión
│   ├── seguridad.py         # NUEVO: hash de contraseñas y emisión/validación de tokens
│   ├── identidad.py         # NUEVO: dependencias cuenta_actual, cuenta_activa, moderador
│   └── routers/
│       └── auth.py          # registro, sesión y cuenta propia
├── tests/
│   ├── conftest.py          # NUEVO: base de pruebas y cliente
│   ├── test_seguridad.py    # NUEVO: unitarias (sin base de datos)
│   ├── test_auth.py         # NUEVO: integración de los endpoints
│   └── test_identidad.py    # NUEVO: integración de las dependencias
├── requirements.txt         # + argon2-cffi, PyJWT, email-validator
└── .env.example             # + JWT_SECRET

apps/web/src/
├── sesion/
│   ├── almacen.ts           # NUEVO: guardar, leer y borrar el token
│   ├── api.ts               # NUEVO: llamadas de registro, sesión y cuenta propia
│   ├── SesionContext.tsx    # NUEVO: estado de sesión para toda la aplicación
│   └── *.test.ts
├── paginas/
│   ├── Registro.tsx         # NUEVO
│   ├── InicioSesion.tsx     # NUEVO
│   ├── Terminos.tsx         # NUEVO: página enlazable; texto por redactar
│   └── Privacidad.tsx       # NUEVO: página enlazable; texto por redactar
└── App.tsx                  # rutas y acceso a iniciar/cerrar sesión

.github/workflows/ci.yml     # + servicio PostGIS para las pruebas de integración
```

**Structure Decision**: se mantiene la estructura de la base común (`apps/api` y `apps/web`). El código de identidad va en dos módulos nuevos de la API (`seguridad.py` e `identidad.py`) separados del router, porque 003 y 004 importan `identidad.py` sin depender de los endpoints de `auth`. En la PWA todo lo de sesión queda bajo `src/sesion/` por la misma razón.

**Lo que otras ramas comparten y debe llegar a `main` primero**: `app/identidad.py` con sus tres dependencias, `react-router-dom` con las rutas en `App.tsx`, y el servicio PostGIS del CI. Conviene integrarlos en un primer pull request pequeño, antes de terminar las pantallas.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
