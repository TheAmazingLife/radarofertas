# Plan de desarrollo hasta E3

| Campo | Valor |
|---|---|
| Fecha | 12-11-2026 |
| Meta | Demostrar en E3, el martes 17-11-2026, el flujo publicar → aprobar → ver en el mapa, funcionando en una dirección pública |
| Estado | Las asignaciones (§2) están acordadas. El calendario (§3), el orden de recorte (§10) y las reglas de trabajo son una **propuesta** para que el equipo la confirme o la ajuste |

Este documento explica quién hace qué, en qué orden, qué archivos son de cada uno y cómo integrar sin pisarse. El qué construir está en el PRD (`docs/prd/PRD.md`) y en cada especificación (`specs/`); los comandos, en `AGENTS.md`.

## 1. Qué hay hoy en `main`

- La base del proyecto: API (FastAPI), PWA (React + TypeScript), esquema de la base de datos, entorno local con Docker e integración continua.
- Spec Kit con la constitución del proyecto y las seis especificaciones de la línea de corte de E3 (PRD §14.2).
- La especificación 001 completa: registro, inicio de sesión y la identidad que usan las demás.
- Un proyecto de Supabase con las migraciones aplicadas. Todavía no hay nada desplegado.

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
| `apps/web/src/index.css` | No se edita. Cada carpeta trae su propio archivo `.css` y lo importa desde su componente |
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
| Las 7 categorías, o un catálogo provisional marcado como tal (P-25) | A. Ibacache propone; el equipo confirma | Sin categorías no se puede guardar ninguna oferta |
| Dónde se guardan las fotos en el entorno local: un bucket de R2 de desarrollo o un almacenamiento local compatible | A. Bustos y M. Figueroa | La 003 no puede subir fotos sin esto, y la 004 y la 005 no pueden mostrarlas |
| La forma del contrato 002 → 003 | J. San Martín y A. Bustos | Ver §5 |
| ~~Repositorio público o privado (P-21)~~: **decidida el 15-11-2026, privado** | El equipo | La cuota de minutos del CI se administra con ese supuesto (PRD §13.3) |

## 7. Base de datos

- **Cada uno desarrolla contra su base local** (`docker compose up db`). La de Supabase es la de la demostración y no se usa para probar. Quien no pueda instalar Docker pide a M. Figueroa la cadena de un proyecto de Supabase de desarrollo.
- **Las pruebas automáticas vacían tablas.** Se niegan a correr contra una base que no sea la local o la del CI; no hay que saltarse esa protección.
- **Una migración integrada no se edita nunca.** `0001` y `0002` ya están aplicadas en Supabase. Todo cambio va en un archivo nuevo.
- **Números reservados**, para que dos ramas no creen el mismo: `0003` es de la especificación 003, `0004` de la 004, `0005` de la 005 y `0006` de la 006. Si alguien necesita una segunda, avisa y toma la siguiente libre desde `0007`.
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
