# Data Model: Mis publicaciones (API)

Modelo del PRD §8. Esta especificación **no cambia el esquema**: lee `oferta` y `categoria` (migraciones `0001` y `0004`).

## `oferta` (solo lectura)

| Campo | Uso |
|---|---|
| `user_id` | Filtro: solo la cuenta de la sesión. No se devuelve |
| `created_at` | Filtro (`> now() - 25 h`, research D2) y orden descendente |
| `estado` | Se devuelve tal cual: `pendiente`, `aprobada`, `rechazada` u `oculta` (P-4) |
| `revision_pendiente` | `en_revision = estado = 'oculta' and revision_pendiente` (P-34; research D4) |
| `expires_at` | Se devuelve; `vigente = expires_at > now()` (research D6) |
| `descripcion`, `imagen_key`, `ubicacion`, `categoria_id` | Se devuelven: la foto como URL pública, la ubicación como `lat` y `lon`, la categoría con su nombre e ícono |
| `precio_ref` | No se usa: la 003 lo deja nulo (003 D12) |
| `n_reportes`, `inapropiado_desestimado`, `revisado_por`, `revisado_at` | No se devuelven (research D4) |

## `categoria` (solo lectura)

`id`, `nombre` e `icono_slug`, unidos por `categoria_id`.

## Índices

No hay índice por `oferta.user_id`. Crearlo queda **Por confirmar** (research D7); si se adopta, va en una migración nueva.
