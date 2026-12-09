# Implementation Plan: Baja voluntaria de cuenta

**Branch**: `011-baja-cuenta` | **Date**: 2026-12-09 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/011-baja-cuenta/spec.md`

## Summary

Quien tiene sesión puede eliminar su cuenta reingresando su contraseña (PRD §8.4 y §11; SRS §5.3; Ley 21.719). La API expone `DELETE /auth/cuenta`: verifica la contraseña (403 si no coincide), borra las fotos de las ofertas de la cuenta en el almacén y después borra la fila `usuario`, que arrastra por cascada sus ofertas, reportes, confirmaciones y eventos. Si una foto no se puede borrar, la baja sigue y la foto queda para el barrido de huérfanas de la purga (009). La sesión de la cuenta eliminada deja de servir porque `cuenta_actual` ya relee la cuenta en cada solicitud. La PWA suma una pantalla "Mi cuenta" con la opción "Eliminar mi cuenta", que cierra la sesión local y vuelve al mapa con un aviso. Las decisiones están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 o superior (API) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3 y argon2-cffi (API); React 18, React Router, `lucide-react` y Tailwind (PWA, ADR-008). Ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS. Sin migración: las claves foráneas de la `0001` ya borran en cascada (research D8). Fotos en R2 (producción) o en disco (local y CI), por `app/fotos.py`

**Testing**: Pytest de integración contra PostGIS (fixtures `client`, `bd`, `crear_cuenta`) y unitarias con un almacén falso; en este equipo no hay Docker, así que la integración se valida en el CI. Vitest para el cliente de la PWA

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: el PRD no fija metas para la baja. Una cuenta tiene a lo más las ofertas de 24 h (3 cada 10 min por RF-11), así que el borrado es acotado. Latencia **Por confirmar**

**Constraints**: sin transacción abierta mientras se llama a R2 (como la purga, 009); sin correo, id, contraseña ni token en los logs (constitución II); la baja no depende de que R2 responda (research D3)

**Scale/Scope**: un módulo (`app/baja.py`), un router (`app/routers/cuenta.py`), una línea en `app/main.py`; en la PWA, tres archivos nuevos en `src/cuenta/` y cambios de pocas líneas en `App.tsx`, `shell/Encabezado.tsx` y `sesion/api.ts`

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin servicios ni dependencias nuevas. Borrar en R2 no tiene costo de egress | Cumple |
| II. Minimización de datos | Es la supresión que exige la Ley 21.719: se borran correo, hash y todo lo asociado. No se guarda registro de la baja con datos de la cuenta; el log lleva solo conteos. La contraseña va en el cuerpo, no en la URL | Cumple |
| III. Fotos limpias | No se procesan fotos; solo se borran | No aplica |
| IV. Caducidad y purga | Las fotos se borran de inmediato; si R2 falla, el barrido de huérfanas las borra a más tardar ~24,5 h desde su subida, igual que una oferta vencida (research D3) | Cumple |
| V. El PRD manda | La baja la promete el PRD (§8.4, §11). Los supuestos del coordinador se registran en la spec; lo que depende del equipo (último moderador, re-registro, respaldos) queda **Por confirmar**. Se cambia el 401 del supuesto por 403 con su razón (research D2) | Cumple |
| VI. Alcance acotado | Solo la baja. Fuera: verificación y recuperación (P-31), cuentas inactivas (P-43), retiro de una foto a pedido, portabilidad (P-27) | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios.

## Project Structure

### Documentation (this feature)

```text
specs/011-baja-cuenta/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── cuenta.openapi.yaml
├── checklists/
│   └── requirements.md
├── spec.md
└── tasks.md
```

### Source Code (repository root)

```text
apps/api/
├── app/baja.py                    # dar_de_baja: fotos, filas, log con conteos (research D3)
├── app/routers/cuenta.py          # DELETE /auth/cuenta (research D1, D2)
├── app/main.py                    # registra cuenta.router
└── tests/test_baja_cuenta.py      # integración y unitarias

apps/web/src/
├── cuenta/api.ts (+ api.test.ts)  # eliminarCuenta
├── cuenta/MiCuenta.tsx            # pantalla /cuenta con "Eliminar mi cuenta"
├── cuenta/AvisoCuentaEliminada.tsx (+ aviso.ts, aviso.test.ts)  # aviso al volver al mapa
├── sesion/api.ts                  # pedir() acepta 204
├── shell/Encabezado.tsx           # enlace "Cuenta"
└── App.tsx                        # ruta /cuenta y aviso
```

**Structure Decision**: estructura existente. La regla de borrado va en un módulo propio (`baja.py`), como la purga, para probarla sin HTTP; la ruta va en un router propio para no editar `routers/auth.py`. En la PWA todo lo visual va en `src/cuenta/` para no chocar con el rediseño en curso (ADR-010).

## Complexity Tracking

Sin violaciones de la constitución que justificar.
