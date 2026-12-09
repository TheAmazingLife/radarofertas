# Contrato: entornos y variables

**Fecha**: 2026-11-15 | **Plan**: [../plan.md](../plan.md) | **Especificación**: [../spec.md](../spec.md)

Lo que la 006 entrega al equipo (plan de desarrollo §5): qué variable necesita cada aplicación, en qué entorno se define, cuál es secreta y cómo se obtiene su valor. Si algo de esto no está cargado, la aplicación no funciona; si una variable secreta aparece en un archivo versionado, es un defecto que se corrige antes de integrar (FR-009).

## Proyectos y direcciones

| Aplicación | Proyecto | Directorio raíz | Dirección |
|---|---|---|---|
| PWA | `radarofertas-web` | `apps/web` | `https://radarofertas-web.vercel.app` |
| API | `radarofertas-api` | `apps/api` | `https://radarofertas-api.vercel.app` |

Las dos direcciones responden desde el 17-11-2026 ([quickstart.md](../quickstart.md), registro) y están copiadas en `AGENTS.md` (FR-011). El subdominio gratuito basta para E3; el dominio propio es un Could (PRD §4.3).

## Matriz de variables

### API (`apps/api`)

| Variable | Local | CI | Producción | ¿Secreta? | De dónde sale |
|---|---|---|---|---|---|
| `DATABASE_URL` | `postgresql://radar:radar@localhost:5432/radarofertas` | La misma, apuntando al servicio `db` del workflow | Cadena del pooler de Supabase, puerto **6543** | **Sí** | Panel de Supabase → Connect → *Transaction pooler*. Ver [despliegue.md](despliegue.md) §Base de datos |
| `CORS_ORIGINS` | `http://localhost:5173` | No se define; las pruebas no usan navegador | `https://radarofertas-web.vercel.app` | No | La dirección pública de la PWA |
| `JWT_SECRET` | Una clave local de 32 caracteres o más | `clave-solo-para-ci-con-mas-de-32-caracteres` | Una propia, generada una vez y guardada en Vercel | **Sí** | `python -c "import secrets; print(secrets.token_urlsafe(48))"` |
| `SESION_DIAS` | Sin definir (7 por defecto) | Sin definir | Sin definir | No | `config.py`; P-10 |
| `FOTOS_BACKEND` | `local` | `local` | **`r2`** | No | Si en producción queda `local`, la API responde 503: el disco de la función es temporal (research D2 de la 003) |
| `FOTOS_DIR` | Sin definir (directorio temporal) | Sin definir | **No se define** | No | Solo tiene efecto con `FOTOS_BACKEND=local` |
| `FOTOS_URL_BASE` | `http://localhost:8000/ofertas/fotos` | Sin definir | La dirección pública del bucket de R2 | No | Panel de Cloudflare → R2 → bucket → *Public access*. Ver [despliegue.md](despliegue.md) §Fotos |
| `R2_ENDPOINT_URL` | Vacía | Vacía | `https://<id-de-cuenta>.r2.cloudflarestorage.com` | No | Panel de Cloudflare → R2 → *API* → endpoint S3 |
| `R2_BUCKET` | Vacía | Vacía | Nombre del bucket de fotos | No | El que se cree: se propone `radarofertas-fotos` |
| `R2_ACCESS_KEY_ID` | Vacía | Vacía | Token de API de R2 | **Sí** | Cloudflare → R2 → *Manage API tokens* |
| `R2_SECRET_ACCESS_KEY` | Vacía | Vacía | Secreto del mismo token | **Sí** | Igual que la anterior; se muestra una sola vez |

### PWA (`apps/web`)

| Variable | Local | CI | Producción | ¿Secreta? | De dónde sale |
|---|---|---|---|---|---|
| `VITE_API_URL` | `http://localhost:8000` | No se define | La dirección pública de la API | No | Se define **antes** del build: Vite la incrusta en el paquete y cambiarla exige volver a desplegar |

### GitHub Actions (secretos del repositorio)

Ninguno todavía. El CI actual no necesita credenciales: usa la base del servicio `db` y una clave de prueba. Los secretos de la purga y del `pg_dump` llegan con esos workflows, después de E3 (research D9).

## Configuración de los proyectos de Vercel

| Opción | PWA | API | Por qué |
|---|---|---|---|
| Framework | Vite | Otro / ninguno | La API es una función Python, no un sitio |
| Build | `npm ci && npm run build` | Ninguno | La función se carga desde `api/index.py` |
| Directorio de salida | `dist` | — | Lo que produce Vite |
| Región | La de por defecto | `gru1` | Ya declarada en `apps/api/vercel.json`, junto a Supabase en `sa-east-1` (FR-012) |
| *Enable access to System Environment Variables* | No hace falta | **Sí** | Sin esto no existe `VERCEL` y la guardia de `fotos.py` no actúa (research D2 de la 003) |
| Despliegues de preview | Desactivados | Desactivados | CORS no los admite (research D6) |
| Rama de producción | `main` | `main` | RNF-P-3: integrar es publicar |

Al crear los proyectos (17-11-2026, J. San Martín) quedaron desactivados los previews en los dos y activado el acceso a las variables de sistema en la API: el nivel Hobby permite ambas cosas. **Por confirmar**: el nombre exacto de cada opción en el panel de Vercel.

## Valores ya verificados (15-11-2026)

| Dato | Valor | Cómo se verificó |
|---|---|---|
| `FOTOS_URL_BASE` de producción | `https://pub-422508011643422eb6e280cfc5134d7e.r2.dev` (no es secreta) | La API en local guardó una foto en el bucket y se leyó por esa dirección; el bucket no lista objetos |
| `R2_BUCKET` | `radarofertas-fotos` | La misma prueba |
| Puerto de `DATABASE_URL` | **6543**, sin `sslmode` | Consultas de solo lectura por el pooler, con la misma forma de conexión de `db.py` |
| Región de Supabase | `sa-east-1` | El host del pooler |
| Versiones en Supabase | PostgreSQL 17.11 y PostGIS 3.3.7 | Consulta a la base |

## Reglas que no se negocian

1. **Ningún valor secreto en el repositorio**, ni en su historial (FR-009, SC-005). Los `.env.example` llevan valores locales o vacíos.
2. **Producción nunca lleva `FOTOS_BACKEND=local`**: las fotos se perderían sin aviso.
3. **La PWA y la API se despliegan por separado**, pero se prueban juntas: cambiar `VITE_API_URL` sin desplegar deja la PWA apuntando a una dirección que no existe.
4. **Un cambio en `CORS_ORIGINS` se avisa al equipo el mismo día**: si se olvida, el navegador rechaza todas las llamadas aunque la API esté arriba.
