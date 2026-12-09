# Migraciones

Los archivos `.sql` de esta carpeta son el esquema de RadarOfertas: PostgreSQL 17 + PostGIS (3.3.7 en Supabase y 3.5 en el entorno local, verificado el 15-11-2026). Se aplican **en orden alfabético** y se registran aquí abajo.

## Reglas (plan de desarrollo §7)

- **Una migración integrada no se edita nunca.** Todo cambio va en un archivo nuevo.
- **Números reservados** para que dos ramas no choquen: `0003` es de la 003, `0004` de la 004, `0005` de la 005 y `0006` de la 006. La 006 no necesita ninguna: no cambia el esquema (`specs/006-despliegue-ci/research.md`, D4). La 004 no usó la `0004` (no cambia el esquema: `revisado_por` y `revisado_at` existen desde la `0001`, `specs/004-cola-aprobacion/research.md`, D6); ese número lo tomó la 008 (`0004_reportes_control_cuenta.sql`, `specs/008-reportes-control-cuenta/research.md`, D1). La `0005` tampoco se usó (`specs/005-mapa-lista/research.md`, D3). La `0005` quedó reservada para la 009 (09-12-2026).
- **Toda tabla nueva activa la seguridad por filas** en su misma migración, como hace `0002`. Sin eso, Supabase la deja legible por su API de datos.
- **Toda migración es compatible hacia atrás** (ADR-009). El código que está en producción tiene que seguir funcionando con el esquema nuevo, porque la migración se aplica antes de publicar el código y porque una vuelta atrás en Vercel devuelve el código, no la base. Se permiten tablas nuevas, columnas que acepten vacío o tengan valor por defecto e índices. Borrar o renombrar una tabla o columna que el código vigente usa se hace en dos releases: primero el código deja de usarla y en el siguiente se borra.
- **Una migración se integra sola**, en su propio pull request, apenas esté lista.
- **Los datos de prueba no van aquí**: van en `db/seeds/` y nunca se cargan en Supabase.

## Dónde se aplican

| Entorno | Cómo | Quién |
|---|---|---|
| Local | Solo, al crear el volumen: `docker-compose.yml` monta esta carpeta en `docker-entrypoint-initdb.d`. Para reaplicarlas: `docker compose down -v`. La `0001` instala PostGIS en el esquema `extensions`, como en Supabase; por eso el servicio `db` arranca con ese esquema en la ruta de búsqueda (defecto corregido el 15-11-2026, pull request #11) | Cada integrante |
| CI | El trabajo `api` de `.github/workflows/ci.yml` corre cada `.sql` con `psql` sobre el servicio `db`, en cada pull request y en cada integración a `main` | GitHub Actions |
| Producción | A mano, en el proyecto de Supabase `sa-east-1`, al hacer cada release (ADR-009) | Quien integra el release a `production` |

**El CI es la red de seguridad**: si una migración tiene un error de sintaxis, el pull request que la trae no se puede integrar. Lo que el CI no puede detectar es una migración válida que falle solo contra los datos de producción.

## Cómo aplicar una migración en producción

Integrar una migración a `main` **no** la aplica en Supabase. Las migraciones se acumulan en `main` y se aplican todas juntas en el release, el pull request `main → production` que publica el código (ADR-009).

1. Abrir el pull request de release `main → production` y revisar en su diff qué archivos nuevos trae `db/migrations/`. Comparar con la tabla de abajo: las pendientes son las que no aparecen como aplicadas.
2. Comprobar que el CI de ese pull request está en verde: eso significa que todas las migraciones se aplicaron sobre una base vacía.
3. **Antes de integrar el release**, abrir el **editor SQL** del proyecto de Supabase, o `psql` contra la cadena de la base si se prefiere. Ejecutar cada archivo pendiente **completo**, en orden alfabético y en una sola transacción cuando el archivo lo permita.
4. Verificar que quedó: consultar la tabla o la columna que cada migración crea. No basta con que el editor no marque error.
5. Integrar el release con *Create a merge commit*. Vercel publica el código nuevo.
6. Llenar la fila de cada migración en la tabla de abajo, con la fecha, quién la aplicó, el número del pull request de release y cómo se verificó.
7. Avisar al equipo (§7 del plan de desarrollo).

Si una migración falla en el paso 3, el release no se integra hasta corregirla.

**Si una migración falla en producción**, no se "arregla" editando el archivo: se escribe una migración nueva que corrija el estado. El archivo que falló queda como está, para que el historial siga siendo legible.

## Registro de lo aplicado en producción

La única fuente de verdad sobre qué tiene la base de Supabase. El pull request que agrega una migración suma su fila con "No" en la segunda columna. Quien hace el release la completa al aplicarla.

| Archivo | Aplicada en producción | Quién | Release | Cómo se verificó |
|---|---|---|---|---|
| `0001_esquema_inicial.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa | Antes de ADR-009 | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0002_seguridad_por_filas.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa | Antes de ADR-009 | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0003_categorias_provisionales.sql` | Sí (fecha exacta **por confirmar**) | M. Figueroa y D. Soto | Antes de ADR-009 | D. Soto, el 15-11-2026, con consultas de solo lectura por el pooler: las seis tablas existen, la seguridad por filas está activa en todas y `categoria` tiene 7 filas |
| `0004_reportes_control_cuenta.sql` | Sí, el 09-12-2026, con `psql` por el pooler antes de integrar el release | TheAmazingLife (asistido por Claude Code) | #35 | Consulta posterior: el check de `oferta.estado` incluye `oculta`, existen `n_reportes` (integer, default 0), `revision_pendiente` e `inapropiado_desestimado` (boolean, default false) y las 7 ofertas siguieron presentes. Antes de aplicarla, `select version()` dio PostgreSQL 17.11 |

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
