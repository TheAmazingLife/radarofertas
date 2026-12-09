# ADR-007 · El respaldo `pg_dump` incluye solo lo que persiste

| Campo | Valor |
|---|---|
| Estado | **Aceptada** |
| Fecha | 2026-11-15 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 7 (para E3, criterio C1) |
| Alcance | **Reemplaza en ADR-001 lo que se respalda** (consecuencia negativa 1: `pg_dump -Fc` de la base). Se mantiene el resto de esa consecuencia: job horario, bucket privado de R2, ciclo de vida de 7 días, token limitado al bucket, pooler en modo sesión, `postgresql-client-17` y el cron fuera de :00. Responde la pregunta P-38 del PRD. |

## Contexto

ADR-001 resolvió la falta de respaldos de Supabase Free con un `pg_dump -Fc` horario a un bucket privado de R2, con una regla de ciclo de vida de 7 días (RNF-D-2: RPO ≤ 60 min, RTO ≤ 30 min).

La purga no es negociable: borra físicamente las ofertas, sus votos, sus reportes y sus fotos a más tardar 25 h después de la creación (RF-10; `AGENTS.md`). Un respaldo completo guardado 7 días conserva esas filas hasta una semana más (PRD P-38).

## Disparador

Auditoría del PRD del 12-11-2026 (pregunta P-38): ADR-001 y RF-10 son incompatibles. No es una medición ni un riesgo materializado.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Respaldar solo las tablas que persisten** | **Elegida.** Es la propuesta de P-38. |
| B. Respaldar todo y acortar la retención | No alcanza. Una copia tomada en el instante *c* contiene ofertas creadas hasta 25 h antes. Para que ninguna fila pase de las 25 h, cada copia tendría que borrarse casi apenas se toma, y entonces no sirve para restaurar. |
| C. Respaldar todo durante 7 días y declarar la excepción | Incumple una restricción que el proyecto declara no negociable. |

## Decisión

1. **El respaldo contiene solo `usuario`, `evento_emisor` y `categoria`.** No contiene `oferta`, `reporte` ni `confirmacion`.
2. Se mantiene lo demás de ADR-001: frecuencia horaria, bucket privado de R2, 7 días de ciclo de vida y token limitado a ese bucket.

Al construir el job, que queda para después de E3 (PRD §14.2), se fijan el comando exacto y el procedimiento de restauración, y se cronometran contra el RTO. Una cosa queda abierta: si la copia lleva el esquema, o si se parte de las migraciones de `db/migrations/`. En el segundo caso, `categoria` ya viene cargada por la migración `0003`, y la restauración no debe duplicarla.

### Respuesta al construir el job (09-12-2026, especificación 009, PR #28)

- **La copia lleva solo datos** (`pg_dump --format=custom --data-only` de las tres tablas). Para restaurar se aplican las migraciones de `db/migrations/` en una base limpia, se vacían `usuario`, `evento_emisor` y `categoria` y se carga la copia con `pg_restore --data-only` (`db/respaldo/restaurar.sh`). El vaciado evita duplicar `categoria`. El esquema, la seguridad por filas y PostGIS ya están versionados en las migraciones (009 research D9).
- **`pg_dump` y `pg_restore` 17 corren en Docker** (`postgres:17-alpine`) en vez de instalar `postgresql-client-17`, porque Supabase usa PostgreSQL 17 y `ubuntu-latest` trae el cliente 16 (009 research D9). Reemplaza en este punto lo que ADR-001 decía sobre `postgresql-client-17`.
- **La retención de 7 días se calcula por el nombre del archivo**, que lleva la hora UTC (`radarofertas-AAAAMMDDTHHMMZ.dump`), no por `LastModified` (`db/respaldo/respaldar.sh`; 009 research D10). Se recomienda además la regla de ciclo de vida en el bucket.

## Consecuencias

**Positivas**
- La purga ≤ 25 h se cumple también en los respaldos.
- Las copias son más chicas, así que gastan menos egress y menos almacenamiento en R2.
- Las copias tienen menos datos de terceros: las fotos y las descripciones nunca entran en ellas.

**Negativas o a vigilar**
- **Una restauración pierde las ofertas vigentes,** como máximo las de las últimas 24 h, y quien las publicó tiene que volver a publicarlas. El RPO ≤ 60 min de RNF-D-2 queda cubriendo las cuentas y su historial (`evento_emisor`), no las ofertas.
- **Las copias siguen teniendo datos personales:** correos y hashes de contraseña (Ley 21.719). Se mantienen las medidas de ADR-001 (bucket privado y token limitado).
- **Cuánto se guarda `evento_emisor` sigue por confirmar** (PRD P-14). La copia lo conserva 7 días más allá de lo que se decida.
- Si se agrega una tabla que persiste, hay que agregarla al respaldo.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Ninguna copia contiene filas de `oferta`, `reporte` ni `confirmacion` | `pg_restore --list` sobre una copia real | Al construir el job (después de E3) |
| RTO ≤ 30 min (RNF-D-2) | Restaurar en un proyecto nuevo y cronometrar | Al construir el job (después de E3) |
| La copia horaria pesa ≤ 1 MB y tarda ≤ 60 s | Tamaño y duración del job | Al construir el job (después de E3) |

## Efecto verificado (completar en E3)

| Medición | Resultado | Veredicto |
|---|---|---|
| Contenido de una copia | En el CI (paso "Respaldo y restauración" de `ci.yml`, 09-12-2026): con una oferta en la base de origen, la copia trajo solo `usuario`, `evento_emisor` y `categoria`. Restaurada desde las migraciones en una base nueva, quedaron 1, 1 y 7 filas y `oferta` vacía (009 quickstart §6). Falta `pg_restore --list` sobre una copia real de producción | Cumple en el CI |
| RTO medido | **Por confirmar**. El script tardó 1 s en el CI sobre una base casi vacía y en la misma máquina: no sirve como RTO de producción | *Pendiente* hasta cargar los secretos (009, T026) |
| Tamaño y duración de la copia | **Por confirmar** en producción. En el CI la copia pesó 2.176 bytes, sobre una base casi vacía | *Pendiente* (009, T026) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| ADR-001 | Campo Estado: lo que se respalda queda reemplazado por este ADR | Hecho (15-11-2026) |
| PRD | RNF-D-2 (§6.2), retención (§8.4), P-38 en §13.3 y C-2 en el registro de cambios (§15) | Hecho (15-11-2026) |
| Workflow de `pg_dump` (`.github/workflows/purga-respaldo.yml`, `db/respaldo/`) | Respaldar solo `usuario`, `evento_emisor` y `categoria` | Hecho (PR #28) |

## Fuentes

- ADR-001, consecuencia negativa 1.
- PRD §13.2 (P-14 y P-38) y RF-10.
- `AGENTS.md`, "Restricciones que no se negocian" (purga ≤ 25 h).
- `db/migrations/0001_esquema_inicial.sql` (tablas) y `0003` (catálogo de categorías).
- `specs/009-purga-respaldo/research.md`, D9 y D10, y `quickstart.md` §6.
