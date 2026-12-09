# Data Model: Baja voluntaria de cuenta

Modelo del PRD §8. Sin cambios de esquema: la baja usa las claves foráneas de `db/migrations/0001_esquema_inicial.sql` (research D8).

## Qué pasa con cada tabla al borrar una fila de `usuario`

| Tabla | Relación con la cuenta | Efecto | Origen |
|---|---|---|---|
| `usuario` | La cuenta | Se borra (`delete from usuario where id = …`) | Baja |
| `oferta` | `user_id` (publicada por la cuenta) | Se borra; antes se borra su foto del almacén | `on delete cascade`; la baja la borra explícitamente para conocer sus `imagen_key` (research D3) |
| `oferta` | `revisado_por` (revisada por la cuenta como moderadora) | Se conserva con `revisado_por = null`; `revisado_at` queda | `on delete set null` |
| `reporte` | `user_id` (reportes hechos por la cuenta) | Se borran. `n_reportes` de la oferta reportada no se recalcula (research D5) | `on delete cascade` |
| `reporte` | `oferta_id` (reportes sobre ofertas de la cuenta) | Se borran con la oferta | `on delete cascade` |
| `confirmacion` | `user_id` y `oferta_id` | Igual que `reporte` | `on delete cascade` |
| `evento_emisor` | `user_id` | Se borran publicaciones, advertencias y suspensiones | `on delete cascade` |
| `categoria` | Ninguna | Sin cambios | — |

## Fotos (almacén, no base de datos)

- Clave: `oferta.imagen_key` (003, D5). Se leen antes de borrar las filas y se borran con `Almacen.borrar_varias`.
- Si una foto falla, queda sin oferta y la purga la borra como huérfana (009, D5): más de 24 h en el almacén y ninguna oferta con esa clave.

## Estados de la cuenta y la baja

| Estado o rol | ¿Puede darse de baja? |
|---|---|
| `activo` | Sí |
| `suspendido` (a mano o por evento `suspension` de los últimos 7 días) | Sí (FR-007) |
| `moderador`, incluso el último | Sí (FR-008; **Por confirmar**) |

## Lo que queda fuera de la base

- **Respaldos** (`pg_dump` horario en R2, 7 días; ADR-007): conservan la cuenta hasta 7 días. Reaplicar bajas tras una restauración: **Por confirmar**.
- **Logs**: una línea `{"evento": "baja_cuenta", "ofertas": n, "fotos_fallidas": m}` y la línea de la solicitud (`DELETE /auth/cuenta`, código y latencia). Ninguna lleva id, correo ni token.
