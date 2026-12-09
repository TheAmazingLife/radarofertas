# Mediciones RadarOfertas (09-12-2026)

Rama `docs/rama-production-y-releases` (main + 1 commit de documentación). No se editó nada del repo.
Cada valor se midió en esta sesión; lo que no se pudo medir está marcado como NO MEDIDO.

## Entorno
- Máquina: macOS 27.0.1 (Darwin 27.0.0), `uname -m` = arm64.
- Node v26.5.0, npm 11.17.0 (AGENTS.md exige Node 22 o superior).
- Python 3.14.10 (venv creado con `/opt/homebrew/bin/python3.14`; AGENTS.md exige 3.12 o superior).
- Docker: NO INSTALADO (`docker: command not found`; tampoco colima, podman ni orbstack).
- Chrome 158.0.8127.108, Lighthouse 13.7.0 (`npx lighthouse`), emulación móvil por defecto, throttling `devtools`.
- Red: conexión doméstica desde Chile (huso -03). Los tiempos de producción incluyen esa red.

## 1. Cobertura de la API (RNF-M-1, meta 75 %). Parcial: sin base de datos
Comando (desde `apps/api`, venv fuera del repo, `JWT_SECRET` aleatorio desechable en el entorno):
`python -m pytest --cov=app --cov-report=term -p no:cacheprovider`

Resultado: **59 passed, 99 skipped, 0 failed** (0,58 s).
Las 99 omitidas son las de integración: "Sin base de datos: levanta `docker compose up db`". No se pudo levantar la base porque Docker no existe en esta máquina. En el puerto 5432 hay un PostgreSQL 14 propio del usuario, sin el rol `radar` ni PostGIS (comprobado con `psql` de solo lectura); NO se usó ni se modificó. Por eso **la cobertura es la de las pruebas que no necesitan base y no representa la cobertura real del CI**, que sí corre las 158.

| Módulo | Stmts | Miss | Cover |
|---|---|---|---|
| app/seguridad.py | 37 | 1 | 97 % |
| app/identidad.py | 30 | 11 | 63 % (sin BD) |
| app/config.py | 24 | 0 | 100 % |
| app/db.py | 9 | 2 | 78 % |
| app/fotos.py | 63 | 0 | 100 % |
| app/main.py | 17 | 0 | 100 % |
| app/registro.py | 18 | 0 | 100 % |
| app/routers/auth.py | 49 | 24 | 51 % |
| app/routers/consultas.py | 65 | 20 | 69 % |
| app/routers/moderacion.py | 55 | 26 | 53 % |
| app/routers/ofertas.py | 126 | 83 | 34 % |
| **TOTAL** | 493 | 167 | **66 %** |

- T032 (spec 001): `seguridad.py` 97 % cumple. `identidad.py` 63 % NO alcanza 75 % en esta corrida, pero sus pruebas (`tests/test_identidad.py`, 7 casos) están todas omitidas por falta de BD; el valor real con base es **Por confirmar**: repetir con Docker.
- RNF-M-1 (API): NO CONCLUYENTE. Total sin BD 66 % < 75 %; con BD, por confirmar.

## 2. Cobertura de la PWA (RNF-M-1) y build
Comando (desde `apps/web`): `npm ci`; `npm i --no-save --no-package-lock @vitest/coverage-v8@2.1.9` (faltaba el proveedor; `git status` quedó limpio, `package.json` y lockfile intactos); `npx vitest run --coverage --coverage.provider=v8`.

Resultado: **20 archivos, 142 pruebas pasadas, 0 falladas** (0,86 s).

| Archivo | Stmts | Branch | Funcs | Lines |
|---|---|---|---|---|
| captura/dimensiones.ts | 100 | 100 | 100 | 100 |
| captura/comprimir.ts | 100 | 100 | 100 | 100 |
| captura/estadoUbicacion.ts | 100 | 100 | 100 | 100 |
| captura/exif.ts | 90,54 | 88,67 | 100 | 90,54 (sin cubrir: 24, 47-49, 54-56) |
| **Total "All files"** | **22,34** | 83,4 | 66,66 | 22,34 |

- T026 (spec 002): los cuatro archivos superan 75 %. **Cumple.**
- El total de 22,34 % incluye los componentes `.tsx` (sin pruebas, 0 %). La meta RNF-M-1 es "lógica de negocio y cálculos", así que el total global no es la medida del RNF. Todos los módulos de lógica (`api.ts`, `estado.ts`, `haversine.ts`, `validar.ts`, `borrador.ts`, `almacen.ts`, etc.) están entre 96 y 100 %. Qué cuenta como "lógica" queda **por confirmar**; no se filtró ninguno.

Build: `npm run build` (`tsc --noEmit && vite build`), 2,3 s, sin errores.
- `dist/` = 684 KB en disco (`du -sk`).
- JS principal `index-*.js` 414,30 kB (gzip 126,60 kB); chunk `PaginaPrueba` 2,10 kB (gzip 0,96 kB); CSS 40,54 kB (gzip 12,16 kB); 7 fuentes Inter woff2 de 10 a 85 kB; `index.html` 0,53 kB.
- Sin meta de tamaño en el PRD §6 consultado: no se evalúa cumplimiento.

## 3. T023 de la 006 (RNF-P-1, ≤ 15 min): NO MEDIDO
Comando previsto: `docker compose down -v; time docker compose up --build -d` + `curl -sf localhost:8000/health`.
No se pudo ejecutar: Docker no está instalado en esta máquina (`docker: command not found`). No se estima. Además, aunque se instalara, la medición exigiría descargar imágenes base, así que tendría que decir si estaban en caché (si lo estaban, no cumple "máquina limpia"). Queda pendiente para una máquina con Docker.

## 4. Producción (solo lectura, GET, 09-12-2026 ~01:37 -03)
Comando: `curl -s -o /dev/null -w "%{http_code} %{time_total}\n" <url>` x 10 secuenciales (sin pausa).

| Endpoint | 10 códigos | Mediana | Máx | Mín |
|---|---|---|---|---|
| GET https://radarofertas-api.vercel.app/health | 200 x10 | 0,449 s | 2,001 s | 0,312 s |
| GET https://radarofertas-api.vercel.app/ofertas/categorias | 200 x10 | 0,478 s | 0,537 s | 0,273 s |

Tiempos /health (s): 2,001; 0,480; 0,312; 0,429; 0,469; 0,378; 0,523; 0,601; 0,401; 0,382.
Tiempos /categorias (s): 0,506; 0,278; 0,362; 0,486; 0,367; 0,273; 0,537; 0,470; 0,528; 0,511.
El 2,0 s fue la primera solicitud de la serie; es compatible con un arranque en frío pero no se verificó la causa.

- RNF-R-4 (primera respuesta tras inactividad ≤ 3 s): la primera solicitud de /health tardó 2,0 s (< 3 s). Es n = 1 y no se garantizó 30 min de inactividad previos; la prueba del RNF pide 20 solicitudes tras 30 min sin tráfico. **No concluyente.**
- RNF-R-1 (p95 ≤ 400 ms en radio 5 km, 10 VU): NO MEDIDO. Requiere k6, sobre `/ofertas` con 150 ofertas sintéticas, y no se hizo carga sobre producción. Las 10 muestras de /categorias (mediana 0,478 s, desde red doméstica y secuenciales) no sustituyen esa prueba.

### Lighthouse móvil, https://radarofertas-web.vercel.app (Chrome 158, Lighthouse 13.7.0)
Comando perf: `npx lighthouse https://radarofertas-web.vercel.app --preset=perf --output=json --chrome-flags="--headless=new --no-sandbox"` (salida en `lh/perf.json`).
Una segunda corrida con las categorías por defecto (`lh/all.json`) dio otros valores; la varianza entre corridas es alta, por eso se reportan ambas.

| Corrida | Performance | LCP | TBT | CLS | FCP |
|---|---|---|---|---|---|
| `--preset=perf` (04:37 UTC) | 0,78 | 4,8 s | 0 ms | 0,005 | 2,4 s |
| categorías por defecto (04:38 UTC) | 0,90 | 3,4 s | 0 ms | 0,005 | 1,9 s |

Otras categorías (corrida por defecto): accesibilidad 1,00; buenas prácticas 0,92; SEO 0,83.

PWA / instalabilidad: **NO MEDIDO con Lighthouse.** Lighthouse 13.7.0 ya no tiene la categoría `pwa` (`--only-categories=pwa` falla y la lista de categorías no la incluye). Comprobaciones manuales de solo lectura (no son una puntuación):
- `index.html` enlaza `/manifest.webmanifest` (200). El manifiesto tiene `display: standalone`, `start_url: "/"`, pero **`"icons": []`** (sin íconos; `apps/web/public/` solo contiene el manifiesto).
- `/sw.js` responde 200 con `content-type: text/html` (es el fallback de la SPA, no un service worker); el código no registra service worker ni usa vite-plugin-pwa (`grep` en `src`, `package.json`, `vite.config.ts` sin resultados).
- Con un manifiesto sin íconos y sin service worker, la PWA probablemente no cumple los criterios de instalabilidad de Chrome; no se verificó en el navegador. **Por confirmar.**

Cumplimiento: RNF-U-1 pide "Lighthouse CI ≥ 90" para accesibilidad en las 4 vistas; solo se midió la portada (accesibilidad 1,00). No hay meta de LCP en el PRD §6 consultado; las metas de rendimiento relacionadas (RNF-R-x) son de API.

## 5. Resumen RNF / meta / medido / cumple
| RNF o tarea | Meta | Medido | Cumple |
|---|---|---|---|
| RNF-M-1 API (T032, 001) | ≥ 75 % lógica | Total 66 % sin BD (99 de 158 pruebas omitidas); seguridad 97 %; identidad 63 % sin BD | No concluyente (sin Docker) |
| RNF-M-1 PWA (T026, 002) | ≥ 75 % | dimensiones, comprimir, estadoUbicacion 100 %; exif 90,54 %; total global 22,34 % (incluye .tsx sin pruebas) | Sí en los 4 archivos de T026 |
| RNF-P-1 (T023, 006) | ≤ 15 min | No medido: Docker no instalado | No medido |
| RNF-R-4 | ≤ 3 s tras inactividad | 1.ª solicitud de la serie 2,0 s (n = 1, inactividad no controlada) | No concluyente |
| RNF-R-1 | p95 ≤ 400 ms (k6) | No medido (sin k6, sin carga a producción); mediana /categorias 0,478 s secuencial | No medido |
| Lighthouse móvil portada | sin meta propia | Perf 0,78 y 0,90; LCP 4,8 y 3,4 s; TBT 0 ms; CLS 0,005 | n/a |
| PWA instalabilidad | n/a | Lighthouse 13 no la mide; manifiesto sin íconos, sin service worker | Por confirmar (probable no) |
| Build PWA | sin meta | dist 684 KB; JS 414,30 kB (gzip 126,60 kB) | n/a |

Qué falta: instalar Docker para re-medir (1) con BD y (3), y correr k6 para RNF-R-1.
