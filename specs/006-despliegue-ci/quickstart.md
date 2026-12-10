# Quickstart: validar el despliegue

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md) | **Variables**: [contracts/entornos.md](contracts/entornos.md)

Cómo comprobar que la especificación funciona, en orden. Cada paso tiene un resultado esperado; si no se cumple, la historia correspondiente no está lista. Las direcciones se toman de `AGENTS.md` una vez creados los proyectos.

## Antes de empezar

| Requisito | Cómo se comprueba |
|---|---|
| Proyectos de Vercel creados y con las variables cargadas | [contracts/entornos.md](contracts/entornos.md), tabla por tabla |
| Base de Supabase con el esquema aplicado | `db/migrations/README.md` sin filas "pendiente" |
| Bucket de R2 público y con el token cargado | La dirección del bucket abre en el navegador |
| `main` protegida con los dos trabajos del CI | GitHub → Settings → Branches |

## 1. La aplicación está publicada (historia 1)

| # | Paso | Resultado esperado |
|---|---|---|
| 1.1 | Abrir la dirección pública de la PWA en un teléfono con datos móviles, sin wi-fi | Carga por HTTPS y muestra el mapa (SC-001) |
| 1.2 | Abrir `https://<api>/health` | Responde 200 con el estado, sin consultar la base (RNF-D-1) |
| 1.3 | Publicar una oferta desde el teléfono | La foto llega a R2 y la oferta aparece `pendiente` (003) |
| 1.4 | Copiar la dirección de la foto publicada y abrirla en una ventana privada | Se ve la foto; no se puede listar el bucket |
| 1.5 | Llamar a la API desde un origen que no está en `CORS_ORIGINS` | El navegador rechaza la llamada; desde la PWA publicada, la acepta |

**Si falla 1.3 o 1.4**: revisar que `FOTOS_BACKEND=r2` y las cuatro variables de R2 estén cargadas. Con `local`, la API responde 503 a propósito.

## 2. Cada cambio se verifica y se despliega solo (historia 2)

| # | Paso | Resultado esperado |
|---|---|---|
| 2.1 | Abrir un pull request con un error de lint en la PWA | El trabajo de la PWA falla y el botón de integrar está bloqueado |
| 2.2 | Abrir un pull request correcto | Los dos trabajos en verde, con el resultado visible en el pull request (SC-002) |
| 2.3 | Integrarlo a `main` y anotar la hora | — |
| 2.4 | Esperar el despliegue y anotar la hora en que quedó publicado | **5 minutos o menos** (RNF-P-3, SC-003) |
| 2.5 | Repetir 2.3 y 2.4 dos veces más | Tres mediciones; el valor va a `docs/` con su fuente (research D11) |

**Si 2.1 no bloquea la integración**: la protección de `main` no tiene los trabajos como verificaciones obligatorias (FR-007).

## 3. Los secretos y los costos están bajo control (historia 3)

| # | Paso | Resultado esperado |
|---|---|---|
| 3.1 | `git grep -nE '(JWT_SECRET\|ACCESS_KEY\|SECRET_ACCESS)[[:space:]]*=[[:space:]]*[^[:space:]]{8,}' -- . ':!*.example'` | Solo valores de prueba identificables como tales |
| 3.2 | `git log --all -S 'pooler.supabase.com'` | Sin resultados (SC-005) |
| 3.3 | Revisar la facturación de Vercel, Supabase y Cloudflare | US$ 0 y sin tarjeta asociada (SC-004) |
| 3.4 | Pedirle a alguien que no participó que, solo con `AGENTS.md`, diga qué variables necesita | Las nombra todas sin preguntar |

## 4. El entorno local funciona en cualquier sistema (historia 4)

| # | Paso | Resultado esperado |
|---|---|---|
| 4.1 | En una máquina sin el repositorio (Windows, macOS o Linux), seguir el README | API en `:8000` y PostGIS en `:5432` en **15 minutos o menos** (SC-006) |
| 4.2 | `curl http://localhost:8000/health` | Responde 200 |
| 4.3 | Verificar que el esquema quedó aplicado | Las tablas de `db/migrations/` existen |

**Advertencia**: el `docker-compose.yml` no se ha probado en una máquina limpia (spec, historia 4). El 15-11-2026 se corrigió un defecto que impedía arrancar la base (pull request #11) y se probó desde un volumen vacío en un computador del equipo, pero no en una máquina sin el repositorio ni midiendo el tiempo: 4.1 sigue pendiente.

## 5. Un despliegue fallido no deja producción a medias (caso límite)

| # | Paso | Resultado esperado |
|---|---|---|
| 5.1 | Integrar un cambio visible y esperar el despliegue | El cambio se ve en producción |
| 5.2 | Promover el despliegue anterior desde el panel de Vercel | El cambio desaparece; la dirección pública sigue respondiendo |
| 5.3 | Verificar `/health` y la carga de la PWA | Ambos funcionan con la versión anterior |
| 5.4 | Revertir el cambio en `main` con un pull request | El repositorio y producción vuelven a coincidir |
| 5.5 | Anotar la fecha de esta prueba en este archivo | — |

## 6. La documentación quedó al día (FR-011)

| # | Paso | Resultado esperado |
|---|---|---|
| 6.1 | Leer la sección de despliegue de `AGENTS.md` | Tiene las dos direcciones públicas y la matriz de variables |
| 6.2 | Buscar "Por confirmar" en `specs/006-despliegue-ci/` | Solo quedan los que de verdad no se pueden cerrar (límite de `r2.dev`, opciones del panel) |
| 6.3 | Revisar el PRD §15 | C-15 está anotado con su causa (research D1) |

## Registro de la validación

Se llena cuando se corre, no antes. No se inventan valores (constitución V).

| Fecha | Qué se validó | Resultado | Quién |
|---|---|---|---|
| 15-11-2026 | 2.2: pull request de `006-despliegue-ci` con los dos trabajos del CI | Ambos aprobaron. **Por confirmar**: enlace a la corrida de Actions | M. Figueroa |
| 15-11-2026 | Prueba negativa del CI en la rama temporal `prueba-ci-fallida`, con una prueba de Vitest que falla a propósito | Actions marcó el trabajo de la PWA como fallido; el pull request se cerró sin integrar. No valida 2.1: `main` no está protegida. **Por confirmar**: el enlace a la corrida y el número de pruebas aprobadas | M. Figueroa |
| 15-11-2026 | 4.2 y 4.3, desde un volumen vacío y con la corrección del pull request #11 | `/health` respondió 200 y las migraciones `0001` a `0003` quedaron aplicadas. Sin medición de tiempo ni máquina limpia (4.1 pendiente) | D. Soto |
| 15-11-2026 | Base de Supabase: esquema y conexión por el pooler (puerto 6543), con consultas de solo lectura | Las seis tablas con seguridad por filas, 7 categorías, índices de `oferta` presentes; la conexión funciona sin sentencias preparadas y va cifrada. PostgreSQL 17.11, PostGIS 3.3.7 | D. Soto |
| 15-11-2026 | Bucket de R2 con la API en local (`FOTOS_BACKEND=r2`) y la base local | `POST /ofertas` respondió 201; la foto se leyó por la dirección pública idéntica a la enviada; el bucket no lista objetos; la foto de prueba se borró. No reemplaza 1.3 y 1.4, que se hacen con la API desplegada | D. Soto |
| 17-11-2026 | Proyectos de Vercel creados con las variables cargadas (T007, T008, T010) | Las dos direcciones responden. Los previews quedaron desactivados en los dos proyectos y el acceso a las variables de sistema, activado en la API | J. San Martín |
| 17-11-2026 | 1.3, con la API publicada | D. Soto publicó dos ofertas; la API las guardó en Supabase y las fotos quedaron en R2 (ver la fila siguiente). **Por confirmar**: si fue desde un teléfono con datos móviles, y que nacieron `pendiente` antes de aprobarse | D. Soto |
| 17-11-2026 | 1.2 y la base desde la API publicada, solo con consultas de lectura y `curl` desde un computador (no desde un teléfono) | `/health` respondió 200 `{"status":"ok"}`. `GET /ofertas/categorias` devolvió las 7 categorías en 0,25 s, y `POST /ofertas/cercanas` devolvió dos ofertas aprobadas, creadas ese día, con la foto en el bucket de R2: la API publicada lee la base de Supabase. `/auth/yo` y `POST /ofertas` sin sesión respondieron 401 | Agente (Claude Code), a pedido del equipo |
| 17-11-2026 | 1.4 parcial, con la foto de una de esas ofertas | La foto se lee por la dirección pública (200, `image/webp`, 68 466 B) y no trae GPS ni EXIF de cámara (solo un perfil de color ICC). La raíz del bucket responde "Not Found": no lista objetos. No se probó desde una ventana privada | Agente (Claude Code), a pedido del equipo |
| 17-11-2026 | 1.5, con solicitudes de verificación previa (`OPTIONS`) a `/ofertas/cercanas` | Con el origen de la PWA, la API responde 200 y `access-control-allow-origin: https://radarofertas-web.vercel.app`. Con `https://ejemplo.com` responde 400, sin ese encabezado. El paquete publicado de la PWA apunta a `https://radarofertas-api.vercel.app`. La PWA por HTTP redirige a HTTPS (308) | Agente (Claude Code), a pedido del equipo |
| 17-11-2026 | 3.1 y 3.2 | 3.1: solo coincide `R2_SECRET_ACCESS_KEY="secreto"` en `apps/api/tests/test_fotos.py`, un valor de prueba. 3.2: el único commit que coincide es `14b6097`, y coincide porque contiene el texto de este mismo comando, no una cadena de conexión. `apps/api/.env` está en `.gitignore` | Agente (Claude Code), a pedido del equipo |
| 09-12-2026 | Primer release `main → production` (ADR-009, PR #35), integrado por el dueño de la cuenta | Merge a las 05:32:33 UTC; a las 05:33:29 UTC la API ya respondía con el código nuevo (`POST /purga` sin token: 401) y la PWA servía `sw.js` como JavaScript. Es una cota superior de unos 56 s, medida con consultas cada 15 s: una sola muestra, no las tres de T017. Prueba de humo: `/health` 200, `/ofertas/categorias` 200, reportar sin sesión 401, manifiesto `application/manifest+json` con 3 íconos y `display: standalone`, `/iconos/icono-192.png` 200. Observación: un `.js` inexistente en la raíz responde el HTML de la SPA (200), porque el rewrite solo excluye las rutas listadas en `apps/web/vercel.json` |
| 09-12-2026 | Segundo release `main → production` (ADR-009, PR #45), con los PR #37 a #44: RF-6, RF-8, RF-12, baja de cuenta, Mis publicaciones y rediseño de la PWA. Sin migraciones (la `0005` sigue libre) | Merge `a67df86` a las 08:15:16 UTC. Los despliegues automáticos de Vercel fallaron en los dos proyectos con "Deployment rate limited — retry in 24 hours", por el cupo diario de Vercel Hobby; producción siguió sirviendo `33d9bfa` (release #35) sin caerse. Cerca de las 20:51 UTC se relanzaron a mano con la API de Vercel (`create_deployment` con `gitSource` ref `production`, sha `a67df86`) y quedaron en READY la API (`dpl_3zdW47TDa5dNMZfsRZJwouiTHYL4`) y la PWA (`dpl_3KtZLt26c1emqVZRNMyh33rrcfHi`). A las 20:52:20 UTC la API ya respondía con el código nuevo. El tiempo desde el merge no sirve como muestra de RNF-P-3 (T017), porque el despliegue no fue automático. Prueba de humo (20:52 a 21:00 UTC): `/health` 200; `GET /cuenta/ofertas` sin sesión 401; `DELETE /auth/cuenta` sin sesión 401; `GET /ofertas/{id}/confirmaciones` con un id inexistente 404 y `POST` a la misma ruta sin sesión 401; `POST /ofertas/cercanas` con `radio_km` 3: 200 con una `FeatureCollection` vacía; `/ofertas/categorias` 200. En la PWA, `/`, `/cuenta`, `/mis-publicaciones`, `/ingresar`, `/sw.js` y `/manifest.webmanifest` responden 200, y `theme-color` es `#0f1d14`, la paleta de ADR-010. CORS permite el origen de la PWA. Sin hacer: el recorrido con sesión en un navegador (confirmar, baja, Mis publicaciones) y en teléfonos. Lección: desde el PR #44 Vercel despliega solo `production`, para no agotar el cupo; si un release vuelve a quedar limitado, se relanza con `create_deployment` o desde el panel de Vercel, sin otro PR | Merge: cuenta `TheAmazingLife`. Relanzamiento y prueba de humo: Agente (Claude Code), a pedido del equipo |
