# Data Model: Cola de aprobación

La 004 no crea tablas ni columnas. El esquema es el de `db/migrations/0001_esquema_inicial.sql`; las categorías las fija `0003_categorias_provisionales.sql`.

## Qué se lee

| Tabla | Columnas | Condición |
|---|---|---|
| `oferta` | `id`, `descripcion`, `imagen_key`, `ubicacion`, `created_at`, `expires_at`, `categoria_id` | `estado = 'pendiente'` y `expires_at > now()`; por `created_at`, `id` |
| `categoria` | `id`, `nombre` | unida por `categoria_id` |
| `usuario` | `id`, `rol`, `estado` | solo para identificar al moderador (dependencia `moderador` de la 001); nunca se lee la cuenta que publicó |

## Qué se escribe

Una sola sentencia sobre `oferta`:

| Columna | Valor |
|---|---|
| `estado` | `aprobada` o `rechazada` |
| `revisado_por` | id de la cuenta con rol `moderador` que revisó (FR-006) |
| `revisado_at` | `now()` de la transacción (FR-006) |

Se aplica solo si la fila sigue `pendiente` y no ha vencido (FR-007). El resto de las columnas no cambia. Transiciones permitidas: `pendiente → aprobada` y `pendiente → rechazada`. No hay vuelta atrás.

Con `on delete set null` (0001), si se borra la cuenta del moderador la oferta conserva su estado y `revisado_por` queda en `null`.

## Respuesta de la cola: `OfertaPendiente`

| Campo | Origen |
|---|---|
| `id` | `oferta.id` |
| `descripcion` | `oferta.descripcion` |
| `categoria` | `{id, nombre}` de `categoria` |
| `foto_url` | `url_publica(oferta.imagen_key)` (contrato de fotos de la 003) |
| `ubicacion` | `{lat, lon}` = `ST_Y`, `ST_X` de `oferta.ubicacion` |
| `created_at`, `expires_at` | `oferta` |
| `espera_segundos` | `floor(extract(epoch from now() - created_at))`, calculado por la base |

Nunca incluye `user_id`, el correo, `imagen_key`, `estado`, `revisado_por` ni `revisado_at` (FR-008).

## Respuesta de aprobar y rechazar: `Revision`

| Campo | Origen |
|---|---|
| `id` | `oferta.id` |
| `estado` | `aprobada` o `rechazada` |
| `revisado_at` | `oferta.revisado_at` |

No se devuelve `revisado_por`: el moderador ya sabe quién es.

## En la PWA

- `OfertaPendiente` y `Revision`: los mismos campos que la API, en `moderacion/api.ts`.
- El estado de la pantalla (lista, carga, error, aviso, oferta en proceso) vive solo en memoria; no se guarda nada en el navegador.
