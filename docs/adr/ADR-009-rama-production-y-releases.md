# ADR-009 · Producción se publica desde la rama `production` con releases manuales

| Campo | Valor |
|---|---|
| Estado | **Propuesta**. La configuración de Vercel ya se aplicó el 18-11-2026; falta que el equipo la confirme |
| Fecha | 2026-11-18 |
| Decide | **Por confirmar** (quien administra los proyectos de Vercel, con el equipo) |
| Iteración | 9 (para E3, criterio C1). **Por confirmar** si cuenta como iteración de diseño |
| Alcance | Cómo llega el código a producción y cuándo se aplican las migraciones en Supabase. No cambia requisitos funcionales, modelo de datos ni la API |

## Contexto

La API y la PWA están en dos proyectos de Vercel Hobby (`radarofertas-api` y `radarofertas-web`), conectados al repositorio privado `TheAmazingLife/radarofertas`. La 006 suponía que cada integración a `main` se publica sola en 5 minutos o menos (RNF-P-3, FR-008: "integrar es publicar").

Hay una sola base de datos, la de Supabase. Las migraciones se aplican a mano y hasta ahora se aplicaban apenas se integraban a `main` (`db/migrations/README.md`).

## Disparador

El 17-11-2026 Vercel bloqueó el despliegue del pull request #18 con el mensaje "Git author Ado-do must have access to the project on Vercel to create deployments". Es el riesgo D13 de `specs/006-despliegue-ci/research.md`: con un repositorio privado en el plan Hobby, Vercel solo despliega los commits cuyo autor es el dueño de la cuenta. Con seis personas integrando, la mayoría de las integraciones no se publicaría.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Rama `production` como rama de producción en Vercel; releases con un pull request `main → production` que integra el dueño de la cuenta** | **Elegida.** No agrega código ni costo. El commit de merge queda a nombre de quien integra, así que Vercel lo despliega. Producción cambia solo cuando se decide |
| B. Desplegar desde GitHub Actions con la CLI de Vercel y un token del dueño | Despliega cualquier commit y puede esperar al CI. Exige un workflow, un secreto y desconectar Git en Vercel. Gasta minutos de Actions, cuya cuota en el repositorio privado está por confirmar (006, T021) |
| C. Volver público el repositorio | Quita la restricción, pero reabre P-21, que lo dejó privado |
| D. Plan Pro de Vercel con el equipo como miembros | Descartada: es pagado y choca con la restricción de US$ 0 |

## Decisión

1. **`production` es la rama de producción** de los dos proyectos de Vercel (*Settings → Environments → Production → Branch Tracking*). `main` y las demás ramas generan solo despliegues de preview.
2. **El equipo integra a `main` como hasta ahora.** Nada de lo que entra a `main` cambia producción.
3. **Un release es un pull request `main → production`** que integra el dueño de la cuenta de Vercel con *Create a merge commit*. Con *Rebase and merge* el último commit conserva a su autor original y Vercel lo bloquea; con *Squash and merge* el autor también puede quedar como el del pull request. **Por confirmar** con el primer release.
4. **Las migraciones se acumulan en `main` y se aplican en el release**, antes de integrarlo y en orden alfabético. El procedimiento está en `db/migrations/README.md`.
5. **Toda migración debe ser compatible hacia atrás.** Entre la migración y el despliegue, y después de una vuelta atrás, el código anterior corre contra el esquema nuevo. Se permiten tablas nuevas, columnas que acepten vacío o tengan valor por defecto e índices. Borrar o renombrar algo que el código vigente usa se hace en dos releases: primero el código deja de usarlo y en el siguiente se borra.
6. **La vuelta atrás es *Instant Rollback* de Vercel.** Solo devuelve el código, no la base. Por eso vale la regla 5.

## Consecuencias

**Positivas**
- Producción se publica aunque integren personas distintas del dueño de la cuenta, sin costo.
- Cada release muestra en un solo diff todo lo que llega a producción, migraciones incluidas.
- Un error en `main` no llega a quien usa la aplicación hasta el release.

**Negativas o a vigilar**
- **RNF-P-3 cambia de sentido.** El plazo de 5 minutos se cuenta desde el merge a `production`, no desde el merge a `main`. Registrado como C-19 en el PRD.
- **Los releases dependen de una persona**, el dueño de la cuenta de Vercel. Si no está, producción no se actualiza.
- **Los previews de `main` siguen bloqueados** cuando el autor no es el dueño. No afecta producción.
- **Los previews no son funcionales.** Las variables de los dos proyectos están solo en *Production*: la PWA de un preview llama a `localhost:8000` y la API de un preview no tiene base. A la vez, eso impide que código sin publicar escriba en Supabase.
- **GitHub Free no permite proteger `production` en un repositorio privado** (006, research D12). Que solo el dueño integre ahí es un acuerdo del equipo, no una regla que GitHub haga cumplir.
- **La migración y el despliegue no están encadenados.** Se aplican a mano en ese orden. Automatizarlo (tabla `schema_migration` y un workflow que migre antes de publicar) queda propuesto para después de E3 en `specs/006-despliegue-ci/research.md`, D4.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Un release que contiene commits de otros autores se despliega a producción | Primer pull request `main → production` integrado con *Create a merge commit*; el despliegue de producción queda *Ready* en Vercel | Primer release |
| Un merge a `main` no cambia producción | Tras integrar el pull request #18 a `main`, producción sigue en el despliegue anterior | Al integrar #18 |
| El release queda publicado en 5 minutos o menos (RNF-P-3) | Marca de tiempo del merge a `production` y del despliegue terminado, tres veces (006, T017) | Tres releases |

## Efecto verificado (completar en E3)

| Medición | Resultado | Veredicto |
|---|---|---|
| Rama de producción en Vercel (18-11-2026) | Los dos proyectos muestran `production` en *Settings → Environments* | Cumple |
| Primer release con commits de otros autores | — | *Pendiente* |
| Tiempo del merge a `production` al despliegue | — | *Pendiente* |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| Proyectos de Vercel `radarofertas-api` y `radarofertas-web` | Rama de producción `production` | Hecho (18-11-2026) |
| Rama `production` en GitHub | Creada desde `main` (`3ac9e30`) | Hecho (18-11-2026) |
| `db/migrations/README.md` | Las migraciones se aplican en el release y son compatibles hacia atrás | Hecho en esta rama |
| PRD §6.7 (RNF-P-3) y §15 (C-19) | El plazo se cuenta desde el merge a `production` | Hecho en esta rama |
| `docs/adr/README.md` | Índice | Hecho en esta rama |
| `specs/006-despliegue-ci/` (`spec.md` FR-008, `contracts/entornos.md`, `contracts/despliegue.md`, `research.md` D13) y `docs/plan-desarrollo.md` §1.5 | Rama de producción `production` y D13 resuelto | Pendiente: esperar a que se integre el pull request #18, que edita los mismos archivos |
| `AGENTS.md` | Cómo se hace un release | Pendiente, por el mismo motivo |

## Fuentes

- Check de Vercel en el pull request #18 (17-11-2026): "Git author Ado-do must have access to the project on Vercel to create deployments".
- `specs/006-despliegue-ci/research.md`, D4, D12 y D13; `spec.md`, FR-008.
- PRD: RNF-P-3, P-21; `AGENTS.md`, restricción de costo US$ 0.
- Guía de Vercel sobre commits que no generan despliegues: <https://vercel.com/kb/guide/commits-not-triggering-deployments>.
