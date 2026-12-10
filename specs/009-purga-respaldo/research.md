# Research: Purga y respaldo

Decisiones de la especificación 009, tomadas el 09-12-2026 por la sesión que la implementa, sin pasar por el equipo: el plazo de E4/E5 no dejaba margen (constitución VI). Ninguna contradice el PRD; las que lo precisan están listadas al final para que la sesión coordinadora las lleve al PRD. Lo que no se midió queda **por confirmar** (constitución V).

## D1. El disparador llama a un endpoint de la API, no a un script con conexión directa

- **Decisión**: `POST /purga` en la API, protegido con `Authorization: Bearer <PURGA_TOKEN>`. El workflow solo hace `curl`.
- **Razón**:
  - Es lo que piden el PRD §9.2 ("endpoint de purga protegido con token"; flecha "Purga → API, HTTPS con token") y FR-001.
  - La API ya tiene la conexión a la base y las credenciales del bucket de fotos. Con un script, GitHub tendría que guardar además las claves de escritura del bucket de fotos.
  - Un `curl` tarda segundos: no instala Python ni dependencias, y la ejecución cabe en un minuto facturable (D6).
  - La lógica se prueba con Pytest contra PostGIS con el mismo `TestClient` que el resto de la API, y el cron diario de Vercel (D7) puede llamar al mismo endpoint.
- **Alternativas**: script Python en el workflow con conexión directa (instalar dependencias cuesta ~30 s por ejecución, duplica secretos y deja dos caminos de código); función de base (`pg_cron`) para las filas y otro proceso para las fotos (partiría la purga en dos y `pg_cron` no puede borrar en R2).
- **Riesgos**: la función serverless tiene tiempo máximo; por eso cada llamada procesa a lo más 500 ofertas y responde `quedan` (D4).
- **Tiempos máximos** (revisión del PR #28): si la API se cuelga, el job no debe agotar la cuota de Actions. El `curl` espera 45 s y reintenta una vez; el job se corta a los 3 min. El cliente de R2 usa 5 s para conectar, 20 s de lectura y 2 intentos en total; la conexión a la base, 10 s. La purga confirma la transacción después de cada lectura, así que no retiene la conexión del pooler mientras llama a R2. Peor caso, una llamada a R2 colgada tarda ~50 s y el `curl` se corta antes: el job falla y llega el correo (D8).

## D2. Qué se purga y con qué criterio

- **Decisión**: se borra toda oferta con `expires_at <= now()` **o** `created_at <= now() - interval '24 hours'`, sin mirar `estado`. Así entran `pendiente`, `aprobada`, `rechazada` y `oculta` (P-3) sin depender de la migración `0004` de la 008. `reporte` y `confirmacion` caen por `on delete cascade` (`0001`). `evento_emisor` se borra con `created_at < now() - interval '90 days'` (P-14).
- **Razón**: el límite duro es desde la creación (constitución IV). Hoy `expires_at = created_at + 24 h` (`routers/ofertas.py`), pero P-2 sigue abierta: si algún día las 24 h corren desde la aprobación, el criterio por `created_at` mantiene las 25 h.
- **Margen**: con ejecuciones cada 30 min, una oferta se borra entre 24 h y 24 h 30 min después de creada, más el atraso del cron de GitHub (D6).

## D3. La foto se borra antes que la fila; la fila es la cola de reintentos

- **Decisión**: en cada ejecución: (1) se leen las ofertas vencidas; (2) se borran sus fotos en un lote; (3) se borran solo las filas cuya foto se borró. Si R2 falla, la fila queda y la siguiente ejecución vuelve a intentarlo. Sin tabla ni migración nuevas: la `0005` no se usa.
- **Razón**: FR-004 y FR-005 piden reintento sin efectos dobles. Borrar una foto que ya no existe no falla (contrato de la 003), así que repetir es seguro. Si la base falla entre el paso 2 y el 3, la fila queda sin foto, pero está vencida y ninguna consulta pública la devuelve; la siguiente ejecución la borra. Nunca queda una foto sin fila que la recuerde (salvo las huérfanas de D5).
- **Alternativas**: borrar la fila primero y anotar la clave en una tabla `foto_por_borrar` con un contador de intentos (exige migración `0005`, una tabla con RLS y más código; da un conteo exacto de fallos, que D8 obtiene de otra forma); transacción que abarque base y R2 (imposible: R2 no participa de la transacción).

## D4. Lotes de 500 ofertas por llamada

- **Decisión**: cada llamada procesa a lo más 500 ofertas, borra sus fotos con una sola `DeleteObjects` (el máximo de S3 es 1.000 claves) y responde cuántas `quedan`. El workflow repite la llamada mientras `quedan > 0`, hasta 5 veces.
- **Razón**: el piloto tiene ~150 ofertas vivas (RNF-R-1); el lote solo importa si la purga estuvo detenida. Valor **propuesto**, no medido.

## D5. Barrido de fotos huérfanas

- **Decisión**: cada ejecución lista las fotos del almacén con más de 24 h y borra las que no tienen fila en `oferta`.
- **Razón**: el contrato de fotos de la 003 (`contracts/fotos.md`, fila "Purga") advierte que, si falla la publicación y también el borrado compensatorio, queda una foto sin oferta que ninguna fila recuerda; sin barrido sobreviviría para siempre. Ninguna foto legítima tiene más de 24 h. Solo se tocan claves con el formato de `fotos.clave_valida`.
- **Costo**: una `ListObjectsV2` por ejecución (~1.440 al mes, contra 1 M de operaciones clase A gratuitas en R2).

## D6. Un solo workflow cada 30 minutos; minutos de Actions

- **Decisión**: `.github/workflows/purga-respaldo.yml` con dos horarios, `17 * * * *` (purga + respaldo) y `47 * * * *` (solo purga), en un único job. Lejos de :00, donde GitHub concentra la carga (ADR-001). También `workflow_dispatch` para correrlo a mano.
- **Estimación de minutos** (GitHub redondea cada job al minuto siguiente, <https://docs.github.com/en/billing/reference/actions-runner-pricing>): 48 ejecuciones al día × 30 días = **1.440 min/mes** (1.488 en un mes de 31 días) si cada ejecución tarda menos de 60 s. El plan Free incluye 2.000 min/mes para repositorios privados y Pro 3.000 (<https://docs.github.com/en/actions/reference/limits>). Con Free quedan ~500 min para el CI; con Pro, ~1.500. **Por confirmar**: el plan de la cuenta dueña (T021 de la 006) y la duración real de cada ejecución.
- **Por qué un solo job**: dos jobs (purga y respaldo) se redondearían por separado: 1.440 + 720 = 2.160 min/mes, más que la cuota Free.
- **Atraso del cron**: GitHub no garantiza la hora de un `schedule` y puede atrasarlo con carga alta. Con 30 min de período, un atraso de hasta ~30 min todavía deja el borrado antes de 25 h. **Por confirmar** con el historial real.
- **Riesgos declarados (los decide el equipo; revisión del PR #28, 09-12-2026)**:
  1. **Margen de la cuota**: con el plan Free, la purga se lleva ~1.440 a 1.488 de los 2.000 min/mes y deja al CI unos 500; el margen total queda alrededor de 12 a 15 % según cuántas veces corra el CI. Si se agota, se detienen la purga, el respaldo y el CI hasta el mes siguiente. No se mueve la purga a Vercel Schedules sin decisión del equipo y ADR.
  2. **Un `schedule` atrasado puede pasar de las 25 h**: si GitHub atrasa o se salta ejecuciones más de ~30 min seguidos, una oferta puede seguir en la base después de las 25 h. El cron diario de Vercel (D7) acota el peor caso a ~48 h, no a 25 h. La alerta (D8) avisa, pero no lo impide.
- **Solo en `main`**: GitHub ejecuta los `schedule` desde la rama por defecto; el workflow empieza a correr cuando se integre.
- **Si la cuota no alcanza**: Vercel ofrece ahora "Schedules", que en Hobby admite una ejecución cada 15 min con 15 min de variación (<https://vercel.com/docs/schedules/limits>); la purga podría moverse allá y dejar en Actions solo el respaldo horario (720 min/mes). Cambia el stack de la constitución, así que exige ADR. No se probó.

## D7. Cron diario de Vercel como respaldo de la purga: se mantiene

- **Decisión**: `apps/api/vercel.json` agrega un cron diario (`23 6 * * *`) a `/purga`. Vercel lo invoca con `GET` y `Authorization: Bearer <CRON_SECRET>` (<https://vercel.com/docs/cron-jobs/manage-cron-jobs>), así que el endpoint acepta `GET` y `POST`, y `PURGA_TOKEN` o `CRON_SECRET`.
- **Razón**: PRD §9.2 lo pide como respaldo. Si GitHub Actions se cae o se agota la cuota, el cron diario acota la vida de una oferta a ~48 h en vez de dejarla indefinida. Hobby solo permite un cron diario con precisión de ±59 min (<https://vercel.com/docs/cron-jobs/usage-and-pricing>); no reemplaza al workflow. No cuesta nada.
- **Si falta `CRON_SECRET`**, el `GET` del cron recibe 401 y no pasa nada más.

## D8. Alertas

- **Decisión**: la respuesta trae `alerta = true` si, al terminar, sigue en la base alguna oferta vencida hace más de 40 min (por `expires_at` o por `created_at + 24 h`). El workflow falla en ese caso y también si la API responde distinto de 200, si el respaldo falla o si `curl` no llega. GitHub envía un correo cuando falla un workflow programado (a quien modificó por última vez el `cron`).
- **Razón**: FR-005 pide alerta al tercer fallo consecutivo de una foto. Medir por antigüedad cuenta los fallos sin guardar estado (D3) y mide lo que importa: cuánto falta para las 25 h. El umbral era 60 min, pero la revisión del PR #28 (09-12-2026) notó que una oferta vencida hace 60 min ya tiene 25 h: la alerta llegaba cuando el límite ya se había incumplido. Con 40 min avisa con unos 20 min de margen.
- **Consecuencia aceptada**: con ejecuciones cada 30 min, la ejecución que pasa los 40 min es la segunda o la tercera después del vencimiento, así que la alerta puede salir en el segundo fallo y no en el tercero que pide FR-005. Es más estricta que lo pedido, no menos.
- **Respaldo (FR-012, P-16 propuesta)**: el correo llega desde el primer fallo, que incluye el caso de dos seguidos. P-16 sigue como propuesta.
- **Antes de la alerta**, un fallo de foto sale como `::warning::` en el log del job. También sale como `::warning::` si el barrido de huérfanas falla (`huerfanas_error`), por ejemplo si el token de R2 no puede listar el bucket; si no, fallaría en silencio.
- **Lotes**: si tras 5 llamadas todavía `quedan` ofertas (más de 2.500 vencidas), el paso termina bien con un `::warning::`; la siguiente ejecución sigue.

## D9. Respaldo: solo datos de las tres tablas; el esquema sale de las migraciones

- **Decisión**: `pg_dump --format=custom --data-only --table=public.usuario --table=public.evento_emisor --table=public.categoria`. Para restaurar: base limpia, migraciones de `db/migrations/` en orden, `truncate` de las tres tablas (la `0003` ya cargó `categoria`) y `pg_restore --data-only` (`db/respaldo/restaurar.sh`).
- **Razón**: responde lo que ADR-007 dejó abierto. El esquema, la seguridad por filas y PostGIS ya están versionados en las migraciones; un volcado con esquema de solo tres tablas no traería las demás ni las extensiones. El `truncate` evita duplicar `categoria`.
- **Versión de `pg_dump`**: Supabase usa PostgreSQL 17 y `ubuntu-latest` no trae el cliente 17; se usa `docker run postgres:17-alpine` (descarga de segundos, **por confirmar**).
- **Conexión**: por el pooler de Supabase en modo sesión (puerto 5432 del pooler), porque los runners de GitHub no tienen IPv6 y la conexión directa de Supabase Free lo exige (ADR-001). **Por confirmar** contra la base real (pregunta abierta de la especificación).
- **Credenciales**: se usa la cadena del rol dueño de las tablas. Un rol de solo lectura necesitaría `BYPASSRLS` (las tablas tienen RLS sin políticas y `pg_dump` se niega a respaldar filas filtradas); si Supabase lo permite, conviene crearlo después. Queda fuera de alcance.
- **Alternativas**: volcado con esquema de las tres tablas (restauración incompleta sin PostGIS ni las demás tablas); `pg_dump` completo (rompe ADR-007).

## D10. Nombre, ubicación y retención de las copias

- **Decisión**: `s3://$R2_RESPALDO_BUCKET/respaldos/radarofertas-AAAAMMDDTHHMMZ.dump`. Tras subir, el script borra las copias con más de 7 días. Se recomienda además una regla de ciclo de vida de 7 días en el bucket (ADR-001), configurada en el panel de Cloudflare.
- **Razón**: la retención no queda dependiendo solo de una configuración del panel que nadie revisa. Con una copia por hora quedan 168 (SC-003).
- **AWS CLI contra R2**: se fijan `AWS_REQUEST_CHECKSUM_CALCULATION=when_required` y `AWS_RESPONSE_CHECKSUM_VALIDATION=when_required`, igual que el cliente de la API (`fotos.py`), porque las versiones nuevas de la CLI agregan sumas que R2 puede no aceptar. **Por confirmar** contra el bucket real.

## D11. Qué registra la purga

- **Decisión**: una línea JSON `{"evento": "purga", "ofertas": n, "fotos": n, "fotos_fallidas": n, "huerfanas": n, "eventos": n, "quedan": n, "alerta": bool}`. Si R2 falla, se registra solo el tipo de la excepción. Nunca ids, claves de fotos, descripciones, correos ni posiciones (FR-014, RNF-M-3).

## Pendiente para el PRD y documentos compartidos

La sesión coordinadora decide cómo llevarlo al PRD; esta rama no edita `docs/prd/PRD.md`.

- C-15: la purga y el respaldo quedan construidos. El respaldo corre en producción desde el 10-12-2026 (bucket privado de R2, copia y retención en verde; `quickstart.md` §6); falta validar una copia real y medir el RTO.
- §9.2: la tabla dice "GitHub Actions cada hora"; ahora es cada 30 min para la purga y cada hora para el respaldo.
- ADR-007: la pregunta abierta (¿la copia lleva el esquema?) queda respondida por D9.
- Variables nuevas: `PURGA_TOKEN` y `CRON_SECRET` en Vercel; secretos del workflow en GitHub (quickstart).
