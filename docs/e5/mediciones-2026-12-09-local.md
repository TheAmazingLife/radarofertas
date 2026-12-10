# Mediciones RadarOfertas con base de datos local (09-12-2026)

Completa `mediciones-2026-12-09.md`, hecha el mismo día en un computador sin Docker. Esta se hizo con la base de datos en un contenedor, sobre el commit `691aa32` de `main` (specs 001 a 012 y rediseño de ADR-010). No se editó código del repositorio. Lo que no se pudo medir dice NO MEDIDO.

## Entorno

- Fedora 45, x86-64. Podman 6.2.1 en modo sin root (en lugar de Docker).
- Base: imagen `docker.io/postgis/postgis:17-3.5` (la del `docker-compose.yml`), PostgreSQL 17.5, migraciones 0001 a 0004 aplicadas al crear el contenedor. Puerto publicado solo en `127.0.0.1`.
- API: imagen construida con `apps/api/Dockerfile` (Python 3.12-slim, un proceso de `uvicorn` sin `--reload`), con límite de memoria de 512 MB (`podman run -m 512m`), red del anfitrión.
- Pruebas de la API: Python 3.14.10 en un entorno virtual fuera del repositorio. PWA: Node 25.9.0.
- Las cifras de latencia son de la máquina local, sin red de por medio. No son las de producción (Vercel y Supabase).

## 1. Cobertura de la API (RNF-M-1, meta 75 %)

Comando (desde `apps/api`, con la base arriba): `python -m pytest --cov=app --cov-report=term -p no:cacheprovider -q`

Resultado: **299 pasadas, 0 omitidas, 0 falladas** (34,5 s). **Total 96 %** (961 sentencias, 43 sin cubrir).

| Módulo | Sentencias | Sin cubrir | Cobertura |
|---|---|---|---|
| app/baja.py | 37 | 0 | 100 % |
| app/config.py | 26 | 0 | 100 % |
| app/control_cuenta.py | 47 | 0 | 100 % |
| app/db.py | 9 | 0 | 100 % |
| app/fotos.py | 92 | 2 | 98 % |
| app/identidad.py | 31 | 0 | 100 % |
| app/main.py | 23 | 0 | 100 % |
| app/purga.py | 65 | 1 | 98 % |
| app/registro.py | 18 | 0 | 100 % |
| app/routers/auth.py | 56 | 2 | 96 % |
| app/routers/confirmaciones.py | 61 | 5 | 92 % |
| app/routers/consultas.py | 65 | 6 | 91 % |
| app/routers/cuenta.py | 39 | 3 | 92 % |
| app/routers/mis_ofertas.py | 29 | 0 | 100 % |
| app/routers/moderacion.py | 55 | 7 | 87 % |
| app/routers/ofertas.py | 156 | 7 | 96 % |
| app/routers/purga.py | 21 | 0 | 100 % |
| app/routers/reportes.py | 94 | 9 | 90 % |
| app/seguridad.py | 37 | 1 | 97 % |

Veredicto: **cumple**.

## 2. Cobertura de la PWA (RNF-M-1)

Comandos (desde `apps/web`): `npm ci`; `npm i --no-save --no-package-lock @vitest/coverage-v8@<versión de vitest>`; `npx vitest run --coverage --coverage.provider=v8`. `git status` quedó limpio.

Resultado: **34 archivos, 262 pruebas pasadas, 0 falladas**.

- Total global (sentencias): **14,07 %**, con los componentes `.tsx`, que no tienen pruebas.
- Solo los archivos `.ts`: 884 de 1.498 sentencias, **59,0 %**.
- Los 30 módulos `.ts` con pruebas: entre **90 % y 100 %**. Los más bajos son `cuenta/publicaciones.ts` (90 %), `captura/exif.ts` (90,54 %), `moderacion/apiRevisiones.ts` (91,3 %) y `cuenta/baja.ts` (92,3 %).
- 11 módulos `.ts` sin pruebas (0 %):
  - `mapa/useOfertasCercanas.ts` (123 sentencias) y `mapa/useFiltros.ts` (54): hooks de React.
  - `captura/procesarFoto.ts` (144), `captura/geolocalizar.ts` (50) y `pwa/registrar.ts` (50): dependen de API del navegador.
  - `ui/estilos.ts` (69), `ui/pin.ts` (35), `captura/tipos.ts` (30), `ui/categorias.ts` (26), `captura/index.ts` (5) y `shell/rutas.ts` (4): constantes, tipos o reexportaciones.

Veredicto: **parcial**. Cumplen los módulos de lógica con pruebas. `procesarFoto.ts` y los dos hooks tienen lógica sin pruebas propias. Qué archivos cuentan como "lógica" no está fijado.

## 3. CI-1: consulta de ofertas cercanas con y sin índice GiST

Script: `docs/e5/scripts/bench_gist.py` (`python -I bench_gist.py apps/api`). Usa la consulta `_CONSULTA` de `app/routers/consultas.py`, importada tal cual, con `limite = MAXIMO_OFERTAS` (500).

- Datos: N ofertas aprobadas y vigentes, con posición al azar y semilla fija `20261209`, en el rectángulo de servicio (`AREA_SERVICIO`: lat −37,15 a −36,50; lon −73,25 a −72,85). Se cargan con `COPY` y después se corre `ANALYZE`.
- Consulta: radio de 5 km desde la Plaza de la Independencia (−36,8270; −73,0503).
- Medición: 20 ejecuciones de calentamiento y luego 200 cronometradas desde el cliente (`psycopg`, `time.perf_counter`, incluye leer las filas). Después, `EXPLAIN (ANALYZE)` para ver el plan.
- Sin índice: `DROP INDEX oferta_ubicacion_gist` y `ANALYZE`; al terminar se vuelve a crear.

| Ofertas | Filas en el radio | Con GiST p50 / p95 | Sin GiST p50 / p95 | Plan con índice | Plan sin índice |
|---|---|---|---|---|---|
| 100 | 1 | 0,123 / 0,188 ms | 0,169 / 0,191 ms | usa `oferta_ubicacion_gist` | Seq Scan |
| 1.000 | 34 | 0,234 / 0,266 ms | 1,350 / 1,555 ms | usa `oferta_ubicacion_gist` | Seq Scan |
| 10.000 | 299 | 2,219 / 2,722 ms | 14,076 / 18,138 ms | usa `oferta_ubicacion_gist` | Seq Scan |

Tiempo de ejecución en el servidor según `EXPLAIN ANALYZE` (una ejecución): con GiST 0,065 / 0,167 / 1,124 ms; sin GiST 0,220 / 0,930 / 17,658 ms.

Lectura: con 10² ofertas el índice no cambia el tiempo. Desde 10³, sin índice, el tiempo crece con el total de filas. Con 10⁴, el índice baja el p95 unas 6,7 veces. Las ofertas sintéticas se borraron al terminar.

## 4. RNF-S-3 en producción: TLS y HSTS (solo lectura)

Comandos:

- `openssl s_client -connect <host>:443 -servername <host> -tls1_2` y `-tls1_3`.
- Para TLS 1.1: `OPENSSL_CONF=/dev/null openssl s_client ... -tls1_1 -cipher 'DEFAULT:@SECLEVEL=0'`. La política criptográfica de Fedora prohíbe TLS 1.1 en el cliente, así que sin esto el rechazo sería del cliente y no del servidor.
- `curl -sI https://<host>` para las cabeceras.

| Host | TLS 1.1 | TLS 1.2 | TLS 1.3 | HSTS |
|---|---|---|---|---|
| radarofertas-api.vercel.app | rechazado por el servidor (alerta 70, *protocol version*) | aceptado (ECDHE-RSA-AES128-GCM-SHA256) | aceptado (TLS_AES_128_GCM_SHA256) | `max-age=63072000; includeSubDomains; preload` |
| radarofertas-web.vercel.app | rechazado por el servidor (alerta 70) | aceptado | aceptado | igual |

Veredicto: **cumple en tránsito**. El cifrado en reposo no se puede medir desde fuera: depende de la documentación de Supabase y R2. No se corrió SSL Labs.

## 5. PWA instalable en producción (solo lectura)

`GET https://radarofertas-web.vercel.app/manifest.webmanifest` → 200, `application/manifest+json`, con `display: standalone`, `start_url: "/"` e íconos de 192×192 y 512×512 (dos de 512). `GET /sw.js` → 200, `application/javascript`. `index.html` enlaza el manifiesto.

La medición de la madrugada encontró el manifiesto sin íconos y `/sw.js` respondido por la SPA. Eso ya no ocurre tras el release del PR #35. NO MEDIDO: la instalación en un teléfono Android o iPhone.

## 6. Defecto: `R2_ENDPOINT_URL` mal escrita

Con `FOTOS_BACKEND=r2`, las cuatro variables de R2 presentes y `R2_ENDPOINT_URL='cuenta.r2 mal escrita'`, llamar a `app.fotos.almacen()` lanza `ValueError: Invalid endpoint` al crear el cliente de `boto3`. No lanza la `HTTPException` 503, así que FastAPI responde 500. El defecto sigue abierto en `691aa32` (spec 003, tasks T026).

## 7. GitHub Actions: duración de la purga

Ejecuciones manuales 48236956631 y 48243553962 del workflow `purga-respaldo.yml`: 8 s y 16 s (`gh api .../actions/runs/<id>/timing`, `run_duration_ms`). La API informa 0 ms facturables, aunque el repositorio es privado: no sirve para confirmar el cobro. GitHub redondea cada job al minuto, así que se cuenta 1 min por ejecución, como supone `specs/009-purga-respaldo/research.md` D6.

Al 09-12-2026, el workflow no registraba ninguna ejecución programada (`gh run list --workflow purga-respaldo.yml`: solo 2, ambas `workflow_dispatch`). Se revisó a las 16:03, a las 16:33 y a las 18:42 UTC. Estaba en `main` desde las 05:33 UTC por lo menos, la hora de su primera ejecución manual.

## 8. TC-13: carga con k6 (RNF-R-1) y memoria de la API (RNF-P-2)

Script: `docs/e5/scripts/tc13.js`. Se corrió con `podman run --rm --userns keep-id --network host -v <dir>:/w:Z docker.io/grafana/k6 run --summary-export /w/tc13-summary.json /w/tc13.js`, entre las 16:12 y las 16:24 UTC.

- Datos: 150 ofertas sintéticas aprobadas y vigentes, cargadas con `docs/e5/scripts/tc13-ofertas.sql`, al azar en el área urbana de Concepción y Talcahuano (lat −36,88 a −36,76; lon −73,13 a −72,98). `random()` no tiene semilla: otra corrida no repite los mismos puntos. En esta corrida, 66 quedaron a menos de 5 km de la Plaza de la Independencia.
- Fases: `carga`, 10 VU durante 10 min, y luego `estres`, 50 VU durante 2 min. Cada iteración hace `POST /ofertas/cercanas` con un punto al azar en esa misma área y `radio_km: 5`.
- Las VU repiten sin pausa entre solicitudes, así que el tráfico (unas 100 solicitudes/s) es muy superior al de 10 personas reales mirando el mapa.
- Destino: la API en un contenedor local con límite de 512 MB y la base local. Sin red de por medio, sin Vercel y sin Supabase.
- k6, la API y la base corrieron en el mismo computador y compitieron por la CPU. Eso empeora las latencias respecto de una API con la máquina para ella sola.

| Fase | Solicitudes | Fallidas | p50 | p90 | p95 | p99 | máx. |
|---|---|---|---|---|---|---|---|
| carga (10 VU, 10 min) | 61.131 | 0 | 92,9 ms | 131,9 ms | **148,1 ms** | 204,0 ms | 500,4 ms |
| estres (50 VU, 2 min) | 13.157 | 0 | 450,7 ms | 575,6 ms | 623,7 ms | 780,4 ms | 1.220,5 ms |

Memoria de la API: `podman stats` cada 5 s durante la prueba, 141 muestras. Mínimo 48,8 MB y **máximo 86,5 MB**, con un límite de 512 MiB. CPU máxima 189 % (casi dos núcleos).

Veredicto:

- RNF-R-1: **cumple en local**, con p95 de 148 ms frente a 400 ms con 10 VU. En producción NO MEDIDO: no se cargó Vercel ni Supabase, por la cuota de egress y porque no se acordó.
- RNF-P-2: **cumple**, con un máximo de 86,5 MB frente a 512 MB, incluso con 50 VU.

Al terminar se borraron las 150 ofertas y la cuenta sintética.

## 9. Análisis estático con Semgrep (RNF-S-5)

Comando:

```
podman run --rm -v <repo>/apps:/src:ro -w /src docker.io/semgrep/semgrep semgrep scan --metrics=off \
  --config p/python --config p/typescript --config p/react --config p/owasp-top-ten --config p/secrets \
  --exclude node_modules --exclude dist --json
```

Versión 1.187.0. Las reglas se descargaron del registro de Semgrep el 09-12-2026. Se analizaron 200 archivos, sin errores de análisis.

| Severidad | Regla | Archivo |
|---|---|---|
| ERROR (alta) | `dockerfile.security.missing-user` | `apps/api/Dockerfile:10` |
| ERROR (alta) | `dockerfile.security.missing-user` | `apps/web/Dockerfile:11` |

Ninguno de los dos Dockerfile declara `USER`, así que el proceso corre como root dentro del contenedor. Afecta al entorno local y a la imagen de contingencia de R-10. No afecta a producción, que corre en funciones de Vercel sin esas imágenes. En el código de la API y de la PWA hubo **0 hallazgos**.

Veredicto: **no cumple** la meta de 0 hallazgos altos (2 en los Dockerfile). NO MEDIDO: OWASP ZAP baseline.

## 10. Latencia de `/auth/registro` y `/auth/sesion` (spec 001, research D1)

Son 20 solicitudes secuenciales a cada ruta con `curl` contra la API local de §8, con cuentas `latN@example.com` que se borraron al terminar. Incluyen el hash Argon2id con los parámetros de `app/seguridad.py`.

| Ruta | Códigos | p50 | p95 (20 muestras) | mín. | máx. |
|---|---|---|---|---|---|
| `POST /auth/registro` | 20 × 201 | 66 ms | 69 ms | 61 ms | 73 ms |
| `POST /auth/sesion` | 20 × 200 | 64 ms | 67 ms | 60 ms | 94 ms |

Un inicio de sesión con un correo que no existe también tardó unos 60 ms, porque calcula un hash igual. Así no revela por el tiempo si la cuenta existe.

En Vercel: NO MEDIDO. Una función serverless puede tener menos CPU que este computador, y el primer llamado suma el arranque en frío.
