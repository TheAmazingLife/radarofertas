# Contrato: despliegue, migraciones y vuelta atrás

**Fecha**: 2026-11-15 | **Plan**: [../plan.md](../plan.md) | **Variables**: [entornos.md](entornos.md)

Cómo se publica, cómo se migra la base y cómo se vuelve atrás. Lo usan las seis especificaciones para saber qué dirección llamar y a quién avisar cuando algo cambia.

## El flujo, de la rama a producción

```text
rama → pull request → CI (API y PWA) → integrar a main → Vercel compila y publica
```

1. **Pull request**: el CI corre los dos trabajos y el resultado se ve en el pull request (FR-006, RNF-M-2).
2. **Integración**: `main` está protegida con esos dos trabajos como verificaciones obligatorias; con uno en rojo, no se integra (FR-007). **Todavía no está configurada** y depende del plan de GitHub de la cuenta dueña (research D12).
3. **Despliegue**: Vercel compila y publica los dos proyectos al detectar el cambio en `main`, sin pasos manuales (FR-008). El tiempo se mide y se anota (research D11). Con el repositorio privado, Vercel Hobby puede no desplegar las integraciones que no haga el dueño de la cuenta (research D13).
4. **Verificación**: `/health` responde y la PWA carga desde un teléfono ([quickstart.md](../quickstart.md)).

**No hay entorno de staging.** Los previews están desactivados (research D6): lo que se prueba en la nube es producción. Los cambios riesgosos se prueban en local antes de integrar.

## Base de datos

| Dato | Valor |
|---|---|
| Proveedor | Supabase Free, proyecto en `sa-east-1` (FR-012, P-8) |
| Conexión de la API | Pooler en modo transacción, puerto **6543**, con sentencias preparadas desactivadas (`db.py`, ADR-001) |
| Conexión para migraciones | Directa o por el editor SQL de Supabase, no por la cadena de la API |
| Esquema | El de `db/migrations/`, en orden alfabético |

**Aplicar una migración nueva**:

1. Revisar que el CI la aplicó sobre una base vacía en el pull request que la agrega: si no compila, no se integra.
2. Integrarla a `main`.
3. Aplicarla en el editor SQL de Supabase, o con `psql` contra la cadena de la base, en orden alfabético.
4. Verificar que quedó (una consulta simple: la tabla o columna existe).
5. Anotar la fila en `db/migrations/README.md` con la fecha, quién la aplicó y cómo la verificó.

**Límite conocido**: la migración se aplica a mano y el despliegue de la API arranca solo al integrar. El orden "migrar, verificar, publicar" no está garantizado (research D4). Por eso, una migración que rompe el código nuevo se integra **en el mismo pull request** que ese código, nunca antes y nunca después.

## Fotos

| Dato | Valor |
|---|---|
| Bucket | Cloudflare R2, uno para las fotos publicadas; el de respaldos es otro y es privado |
| Lectura | Pública por el subdominio `r2.dev`, sin listado de objetos (research D5) |
| Clave de cada foto | Identificador aleatorio que genera la API; no se puede adivinar |
| `FOTOS_URL_BASE` | La dirección pública del bucket; la 003 la usa en `url_publica()` |
| Escritura | La API, con el token de R2 de las variables de entorno |

El subdominio `r2.dev` tiene límite de tasa y Cloudflare lo recomienda solo para desarrollo: alcanza para E3, no para el piloto (research D5). **Por confirmar**: el valor del límite.

## Vuelta atrás

Cuando un despliegue deja producción inutilizable:

1. Abrir el proyecto afectado en Vercel (PWA o API; son independientes).
2. Promover el despliegue anterior desde el historial: la dirección pública vuelve a esa versión sin recompilar (research D7).
3. Verificar `/health` y la carga de la PWA.
4. Abrir un pull request que revierta el cambio en `main`, para que el repositorio y producción vuelvan a coincidir.

**Se prueba una vez antes de E3** y se anota la fecha en [quickstart.md](../quickstart.md). Una vuelta atrás que nadie probó no es una vuelta atrás.

## Quién hace qué

| Trabajo | Responsable | Fuente |
|---|---|---|
| Crear los proyectos de Vercel, el bucket de R2 y cargar las variables | M. Figueroa | PRD §14.3 |
| Aplicar las migraciones en Supabase y registrarlas | M. Figueroa | plan de desarrollo §7 |
| Proteger `main` | M. Figueroa | FR-007 |
| Anotar C-15 (purga fuera del MVP) en el PRD §15 | D. Soto | research D1 |
| ~~Avisar a la 005 que la posición no va en la URL~~: resuelto por la 005 el 15-11-2026 | — | research D10 |
| Medir el tiempo de despliegue y anotarlo | M. Figueroa | research D11 |

## Lo que esta especificación **no** cubre

- **Purga horaria (RF-10)** y **respaldo `pg_dump` (RNF-D-2)**: después de E3, con su propia especificación (research D9). Se registran como C-15.
- **Monitoreo de disponibilidad (RNF-D-1)** con UptimeRobot: después de E3. `/health` ya existe y no consulta la base (research D8).
- **Términos, política de privacidad y acuerdos de tratamiento de datos** (FR-012, Ley 21.719): los lleva D. Soto antes del 01-12-2026.
- **Dominio propio**: es un Could (PRD §4.3).
