# Data Model: Reportes, advertencias y límites por cuenta

Modelo del PRD §8. Solo se describe lo que esta especificación usa o cambia. Migración: `db/migrations/0004_reportes_control_cuenta.sql`.

## `oferta` (cambia)

| Campo | Cambio | Regla |
|---|---|---|
| `estado` | El check suma `oculta` (P-4) | `pendiente` → `aprobada` / `rechazada` (004). `aprobada` → `oculta` por reportes (RF-9). `oculta` → `aprobada` solo si un moderador restaura una revisión de contenido inapropiado y quedan menos de 3 reportes que cuentan (research D5) |
| `n_reportes` | Nuevo, `integer not null default 0`, `>= 0` | Se incrementa en la misma transacción que inserta el `reporte` (`… set n_reportes = n_reportes + 1 … returning`) |
| `revision_pendiente` | Nuevo, `boolean not null default false` | `true` cuando un reporte `contenido_inapropiado` oculta la oferta; `false` cuando un moderador decide |
| `inapropiado_desestimado` | Nuevo, `boolean not null default false` | `true` cuando un moderador restaura: los reportes `contenido_inapropiado` dejan de contar para el umbral y la advertencia; `n_reportes` se recalcula sin ellos (research D5) |

Transición a `oculta` (en el reporte, con la oferta bloqueada):

- motivo `contenido_inapropiado` → `oculta`, `revision_pendiente = true`.
- `n_reportes` llega a 3 → `oculta`. Si algún reporte no es `agotada` (sin contar un inapropiado desestimado), advertencia para quien publicó.

Ambas transiciones van en el mismo `UPDATE … RETURNING` que incrementa `n_reportes` (research D3).

Las consultas públicas (005, 007) ya filtran `estado = 'aprobada'`; `oculta` queda fuera sin tocarlas.

## `reporte` (sin cambios)

PK (`user_id`, `oferta_id`): una cuenta reporta una oferta una sola vez (RF-9 EX-1). `motivo` ∈ {`agotada`, `precio_falso`, `spam`, `contenido_inapropiado`}. Se purga con la oferta (009).

## `evento_emisor` (sin cambios de esquema)

PK (`user_id`, `created_at`). Los eventos de esta especificación se insertan con `clock_timestamp()` (research D6).

| `tipo` | Cuándo | Sirve a |
|---|---|---|
| `publicacion` | Al crear una oferta (ya existía, 003) | RF-11: `count(*)` en 10 min |
| `advertencia` | Al ocultarse por 3 reportes una oferta con al menos un reporte que no es "agotada" | RF-13: `count(*)` en 24 h |
| `suspension` | Tercera advertencia en 24 h, o decisión del moderador (P-34) | La cuenta no publica durante 7 días desde el último |

Retención: 90 días (P-14), la aplica la 009.

## `usuario` (sin cambios)

Estado efectivo calculado en cada solicitud (research D7):

```text
suspendida  ⇔  estado = 'suspendido'  ∨  ∃ suspension con created_at > now() − 7 días
suspendida_hasta = max(created_at de suspension) + 7 días   (null si es manual o no hay)
```

No se agregan datos a la cuenta (RNF-S-1).
