# Data Model: Publicar una oferta

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md)

Las tablas ya existen en `db/migrations/0001_esquema_inicial.sql` (PRD §8.1). Esta especificación **no cambia el esquema**: solo agrega las filas de `categoria` en la migración `0003` (research.md D8).

## Oferta

Tabla `oferta`. Una fila por publicación aceptada.

| Campo | Tipo | Regla | Origen |
|---|---|---|---|
| `id` | uuid | El que manda el cliente (idempotencia, research D9) o uno que genera la base | FR-013 |
| `descripcion` | texto | Sin espacios alrededor; de 1 a 140 caracteres. Se guarda tal cual: no se interpreta HTML | FR-002, RNF-S-5 |
| `precio_ref` | entero | Queda nulo (research D12) | — |
| `ubicacion` | geography(Point, 4326) | `ST_SetSRID(ST_MakePoint(lon, lat), 4326)`. Dentro del área de servicio | FR-008, RB-3 |
| `imagen_key` | texto | Clave del objeto en el almacenamiento, no adivinable (research D5; [contracts/fotos.md](contracts/fotos.md)) | FR-005, RB-4 |
| `estado` | texto | Siempre `pendiente` al crearla | FR-003, RB-9 |
| `categoria_id` | smallint | Una de las 7 filas de `categoria` | FR-009 |
| `user_id` | uuid | `cuenta.id` de `cuenta_activa` | FR-001 |
| `created_at` | fecha y hora | `now()` de la transacción | — |
| `expires_at` | fecha y hora | `now() + interval '24 hours'`, en la misma sentencia: exactamente 24 h después de `created_at` | FR-010, RB-1, P-2 |
| `revisado_por`, `revisado_at` | — | Nulos; los llena la 004 | — |

### Transiciones

```text
(publicar) ──► pendiente ──► aprobada | rechazada     (004)
                   │
                   └──► borrada por la purga a más tardar 25 h después de created_at (RF-10)
```

Esta especificación solo crea la fila en `pendiente`.

## Categoría

Tabla `categoria`, catálogo fijo de 7 filas (`id`, `nombre`, `icono_slug`, `orden_ui`). Las filas y su carácter provisional están en research.md D8. Se leen con `GET /ofertas/categorias`, ordenadas por `orden_ui`.

## Evento del emisor

Tabla `evento_emisor`. Una fila `tipo = 'publicacion'` por cada oferta creada, en la misma transacción que la oferta (research D4). Guarda `user_id` y `created_at`; nunca el contenido de la oferta (FR-011). Un reintento con el mismo `id` no agrega otra fila. La usará el límite de RF-11, después de E3.

## Foto (fuera de la base)

Un objeto en el almacenamiento (disco local o R2), con clave `imagen_key`. WebP o JPEG de 500 KB o menos, comprobado por su contenido (research D6). Se crea antes que la oferta y se borra si la oferta no llega a crearse (research D4).

## Reglas de validación de entrada (`POST /ofertas`)

Se comprueban en este orden; la primera que falla define la respuesta.

| Dato | Regla | Si no se cumple |
|---|---|---|
| Sesión | `cuenta_activa` | 401 o 403 |
| `descripcion` | 1 a 140 caracteres, sin contar los espacios alrededor | 422 |
| `categoria_id` | Número entero | 422 |
| `lat`, `lon` | Números finitos dentro del rectángulo (research D7) | 422 |
| `id` | UUID, si viene | 422 |
| `foto` | Presente | 422 |
| `foto` | 500 KB o menos | 413 |
| `foto` | WebP o JPEG por su contenido | 415 |
| `id` | Si ya existe: de la misma cuenta → 200 con esa oferta; de otra → 409 | — |
| `categoria_id` | Existe en `categoria` | 422 |

## Borrador en la PWA (no se guarda)

Vive en la memoria del navegador mientras la aplicación esté abierta (research D10).

| Campo | Tipo |
|---|---|
| `cuentaId` | id de la cuenta dueña del borrador |
| `id` | UUID del borrador; se manda como `id` al publicar |
| `captura` | `ResultadoCaptura` de la 002 (foto y pin), o nada |
| `descripcion` | texto |
| `categoriaId` | número, o nada |
