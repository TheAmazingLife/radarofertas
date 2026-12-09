# Contrato: copias de respaldo (RNF-D-2, ADR-007)

## Qué contiene una copia

`pg_dump --format=custom --data-only` de exactamente tres tablas:

| Tabla | Por qué |
|---|---|
| `usuario` | Cuentas: correo, hash, rol, estado (persisten) |
| `evento_emisor` | Historial para RF-11 y RF-13 (persiste 90 días, P-14) |
| `categoria` | Catálogo (persiste) |

Nunca `oferta`, `reporte` ni `confirmacion` (ADR-007): así la purga ≤ 25 h alcanza también a las copias. Si se agrega una tabla que persiste, se agrega aquí y en `db/respaldo/respaldar.sh`.

El esquema no va en la copia: sale de `db/migrations/` (research D9).

## Dónde y cómo se llama

- Bucket privado de R2, distinto del bucket público de fotos (`specs/006-despliegue-ci/research.md`).
- Clave: `respaldos/radarofertas-AAAAMMDDTHHMMZ.dump` (UTC). El orden alfabético es el orden temporal.
- Retención: tras cada subida se borran las copias cuyo **nombre** es anterior al de hace 7 días (`radarofertas-AAAAMMDDTHHMMZ.dump` calculado con la hora UTC de hace 7 días). Se compara el nombre, no `LastModified`: la hora va en el nombre y así no depende de cómo la CLI de AWS formatea las fechas. Con una por hora quedan 168. Todo lo que esté bajo `respaldos/` entra en la comparación: un archivo con otro nombre puede borrarse o quedarse para siempre según su orden alfabético, así que no se sube nada más a ese prefijo.

## Cómo se produce y cómo se restaura

| Paso | Script | Entradas |
|---|---|---|
| Producir y subir | `db/respaldo/respaldar.sh` | `DATABASE_URL` (pooler de Supabase en modo sesión), `R2_RESPALDO_ENDPOINT`, `R2_RESPALDO_BUCKET`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`. Con `RESPALDO_DIR` y sin bucket, deja la copia en un directorio local |
| Restaurar | `db/respaldo/restaurar.sh <copia.dump>` | `DATABASE_URL` de una base **limpia**; aplica las migraciones, vacía las tres tablas y carga los datos |

Procedimiento completo en [quickstart.md](../quickstart.md).

## Garantías verificables

- `pg_restore --list copia.dump` lista solo `TABLE DATA` de `usuario`, `evento_emisor` y `categoria` (SC-003, escenario 4 de la historia 2).
- Restaurar en una base limpia deja las tres tablas con las filas de la copia y `oferta` vacía.
