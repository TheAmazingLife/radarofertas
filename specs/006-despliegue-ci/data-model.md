# Data Model: Despliegue e integración continua

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md)

Esta especificación **no cambia el esquema de la base**: no agrega tablas, columnas ni migraciones nuevas (research D4). Las entidades de la spec son de configuración, y viven en los paneles de los proveedores y en los archivos de ejemplo del repositorio, no en PostgreSQL. Este documento fija qué es cada una, dónde vive y qué regla la protege.

## Entidad: Entorno

Los tres entornos que existen y qué corre en cada uno.

| Entorno | Dónde vive | Qué incluye | Regla |
|---|---|---|---|
| Local | El computador de cada integrante | API en `:8000` y PostGIS en `:5432`, con `docker compose up` (RNF-P-1) | Sin cuentas en la nube. Fotos en disco, `FOTOS_BACKEND=local` |
| CI | Un runner de GitHub Actions por evento | PostGIS como servicio, base vacía, migraciones aplicadas en cada corrida | Sin credenciales reales: las claves son de prueba y están en `ci.yml` |
| Producción | Vercel (PWA y API), Supabase, Cloudflare R2 | La PWA publicada, la API publicada, la base `sa-east-1` y el bucket público de fotos | Solo secretos cargados en los paneles, nunca en el repositorio (FR-009) |

Atributos de un entorno: dirección pública, variables de entorno, secretos y versión desplegada. La matriz completa está en [contracts/entornos.md](contracts/entornos.md); no se duplica aquí.

## Entidad: Variable de entorno

| Campo | Regla |
|---|---|
| Nombre | El mismo que lee `config.py` o Vite; sin prefijos nuevos |
| Dónde se define | `.env` en local, `ci.yml` en el CI, panel de Vercel en producción |
| Secreta | Sí para `JWT_SECRET`, `DATABASE_URL` y las cuatro de R2; no para el resto |
| Valor por defecto | El de `config.py` o `.env.example`, siempre apto para local |
| Documentación | `.env.example` de cada aplicación, con su comentario; la matriz en `contracts/entornos.md` |

**Regla de oro**: ningún archivo versionado lleva un valor real de una variable secreta. Los `.env.example` llevan valores locales o vacíos.

## Entidad: Secreto

Credencial que da acceso a un servicio: la cadena de la base, la clave de firma de sesiones y las claves de R2.

| Regla | Detalle |
|---|---|
| Dónde vive | Panel de Vercel para producción; `.env` ignorado por Git en local |
| Dónde no vive | El repositorio, su historial, los `vercel.json`, el `ci.yml` y los registros de la aplicación (constitución II) |
| Rotación | Si se filtra uno, se regenera en el proveedor y se actualiza en Vercel; el procedimiento va en `AGENTS.md` |
| Verificación | Revisión del contenido y del historial antes de cada entrega (FR-009, SC-005) |

## Entidad: Migración aplicada

No hay tabla de control (D4). El registro es una tabla escrita en `db/migrations/README.md`:

| Campo | Regla |
|---|---|
| Archivo | El nombre exacto del `.sql`, en orden alfabético |
| Fecha de aplicación en producción | La del día en que se aplicó; "pendiente" si no se ha aplicado |
| Quién la aplicó | Nombre de quien la corrió, para poder preguntar |
| Cómo se verificó | La consulta o comprobación que confirma que quedó aplicada |

Este registro es la única fuente de verdad sobre qué tiene producción. Se actualiza en el mismo pull request que agrega o cambia la migración.

## Entidad: Despliegue

Una versión publicada de la PWA o de la API.

| Campo | Regla |
|---|---|
| Aplicación | PWA o API: son dos proyectos separados (research D2) |
| Commit | El de `main` que lo produjo; es lo que permite volver atrás con criterio |
| Estado | En curso, publicado, fallido o revertido |
| Marca de tiempo | La de la integración y la del despliegue terminado: su diferencia es lo que se mide para RNF-P-3 (research D11) |

El historial de despliegues lo guarda Vercel; este documento solo fija qué se mide y por qué.
