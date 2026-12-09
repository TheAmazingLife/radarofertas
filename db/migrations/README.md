# Migraciones

Los archivos `.sql` de esta carpeta son el esquema de RadarOfertas: PostgreSQL 17 + PostGIS (3.3.7 en Supabase y 3.5 en el entorno local, verificado el 15-11-2026). Se aplican **en orden alfabético** y se registran aquí abajo.

## Reglas (plan de desarrollo §7)

- **Una migración integrada no se edita nunca.** Todo cambio va en un archivo nuevo.
- **Números reservados** para que dos ramas no choquen: `0003` es de la 003, `0004` de la 004, `0005` de la 005 y `0006` de la 006. La 006 no necesita ninguna: no cambia el esquema (`specs/006-despliegue-ci/research.md`, D4). La 004 no usó la `0004` (no cambia el esquema: `revisado_por` y `revisado_at` existen desde la `0001`, `specs/004-cola-aprobacion/research.md`, D6); ese número lo tomó la 008 (`0004_reportes_control_cuenta.sql`, `specs/008-reportes-control-cuenta/research.md`, D1). La `0005` tampoco se usó (`specs/005-mapa-lista/research.md`, D3).
- **Toda tabla nueva activa la seguridad por filas** en su misma migración, como hace `0002`. Sin eso, Supabase la deja legible por su API de datos.
- **Una migración se integra sola**, en su propio pull request, apenas esté lista.
- **Los datos de prueba no van aquí**: van en `db/seeds/` y nunca se cargan en Supabase.

## Dónde se aplican

| Entorno | Cómo | Quién |
|---|---|---|
| Local | Solo, al crear el volumen: `docker-compose.yml` monta esta carpeta en `docker-entrypoint-initdb.d`. Para reaplicarlas: `docker compose down -v`. La `0001` instala PostGIS en el esquema `extensions`, como en Supabase; por eso el servicio `db` arranca con ese esquema en la ruta de búsqueda (defecto corregido el 15-11-2026, pull request #11) | Cada integrante |
| CI | El trabajo `api` de `.github/workflows/ci.yml` corre cada `.sql` con `psql` sobre el servicio `db`, en cada pull request y en cada integración a `main` | GitHub Actions |
| Producción | A mano, en el proyecto de Supabase `sa-east-1` | M. Figueroa |

**El CI es la red de seguridad**: si una migración tiene un error de sintaxis, el pull request que la trae no se puede integrar. Lo que el CI no puede detectar es una migración válida que falle solo contra los datos de producción.

## Cómo aplicar una migración en producción

1. Comprobar que el pull request que la agrega tiene el CI en verde: eso significa que la migración se aplicó sobre una base vacía.
2. Integrarla a `main`.
3. Abrir el **editor SQL** del proyecto de Supabase, o `psql` contra la cadena de la base si se prefiere. Copiar el contenido del `.sql` y ejecutarlo **completo**, en una sola transacción cuando el archivo lo permita.
4. Verificar que quedó: consultar la tabla o la columna que la migración crea. No basta con que el editor no marque error.
5. Llenar la fila correspondiente en la tabla de abajo, con la fecha, quién la aplicó y cómo lo verificó.
6. Avisar al equipo (§7 del plan de desarrollo).

**Si una migración falla en producción**, no se "arregla" editando el archivo: se escribe una migración nueva que corrija el estado. El archivo que falló queda como está, para que el historial siga siendo legible.

## Registro de lo aplicado en producción

La única fuente de verdad sobre qué tiene la base de Supabase. Se actualiza en el mismo pull request que agrega o cambia una migración.

| Archivo | Aplicada en producción | Quién | Cómo se verificó |
|---|---|---|---|
| `0001_esquema_inicial.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0002_seguridad_por_filas.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0003_categorias_provisionales.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa y D. Soto | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0004_reportes_control_cuenta.sql` | No: se aplica en el próximo release (ADR-009) | — | — |

Las filas "por confirmar" se cierran la primera vez que alguien consulte la base de producción; no se inventan fechas (constitución V).

## Verificar el estado completo

Con la cadena de producción:

```bash
psql "$DATABASE_URL_PRODUCCION" -c "\dt"
psql "$DATABASE_URL_PRODUCCION" -c "select * from categoria order by id;"
```

El esquema de referencia es el que resulta de aplicar `0001` a `0004` en ese orden sobre una base vacía, que es lo que hace el CI en cada corrida.

## Después de E3

Este procedimiento no sabe por sí solo qué está aplicado: lo dice la tabla de arriba. Cuando exista tiempo, se reemplaza por una tabla de control `schema_migration` y un script idempotente, y por un trabajo de Actions que migre antes de publicar la API. Está propuesto en `specs/006-despliegue-ci/research.md` (D4) como trabajo inmediatamente posterior a la entrega.
