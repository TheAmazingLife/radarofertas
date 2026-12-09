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

1. Crear una base limpia (proyecto nuevo de Supabase o la misma base vaciada).
2. Descargar la copia más reciente: `aws s3 cp s3://$R2_RESPALDO_BUCKET/respaldos/<copia>.dump . --endpoint-url $R2_RESPALDO_ENDPOINT`.
3. `DATABASE_URL=<cadena en modo sesión de la base nueva> db/respaldo/restaurar.sh <copia>.dump`: aplica `db/migrations/`, vacía `usuario`, `evento_emisor` y `categoria` y carga los datos.
4. Apuntar `DATABASE_URL` de la API a la base nueva y redesplegar.
5. Las ofertas no vuelven (ADR-007): quien publicó tiene que volver a publicar.

## 6. Registro de lo validado

| Qué | Resultado | Fecha | Fuente |
|---|---|---|---|
| Pruebas de la purga contra PostGIS local | Por completar al implementar | | |
| Respaldo y restauración contra PostgreSQL 17 local | Por completar al implementar | | |
| Respaldo real contra Supabase y R2 (4.1 a 4.3) | **Por confirmar** | | |
| RTO medido en producción (4.4) | **Por confirmar** | | |
| Duración y minutos facturables por ejecución (4.5) | **Por confirmar** | | |
| 168 copias tras 7 días (4.6) | **Por confirmar** | | |
