# Data model: Purga y respaldo

Sin cambios de esquema: la 009 no agrega tablas ni columnas (research D3). Describe qué borra la purga y qué guarda el respaldo, sobre el esquema de `db/migrations/0001` a `0003`.

## Lo que borra la purga

| Tabla / objeto | Condición | Cómo | Fuente |
|---|---|---|---|
| `oferta` | `expires_at <= now()` **o** `created_at <= now() - 24 h`, en cualquier `estado` | `delete ... where id = any(...)`, solo las filas cuya foto se borró | RF-10, P-3, research D2 y D3 |
| `reporte`, `confirmacion` | Las de una oferta borrada | `on delete cascade` de `oferta_id` (`0001`) | RF-10 |
| Foto de la oferta (`oferta.imagen_key`) | La de cada oferta vencida | `Almacen.borrar_varias` (R2: `DeleteObjects`) | RF-10, FR-003 |
| Foto huérfana | Clave válida, más de 24 h en el almacén, sin fila en `oferta` | `Almacen.anteriores_a` + `borrar_varias` | `specs/003-publicar-oferta/contracts/fotos.md`; research D5 |
| `evento_emisor` | `created_at < now() - 90 días` | `delete` directo | P-14 |

Nunca se toca: `usuario`, `categoria`, ni ofertas vigentes (SC-002).

## Ejecución de purga (respuesta, no se persiste)

| Campo | Tipo | Significado |
|---|---|---|
| `ofertas` | entero | Ofertas borradas (con sus reportes y confirmaciones) |
| `fotos` | entero | Fotos de ofertas borradas en el almacén |
| `fotos_fallidas` | entero | Fotos que no se pudieron borrar; su oferta queda para la siguiente ejecución |
| `huerfanas` | entero | Fotos huérfanas borradas |
| `eventos` | entero | Filas de `evento_emisor` borradas |
| `quedan` | entero | Ofertas vencidas que siguen en la base al terminar (por fallos o por el tope del lote) |
| `alerta` | booleano | Alguna oferta sigue en la base más de 40 min después de vencer (research D8) |
| `huerfanas_error` | booleano | El barrido de huérfanas falló (por ejemplo, el token no puede listar el bucket) |

Sin datos personales: solo conteos (FR-014).

## Copia de respaldo

| Atributo | Valor |
|---|---|
| Contenido | Solo datos de `usuario`, `evento_emisor` y `categoria` (ADR-007); nunca `oferta`, `reporte` ni `confirmacion` |
| Formato | `pg_dump --format=custom --data-only` (research D9) |
| Nombre | `respaldos/radarofertas-AAAAMMDDTHHMMZ.dump`, hora UTC |
| Ubicación | Bucket privado de R2, distinto del de fotos |
| Retención | 7 días: el script borra las más antiguas tras cada subida (research D10) |
| Frecuencia | Una por hora (RPO ≤ 60 min) |

Detalle en [contracts/respaldo.md](contracts/respaldo.md).
