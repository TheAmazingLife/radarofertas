# Quickstart: Purga y respaldo

Cómo configurar, validar y restaurar. Contratos en [contracts/](contracts/) y decisiones en [research.md](research.md).

## 1. Configuración (la hace quien administra las cuentas)

Nada de esto va en el repositorio.

### Vercel (proyecto de la API)

| Variable | Valor |
|---|---|
| `PURGA_TOKEN` | Cadena aleatoria de 32 caracteres o más: `python -c "import secrets; print(secrets.token_urlsafe(48))"` |
| `CRON_SECRET` | Otra cadena aleatoria. Vercel la envía en el cron diario (research D7) |

Redesplegar la API después de cargarlas.

### GitHub (Settings → Secrets and variables → Actions → Secrets)

| Secreto | Valor |
|---|---|
| `PURGA_URL` | Dirección completa del endpoint, por ejemplo `https://<api>.vercel.app/purga` |
| `PURGA_TOKEN` | El mismo valor que en Vercel |
| `RESPALDO_DATABASE_URL` | Cadena del **pooler de Supabase en modo sesión** (puerto 5432 del pooler, no la conexión directa: los runners no tienen IPv6) |
| `R2_RESPALDO_ENDPOINT` | `https://<account_id>.r2.cloudflarestorage.com` |
| `R2_RESPALDO_BUCKET` | Bucket **privado** de respaldos, distinto del de fotos |
| `R2_RESPALDO_ACCESS_KEY_ID` / `R2_RESPALDO_SECRET_ACCESS_KEY` | Token de R2 con permiso de lectura y escritura **solo** sobre el bucket de respaldos |

Opcional y recomendado: regla de ciclo de vida de 7 días en el bucket de respaldos (panel de Cloudflare). El script ya borra las copias de más de 7 días (research D10).

## 2. Validación local de la purga

```bash
docker compose up db
cd apps/api
.venv/bin/python -m pytest tests/test_purga.py -v
```

Cubre los escenarios de la historia 1 (vencida, pendiente/rechazada/oculta, 25 h, vigente intacta, `evento_emisor` 91 vs 89 días), la idempotencia, los reintentos y la alerta (historia 3), el token y el barrido de huérfanas.

## 3. Validación local del respaldo y la restauración

Con la base de `docker compose` (o cualquier PostgreSQL 17 con PostGIS) y `pg_dump`/`pg_restore` 17 en la ruta:

```bash
DATABASE_URL=postgresql://radar:radar@localhost:5432/radarofertas RESPALDO_DIR=/tmp/respaldos db/respaldo/respaldar.sh
pg_restore --list /tmp/respaldos/radarofertas-*.dump    # solo TABLE DATA de usuario, evento_emisor y categoria
createdb -h localhost -U radar restaurada
time DATABASE_URL=postgresql://radar:radar@localhost:5432/restaurada db/respaldo/restaurar.sh /tmp/respaldos/radarofertas-*.dump
```

## 4. Validación en producción (después de integrar a `main`)

| # | Paso | Resultado esperado |
|---|---|---|
| 4.1 | Actions → "Purga y respaldo" → Run workflow con `respaldo = true` | Job verde; el log muestra los conteos de la purga y la clave de la copia |
| 4.2 | Revisar el bucket de respaldos | Aparece `respaldos/radarofertas-...dump` |
| 4.3 | Descargar la copia y `pg_restore --list` | Solo `usuario`, `evento_emisor` y `categoria` (ADR-007) |
| 4.4 | Restaurar en una base nueva (proyecto de Supabase de prueba o local) y cronometrar | ≤ 30 min (RTO) |
| 4.5 | Tras 24 h, revisar el historial del workflow | ~48 ejecuciones; anotar duración y minutos facturables |
| 4.6 | Tras 7 días, contar copias | 168 |

## 5. Restauración (procedimiento de emergencia)

1. Crear una base limpia: un proyecto nuevo de Supabase o una base sin esquema. `restaurar.sh` se niega a correr si la base ya tiene la tabla `usuario`: no restaura encima del esquema existente. Para reutilizar la misma base, hay que vaciarla antes (borrar el esquema `public` y recrearlo), sabiendo que eso borra también las ofertas vigentes.
2. Descargar la copia más reciente: `aws s3 cp s3://$R2_RESPALDO_BUCKET/respaldos/<copia>.dump . --endpoint-url $R2_RESPALDO_ENDPOINT`.
3. `DATABASE_URL=<cadena en modo sesión de la base nueva> db/respaldo/restaurar.sh <copia>.dump`: aplica `db/migrations/`, vacía `usuario`, `evento_emisor` y `categoria` y carga los datos.
4. Apuntar `DATABASE_URL` de la API a la base nueva y redesplegar.
5. Las ofertas no vuelven (ADR-007): quien publicó tiene que volver a publicar.

## 6. Registro de lo validado

| Qué | Resultado | Fecha | Fuente |
|---|---|---|---|
| Pruebas de la purga (`tests/test_purga.py`) contra PostGIS | En verde en el CI del PR #28, rebasado sobre `main` con la `0004` de la 008: 235 pruebas de la API pasan y ninguna se omite (`oculta` incluida); cobertura de `app/purga.py` 98 %, `app/routers/purga.py` 100 % (PostGIS 17-3.5); En local no se corrieron: esta máquina no tenía Docker ni PostGIS | 09-12-2026 | CI, job "API (Flake8 y Pytest)" |
| Flake8 de `apps/api` | Sin errores (local y CI) | 09-12-2026 | `python -m flake8` |
| `respaldar.sh` contra PostgreSQL 17.12 local (tablas mínimas, sin PostGIS) | La copia trae solo `TABLE DATA` de `categoria`, `evento_emisor` y `usuario`, aunque la base tenía `oferta` con filas | 09-12-2026 | `pg_restore --list` |
| Subida y retención de `respaldar.sh` con una `aws` simulada | Sube con la clave esperada y borra solo las copias anteriores al corte de 7 días | 09-12-2026 | Registro de llamadas de la `aws` simulada |
| Respaldo y restauración completos sobre PostGIS | En verde: la base de origen tenía una oferta; la copia (2.176 bytes) trajo solo las tres tablas y, restaurada en una base nueva desde las migraciones, quedó con `usuario` 1, `evento_emisor` 1, `categoria` 7 y `oferta` 0. El script informó 1 s, sobre una base casi vacía: no es el RTO de producción | 09-12-2026 | CI, paso "Respaldo y restauración" |
| Paso de purga del workflow contra un servidor falso | Repite mientras `quedan > 0`; con foto fallida avisa (`::warning::`) y termina bien; con `alerta` o HTTP 500, falla | 09-12-2026 | Ejecución local del `run` del paso |
| Sintaxis de los workflows | `actionlint` 1.7.12 sin observaciones | 09-12-2026 | `actionlint` |
| `vercel.json` con el cron | La vista previa de la API en Vercel se desplegó sin error (el cron solo corre en producción) | 09-12-2026 | Check "Vercel – radarofertas-api" del PR #28 |
| Primera purga en producción, a mano (`workflow_dispatch`, `respaldo = false`), tras el release #35 | La API respondió HTTP 200 `{"ofertas":7,"fotos":7,"fotos_fallidas":0,"huerfanas":0,"eventos":0,"quedan":0,"alerta":false,"huerfanas_error":false}`. Después, `select count(*) from oferta` dio 0. El job duró 4 s (05:33:49 a 05:33:53 UTC) | 09-12-2026 | Ejecución 48236956631 de Actions y consulta por el pooler |
| Bucket privado de respaldos y sus secretos (§1) | Creado el bucket `radarofertas-respaldos` con su token y cargados los cinco secretos de GitHub | 10-12-2026 | Panel de R2; Settings → Secrets and variables → Actions |
| Respaldo real contra Supabase y R2 (4.1 y 4.2) | En verde con una corrida manual (`respaldo = true`) de 25 s: copia de 3.416 bytes con solo `categoria`, `evento_emisor` y `usuario`, `Subida: respaldos/radarofertas-20261210T0320Z.dump` y `Retención de 7 días: 0 copias borradas; quedan 2` (las de 03:10 y 03:20 UTC). El objeto quedó en el bucket | 10-12-2026 | Log de la ejecución "Purga y respaldo"; panel de R2 |
| Defecto de `respaldar.sh` con la CLI real de AWS | La primera corrida real (03:10 UTC) subió la copia y falló en la retención: `aws s3api` no acepta `--only-show-errors` después del subcomando y `--endpoint-url` es una opción global (exit 252). Corregido en el commit `499011c`, en `main` desde el 10-12-2026, y confirmado con la corrida siguiente | 10-12-2026 | Log de las dos ejecuciones; `db/respaldo/respaldar.sh` |
| Purga y respaldo a mano (`workflow_dispatch`, `respaldo = true`) tras casi 17 h sin ejecuciones programadas (la última fue a las 08:35 UTC del 10-12) | En verde. La API respondió HTTP 200 `{"ofertas":14,"fotos":14,"fotos_fallidas":0,"huerfanas":0,"eventos":0,"quedan":0,"alerta":false,"huerfanas_error":false}`. Copia de 4.111 bytes con solo `categoria`, `evento_emisor` y `usuario`, `Subida: respaldos/radarofertas-20261211T0124Z.dump` y `Retención de 7 días: 0 copias borradas; quedan 4`. El job duró 27 s (01:24:18 a 01:24:45 UTC) | 11-12-2026 | Ejecución 48689844076 de Actions |
| `pg_restore --list` de una copia real (4.3) | **Por confirmar**: la copia existe en el bucket; falta descargarla y comprobar que solo trae `TABLE DATA` de las tres tablas | | |
| RTO medido en producción (4.4) | **Por confirmar**: el tiempo del CI no sirve como RTO (base vacía, misma máquina) | | |
| Duración y minutos facturables por ejecución (4.5) | **Por confirmar** | | |
| 168 copias tras 7 días (4.6) | **Por confirmar** | | |
