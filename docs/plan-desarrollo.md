# Plan de desarrollo hasta E3

| Campo | Valor |
|---|---|
| Fecha | 12-11-2026. Estado actualizado el 16-11-2026 (§1) |
| Meta | Demostrar en E3, el martes 17-11-2026, el flujo publicar → aprobar → ver en el mapa, funcionando en una dirección pública |
| Estado | Las asignaciones (§2) están acordadas. El calendario (§3), el orden de recorte (§10) y las reglas de trabajo son una **propuesta** para que el equipo la confirme o la ajuste. Al 16-11-2026 las seis especificaciones tienen su código en `main`, pero no hay nada desplegado: ver §1.2 y §1.3 |

Este documento explica quién hace qué, en qué orden, qué archivos son de cada uno y cómo integrar sin pisarse. El qué construir está en el PRD (`docs/prd/PRD.md`) y en cada especificación (`specs/`); los comandos, en `AGENTS.md`.

> **Actualización del 07-12-2026**: el estado de desarrollo al cierre, el alcance final y el backlog están en el PRD §14.4 y en `specs/README.md`. Este documento conserva el estado y las decisiones del 16-11-2026.

## 1. Estado al 16-11-2026

Revisión hecha el lunes 16-11-2026 a las 14:30 sobre el repositorio (`main` en `cb29a1b`, las ramas remotas y los `tasks.md`). No se consultó GitHub: el estado del CI y de las revisiones de cada pull request está **por confirmar**.

Verificaciones corridas ese día en un computador del equipo, sobre `main`: Flake8 sin errores; Pytest con 56 pruebas aprobadas y 93 omitidas, porque la base local no estaba arriba, de modo que **no corrió ninguna prueba de integración**, incluidas las de la 004; ESLint y la verificación de tipos sin errores; Vitest con 120 pruebas aprobadas en 17 archivos; el build de la PWA termina bien.

### 1.1 Qué hay en `main`

- La base del proyecto: API (FastAPI), PWA (React + TypeScript), esquema de la base de datos, entorno local con Docker e integración continua.
- Spec Kit con la constitución del proyecto y las seis especificaciones de la línea de corte de E3 (PRD §14.2).
- La especificación 001 completa: registro, inicio de sesión y la identidad que usan las demás.
- La 002, captura de foto y ubicación (pull request #2, 13-11).
- La 003, publicar una oferta, con el catálogo provisional de 7 categorías (migración `0003`) y el almacenamiento de fotos en disco local o en R2 (pull requests #3 a #5, 15-11).
- ADR-001 a ADR-007 y los resultados de la PoC (pull request #7, 15-11).
- La 005, mapa y lista (pull request #8, 15-11).
- La corrección del entorno local: `docker compose up` no levantaba la base (pull request #11, 15-11).
- La 004, cola de aprobación (pull request #15, 16-11): con ella las seis especificaciones tienen su código en `main`.
- Todavía no hay nada desplegado. La base de Supabase y el bucket de R2 ya están listos y verificados (§1.2).

### 1.2 Avance por trabajo

| Trabajo | Estado | Frente al calendario (§3) |
|---|---|---|
| 001 · Cuentas | En `main`. Quedan la cobertura (T032) y la medición de latencia desplegada (T033) | Cumplido |
| 002 · Captura | En `main`. Quedan la confirmación formal del contrato con la 003 (T001) y las validaciones en un Android y un iPhone reales (T025) | Cumplido |
| 003 · Publicar | En `main`. Quedan las validaciones en teléfonos (T024), R2 contra el bucket real (T026) y enviar sus decisiones al PRD (T027) | Integrada el 15, un día después de la fecha de su contrato |
| 004 · Cola de aprobación | En `main` (pull request #15, 16-11): la cola, aprobar y rechazar, con la página `/moderacion`. Sus pruebas de integración no se han corrido en esta revisión. Faltan recorrer su `quickstart.md` contra la base local (T014) y la prueba en un teléfono contra el despliegue (T017). La revisión del pull request por otra persona está **por confirmar** | Integrada el 16, dos días después de la fecha de su contrato |
| 005 · Mapa y lista | En `main` (pull request #8, 15-11). Validada en local con ofertas de prueba: filtro por estado y vigencia, orden, agrupación, lista y aviso sin ubicación. Falta probar en un teléfono (abrir un grupo, mover el mapa, ubicación concedida) y enviar D1 al PRD (T019) | Integrada el 15, un día después de la fecha de su contrato |
| 006 · Despliegue | En `main` (pull request #12, 15-11), con 11 de 32 tareas. Listo y verificado: la base de Supabase (migraciones `0001` a `0003`, conexión por el pooler) y el bucket de R2 (la API guardó y leyó una foto real). Faltan los dos proyectos de Vercel, sus variables y el despliegue, que quedan a cargo de J. San Martín (informado por D. Soto el 16-11-2026) | Atrasada: la API y la PWA debían estar desplegadas el 14. **Bloquea la demostración** |
| Datos de prueba | **Sin iniciar**: `db/seeds/` está vacío en todas las ramas. Las categorías provisionales sí están, en la migración `0003` | Atrasados: eran para el 13 |
| Plan de pruebas, mediciones y validación con usuarios | Sin iniciar; dependen del despliegue | — |
| ADR y PoC en el repositorio | Hecho | Cumplido |

### 1.3 Qué bloquea la demostración

1. **El despliegue.** La meta exige una dirección pública. De él dependen además las pruebas en teléfonos reales, las fotos en R2 y la validación con usuarios. Lo hace J. San Martín.
2. **Nadie ha recorrido el flujo completo.** No hay registro de que alguien haya hecho registrarse → publicar → aprobar → ver en el mapa, ni en local ni en una dirección pública. Tampoco se han corrido las pruebas de integración de la 004 fuera del CI, cuyo resultado está por confirmar.
3. **No hay datos de prueba.** `db/seeds/` sigue vacío: para probar hay que publicar las ofertas a mano y dar el rol de moderador con un `update` directo en la base (`specs/004-cola-aprobacion/quickstart.md`). En producción ese `update` se hace en Supabase.

### 1.4 Pendientes de coordinación

- **PRD (D. Soto)**: anotadas el 16-11-2026 las decisiones de la 003, la 004 y la 005 (§13.3), C-15 por la purga y el respaldo (§15) y las rutas de la cola (§9.3). Falta definir el calendario de turnos de moderación (P-1) y que el equipo confirme lo que la 004 dejó provisional: que un moderador pueda revisar su propia oferta (D5) y el tope de 100 ofertas en la cola (D2).
- **Pull request #15 (004)**: cambió `apps/web/package-lock.json` sin cambiar `package.json`, contra la regla del §4. El build y las pruebas pasan; conviene que A. Ibacache confirme con qué versión de npm lo generó.
- **Enlace "Publicar"**: la barra no tenía cómo llegar a `/publicar` cuando el mapa mostraba ofertas. Se agrega en `App.tsx` (archivo compartido, §4); **por integrar** y avisar al equipo.
- **Protección de `main`**: no está configurada, así que la regla del §8 (CI en verde y una revisión) no se exige de forma automática. Requiere permisos de administración y, con el repositorio privado, un plan de GitHub que la permita (§1.5).
- **Migraciones en Supabase**: `0001` a `0003` están aplicadas, verificado el 15-11-2026. La `0003` la aplicaron M. Figueroa y D. Soto; las fechas exactas están **por confirmar** (`db/migrations/README.md`). La base de producción tiene una cuenta registrada: si es de prueba, hay que borrarla antes de la demostración.
- **CARTO**: las condiciones de uso gratuito del mapa base alternativo están **por confirmar** (005, research D9); toca la restricción de costo US$ 0.
- **Validación con usuarios antes de E3**: sin despliegue el domingo, corresponde aplicar el recorte 3 del §10. Lo confirma el equipo.

### 1.5 Riesgos del despliegue

Detectados el 15-11-2026 al revisar la 006. Los tres vienen de que el repositorio es privado (P-21) o de la letra chica de los niveles gratuitos. El detalle y las fuentes están en `specs/006-despliegue-ci/research.md` (D5, D12 y D13).

| Riesgo | Qué afecta | Qué hay que hacer |
|---|---|---|
| **Vercel Hobby con repositorio privado solo despliega los commits del dueño de la cuenta**, según la guía de Vercel | "Integrar es publicar" (RNF-P-3): las integraciones de los demás pueden no desplegarse | Decidirlo **antes de crear los proyectos**: que integre a `main` siempre el dueño de la cuenta de Vercel, desplegar con la CLI, o volver público el repositorio (reabre P-21). Se comprueba con el primer despliegue (006, T032) |
| **GitHub Free no permite proteger ramas en repositorios privados**, según la documentación de GitHub | La regla del §8 no se puede exigir de forma automática (006, T015) | Confirmar el plan de la cuenta dueña del repositorio. Si es Free: obtener Pro, volver público el repositorio o dejar la regla como acuerdo del equipo y anotarlo en el PRD |
| **El subdominio `r2.dev` es solo para desarrollo** y tiene límite de tasa, según la documentación de Cloudflare | Alcanza para E3; no para el piloto | Para el piloto, decidir el dominio propio. **Por confirmar** al crear el bucket: si Cloudflare pide un medio de pago para activar R2, lo que chocaría con la restricción de no usar servicios que exijan tarjeta |

### 1.6 Qué queda pendiente

Al lunes 16-11-2026, 14:30. Las tareas `T…` de despliegue son de `specs/006-despliegue-ci/tasks.md`.

**Camino crítico de la demostración**, en este orden:

1. Decidir cómo se sortea el riesgo de Vercel con el repositorio privado (§1.5) y crear los dos proyectos de Vercel (T007, T008). A cargo de J. San Martín, igual que los pasos 2 y 3.
2. Cargar las variables de la API (T010): la cadena de Supabase con el puerto **6543**, `FOTOS_BACKEND=r2` y los datos del bucket, que ya están verificados (`specs/006-despliegue-ci/contracts/entornos.md`).
3. Desplegar y comprobar: `/health`, la PWA desde un teléfono, CORS y una oferta real con su foto (T011 a T014), y que se despliega una integración hecha por alguien que no es el dueño de la cuenta (T032).
4. Mientras tanto, en local: levantar la base, correr Pytest completo para confirmar la 004 y recorrer el flujo registrarse → publicar → aprobar → ver en el mapa (004, T014).
5. Datos de prueba en `db/seeds/`. Siguen sin iniciar.
6. Prueba del flujo completo en teléfonos reales, con las validaciones de EXIF y compresión (002, T025; 003, T024; 004, T017).

**Importante, pero no bloquea la demostración**:

- Protección de `main` (T015, T016), sujeta al plan de GitHub (§1.5).
- Facturación en US$ 0 y sin tarjeta en los tres proveedores (T020). Incluye confirmar si Cloudflare pidió un medio de pago al activar R2.
- Direcciones públicas y matriz de variables en `AGENTS.md` (T022) y aviso al equipo (T028).
- PRD (D. Soto): turnos de moderación (P-1). C-15 y las decisiones de la 003, la 004 y la 005 quedaron anotadas el 16-11-2026.
- Por C-15, nada borra físicamente lo que se publique en producción: las ofertas reales de la demostración y sus fotos se borran a mano.
- Documentos de la 006 (T029 a T031).
- Defecto de la 003, para A. Bustos: con `R2_ENDPOINT_URL` mal escrita, publicar responde 500 y no el 503 de los demás fallos de almacenamiento.
- En el mapa, el popup del pin no muestra la foto (005, FR-011), y las condiciones de uso de CARTO siguen por confirmar.

**Recortable si el martes se acerca**, en el orden de `tasks.md` de la 006: la prueba del entorno local en una máquina limpia (T023), la cuota de minutos de Actions (T021), la prueba de vuelta atrás (T018) y la medición del tiempo de despliegue (T017). La validación con usuarios ya corresponde al recorte 3 del §10.

## 2. Quién hace qué

| Trabajo | Responsable | Depende de |
|---|---|---|
| 002 · Captura de foto y ubicación (RF-1, RF-2) | J. San Martín | Nada |
| 003 · Publicar una oferta (RF-3) | A. Bustos | 002 (foto y pin) y los datos de prueba |
| 004 · Cola de aprobación (RF-15) | A. Ibacache | Ofertas pendientes: primero de los datos de prueba, después de 003 |
| 005 · Mapa y lista (RF-4, RF-5) | C. Figueroa | Los datos de prueba |
| 006 · Despliegue e integración continua | M. Figueroa | Nada |
| Datos de prueba y categorías provisionales | A. Ibacache | Nada. **Es lo primero**: destraba 003, 004 y 005 |
| Plan de pruebas, medición de RNF y validación con usuarios | A. Ibacache, con D. Soto en el reclutamiento | El despliegue (006) |
| ADR y resultados de la PoC en el repositorio | C. Figueroa y A. Bustos | Nada |
| Coordinación, PRD, turnos de moderación y presentación de E3 | D. Soto | Todo lo anterior |

La tabla completa, con el trabajo que no es código, está en el PRD §14.3.

## 3. Calendario (propuesta)

Cada integrante dispone de unas 10 h a la semana (SRS §9.3). Con ese margen no cabe rehacer nada: por eso los contratos se integran primero y las funcionalidades después.

| Día | Qué debe quedar en `main` al terminar el día |
|---|---|
| **Vie 13** | Datos de prueba y categorías provisionales (A. Ibacache). Proyectos creados en Vercel y R2, con sus variables de entorno (M. Figueroa). Decidido dónde se guardan las fotos en el entorno local (§6). Cada responsable con su entorno arriba, su rama creada y su `/speckit-plan` hecho, con lo que comparte avisado al equipo |
| **Sáb 14** | El **contrato** de cada especificación (§5), aunque la funcionalidad esté a medias: 002 entrega la forma de la captura; 003, el endpoint de publicar; 005, el de consulta. La API y la PWA desplegadas, aunque muestren poco |
| **Dom 15** | Las cinco funcionalidades integradas. Primera prueba del flujo completo en local: registrarse, publicar, aprobar, ver en el mapa |
| **Lun 16** | Al mediodía se dejan de integrar funcionalidades nuevas. Tarde: flujo completo en la dirección pública desde teléfonos reales, corrección de defectos, mediciones, ensayo de la demostración. Validación con usuarios, si se alcanza |
| **Mar 17** | E3. Solo se integran correcciones de defectos que bloqueen la demostración |

Si el sábado en la noche falta el contrato de alguna especificación, se avisa ese mismo día y se aplica el orden de recorte del §10.

### 3.1 Ajuste al 15-11-2026 (propuesta)

El calendario de arriba no se cumplió el sábado ni el domingo (§1.2). Para llegar al martes, lo que queda se ordena así; el equipo lo confirma o lo ajusta:

| Cuándo | Qué debe quedar hecho |
|---|---|
| **Dom 15, noche** | La 005 y la 006 integradas a `main`. La 004 mínima con rama y responsable confirmado. Datos de prueba en `db/seeds/` con ofertas en los tres estados. Proyectos de Vercel y bucket de R2 creados |
| **Lun 16, mediodía** | La 004 mínima en `main`. La API y la PWA desplegadas, con `0003` aplicada en Supabase. Primera prueba del flujo completo en local |
| **Lun 16, tarde** | Flujo completo en la dirección pública desde teléfonos reales, incluidas las validaciones de EXIF y compresión de la 002 (T025). Corrección de defectos y ensayo. Recortes anotados en el PRD |
| **Mar 17** | E3. Solo correcciones de defectos que bloqueen la demostración |

## 4. De quién es cada archivo

La regla es simple: **cada especificación trabaja en sus propios archivos**. Los archivos de otra especificación no se editan; si necesitas un cambio ahí, se lo pides a su responsable.

### Archivos propios

| Especificación | API (`apps/api/app/`) | PWA (`apps/web/src/`) |
|---|---|---|
| 001 · Cuentas (integrada) | `seguridad.py`, `identidad.py`, `routers/auth.py` | `sesion/`, `paginas/Registro.tsx`, `paginas/InicioSesion.tsx` |
| 002 · Captura | No tiene | `captura/` |
| 003 · Publicar | `routers/ofertas.py` y el módulo de almacenamiento de fotos | `publicar/` |
| 004 · Cola | `routers/moderacion.py` | `moderacion/` |
| 005 · Mapa y lista | `routers/consultas.py` | `components/Mapa.tsx`, `mapa/`, `lista/` |
| 006 · Despliegue | — | `.github/workflows/`, los `vercel.json`, `docker-compose.yml` y la sección de despliegue de `AGENTS.md` |
| Datos de prueba | — | `db/seeds/` |

Las pruebas van junto a lo que prueban: en la API, un archivo `tests/test_<módulo>.py` por módulo propio; en la PWA, al lado del archivo.

La publicación (003) y las consultas del mapa (005) comparten la dirección `/ofertas`, pero están en dos archivos distintos (`ofertas.py` y `consultas.py`) justamente para que esas dos ramas no choquen.

### Archivos compartidos

Estos los toca más de una persona. Cada uno tiene su regla.

| Archivo | Regla |
|---|---|
| `apps/web/src/App.tsx` | Cada especificación agrega **solo su ruta**, una línea. Rutas reservadas: `/publicar` (003, que incluye los pasos de 002), `/moderacion` (004), `/lista` (005). No se reordena ni se reformatea lo demás |
| `apps/web/src/tema.css` y `apps/web/src/ui/estilos.ts` | `tema.css` es la única hoja de estilos propia (ADR-008): las pantallas se escriben con utilidades de Tailwind en su componente y no se crean archivos `.css` por carpeta. Los tokens de diseño viven en `tema.css` y las clases que se repiten, en `ui/estilos.ts`. Si hace falta uno nuevo, se agrega sin cambiar los existentes y se avisa al equipo |
| `apps/api/app/main.py` | No hace falta tocarlo: los cuatro routers ya están registrados |
| `apps/api/app/config.py` y los `.env.example` | Se agrega la variable nueva al final, con su comentario. Se avisa al equipo, porque cada uno debe ponerla en su `.env` |
| `apps/api/requirements.txt` y `apps/web/package.json` | Se agrega la dependencia en un pull request aparte y pequeño, que se integra de inmediato. Si `package-lock.json` da conflicto, no se resuelve a mano: se toma el de `main` y se corre `npm install` de nuevo |
| `db/migrations/` | Ver §7 |
| `docs/prd/PRD.md` | Lo edita D. Soto. Las decisiones de cada plan se le envían y él las anota en el §13.3 |
| `AGENTS.md` | Cada uno agrega lo suyo en la sección "Comandos"; el resto no se toca |

## 5. Contratos entre especificaciones

Un contrato es lo que una especificación le entrega a otra. **Se integra a `main` antes que la funcionalidad**, para que la otra persona pueda avanzar contra él aunque lo de adentro no esté listo.

| De → a | Qué se entrega | Mientras no esté |
|---|---|---|
| 001 → 003 y 004 | `cuenta_activa` y `moderador` en la API; `useSesion()` y `<RequiereSesion>` en la PWA. Ya está en `main`. Detalle en `specs/001-cuentas-sesion/contracts/identidad.md` | — |
| 002 → 003 | Un componente que, al terminar, entrega la foto procesada (el archivo y su tipo, WebP o JPEG) y las coordenadas confirmadas del pin. **J. San Martín y A. Bustos acuerdan la forma exacta el viernes** y la dejan escrita en `specs/002-captura-foto-pin/contracts/` | 003 usa una foto fija y las coordenadas de la Plaza de la Independencia |
| 003 → 004 | Ofertas en estado `pendiente` en la base de datos. La forma ya la fija la migración `0001` | 004 usa las ofertas pendientes de los datos de prueba |
| 003 y 004 → 005 | Ofertas en estado `aprobada` y vigentes | 005 usa las ofertas aprobadas de los datos de prueba |
| 005 → todos | El endpoint de consulta y su respuesta en GeoJSON, en `specs/005-mapa-lista/contracts/` | — |
| 006 → todos | Las direcciones públicas y los nombres de las variables de entorno, en `AGENTS.md` | Todos trabajan en local |
| Datos de prueba → 003, 004 y 005 | Un archivo en `db/seeds/` con las categorías provisionales y ofertas sintéticas en los tres estados, alrededor del Campus Concepción (PRD §8.5) | Nada avanza: por eso va primero |

Cuando corras `/speckit-plan`, el plan tiene que decir qué comparte con otras ramas. Eso se avisa al equipo el mismo día.

## 6. Decisiones que hay que cerrar el viernes

| Decisión | Quién | Por qué no puede esperar |
|---|---|---|
| ~~Las 7 categorías, o un catálogo provisional marcado como tal (P-25)~~: **resuelta con un catálogo provisional**, en la migración `0003` (pull request #3, 15-11-2026) | A. Ibacache propone; el equipo confirma | Sin categorías no se puede guardar ninguna oferta |
| ~~Dónde se guardan las fotos en el entorno local~~: **resuelta, en disco local** (`FOTOS_BACKEND=local`; R2 en Vercel). Detalle en `specs/003-publicar-oferta/contracts/fotos.md` | A. Bustos y M. Figueroa | La 003 no puede subir fotos sin esto, y la 004 y la 005 no pueden mostrarlas |
| La forma del contrato 002 → 003: escrita en `specs/002-captura-foto-pin/contracts/captura.md` y en uso por la 003, pero su confirmación formal sigue pendiente (002, T001) | J. San Martín y A. Bustos | Ver §5 |
| ~~Repositorio público o privado (P-21)~~: **decidida el 15-11-2026, privado** | El equipo | La cuota de minutos del CI se administra con ese supuesto (PRD §13.3) |

## 7. Base de datos

- **Cada uno desarrolla contra su base local** (`docker compose up db`). La de Supabase es la de la demostración y no se usa para probar. Quien no pueda instalar Docker pide a M. Figueroa la cadena de un proyecto de Supabase de desarrollo.
- **Las pruebas automáticas vacían tablas.** Se niegan a correr contra una base que no sea la local o la del CI; no hay que saltarse esa protección.
- **Una migración integrada no se edita nunca.** `0001`, `0002` y `0003` ya están aplicadas en Supabase (verificado el 15-11-2026). Todo cambio va en un archivo nuevo.
- **Números reservados**, para que dos ramas no creen el mismo: `0003` es de la especificación 003 (ya usado, por el catálogo de categorías), `0004` de la 004, `0005` de la 005 y `0006` de la 006. Si alguien necesita una segunda, avisa y toma la siguiente libre desde `0007`.
- **Una migración se integra sola**, en su propio pull request, apenas esté lista: es lo que más rompe a los demás si llega tarde.
- **Toda tabla nueva activa la seguridad por filas** en su misma migración, como hace `0002`. Sin eso, Supabase la deja legible por su API de datos.
- **Quien aplica las migraciones a Supabase es M. Figueroa**, después de que el pull request esté integrado, y avisa al equipo.
- Los datos de prueba van en `db/seeds/`, no en las migraciones, y nunca se cargan en Supabase.

## 8. Flujo de trabajo de cada persona

```bash
git switch main && git pull                      # 1. partir de main al día
git switch -c 002-captura-foto-pin               # 2. la rama se llama como la carpeta de la especificación
```

3. Indica a Spec Kit en qué trabajas, en `.specify/feature.json` (es local, no se sube):

   ```json
   { "feature_directory": "specs/002-captura-foto-pin" }
   ```

4. Corre `/speckit-plan`, revisa el plan y avisa al equipo qué comparte. Después `/speckit-tasks` y `/speckit-implement`.
5. Commits pequeños, con mensaje en español de Chile.
6. Trae `main` a tu rama **al menos una vez al día** (`git pull origin main`), antes de empezar a trabajar. Los conflictos chicos de hoy son los grandes de mañana.
7. Abre pull requests **chicos y seguidos**: el contrato primero, después cada historia de usuario. No uno grande el lunes.
8. Un pull request se integra cuando el CI está en verde y otra persona lo revisó. Quien revisa responde el mismo día; con seis personas y cinco días, un pull request que espera es trabajo detenido.
9. Nadie sube directo a `main`.

Un pull request se revisa contra tres cosas: que cumpla los criterios de aceptación de su especificación, que no toque archivos de otra (§4) y que respete la constitución (`.specify/memory/constitution.md`), sobre todo que no guarde ni registre datos personales.

## 9. Cuándo algo está terminado

Adaptado de la definición de terminado del SRS (§10). Una historia de usuario está terminada cuando:

1. Cumple sus escenarios de aceptación de la especificación.
2. Tiene pruebas automatizadas y el CI está en verde.
3. Está integrada a `main` y desplegada.
4. Sus tareas están marcadas en `tasks.md`.
5. Lo que decidió quedó anotado: en el `research.md` de su especificación y, si precisa o cambia algo del PRD, enviado a D. Soto.

"Funciona en mi computador" no es terminado: la E3 evalúa el software en ejecución y el historial del repositorio.

## 10. Si el tiempo no alcanza (propuesta)

La demostración necesita una sola cosa: publicar una oferta, aprobarla y verla en el mapa. Lo que no sirve a ese flujo se recorta primero, en este orden:

1. Los casos alternos de cada especificación: elegir la foto desde la galería (002, historia 3), explorar sin dar la ubicación y los mensajes de mapa vacío (005, historias 3 y 4).
2. Los mensajes de corrección finos de la publicación (003, historia 2); se deja solo el error genérico.
3. La validación con usuarios antes de E3: pasa a ser un compromiso con fecha.
4. La lista por cercanía (005, historia 2). Es lo último, porque RF-5 es Must y ahí se aplica la ciencia de la ingeniería CI-1.

No se recorta: la limpieza de EXIF y la compresión en el cliente, la aprobación previa, ni nada de lo que la constitución declara no negociable.

Todo recorte se avisa a D. Soto el mismo día, para anotarlo en el PRD con su causa y presentarlo en E3: la rúbrica evalúa los criterios de reducción de alcance.

## 11. Comunicación

- **Sincronización diaria**, breve, por el canal del equipo: qué integré ayer, qué integro hoy, qué me bloquea.
- **Un bloqueo se avisa apenas aparece**, no en la sincronización del día siguiente. Si dependes de otra persona, se lo dices a ella directamente.
- **Lo que cambia un archivo compartido o un contrato se avisa antes de integrarlo**, no después.
- **Los secretos** (la cadena de Supabase, las claves de R2, `JWT_SECRET` de producción) se comparten solo por mensaje privado o un gestor de contraseñas. Nunca en el repositorio, en un pull request ni en el canal general.
- Los acuerdos se anotan en la bitácora del equipo, que el curso pide adjuntar en E3.

## 12. Lista para partir

Cada integrante, antes de escribir código:

- [ ] `git pull` en `main` y leer este documento, la constitución y su especificación.
- [ ] Docker instalado y `docker compose up db` funcionando, o la cadena de un proyecto de desarrollo.
- [ ] La API y la PWA arriba en local, siguiendo `AGENTS.md`.
- [ ] `python` disponible en la terminal (lo usan los scripts de Spec Kit).
- [ ] Rama creada y `.specify/feature.json` apuntando a su especificación.
- [ ] Saber qué archivos son suyos (§4) y qué contrato entrega o recibe (§5).
