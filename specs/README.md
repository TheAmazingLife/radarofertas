# Especificaciones

Una carpeta por funcionalidad. Las 001 a 006 son la línea de corte de E3 (PRD §14.2) y tienen código integrado a `main`; la 007 se planificó e implementó el 07-12-2026; la 008 y la 009 se planificaron, implementaron e integraron el 09-12-2026; la 010 es el **backlog declarado** al cierre del proyecto, y su Historia 2 (RF-8) se planificó, implementó e integró el 09-12-2026 (PR #38). La 011 (baja de cuenta) y la 012 (Mis publicaciones, API) se especificaron e integraron el mismo día (PR #39 y #40). Cada especificación cita los requisitos del PRD por su identificador; ante una diferencia, manda el PRD.

## Estado al 10-12-2026

Revisión sobre `main` en `499011c`, los `tasks.md` y los pull requests #22, #23, #26 y #28; actualizada el 10-12-2026 con la puesta en marcha del respaldo. Las tareas se contaron en cada `tasks.md`. El estado del CI de las 001 a 007 sigue **por confirmar**; el de la 008 y la 009 está en sus `tasks.md` y `quickstart.md`.

| # | Especificación | RF | Estado | Tareas |
|---|---|---|---|---|
| 001 | [Cuentas y sesión](001-cuentas-sesion/spec.md) | RF-14 | Integrada | 31/33 |
| 002 | [Captura de foto y ubicación](002-captura-foto-pin/spec.md) | RF-1, RF-2 | Integrada | 23/28 |
| 003 | [Publicar una oferta](003-publicar-oferta/spec.md) | RF-3 | Integrada | 25/27 |
| 004 | [Cola de aprobación](004-cola-aprobacion/spec.md) | RF-15 | Integrada | 13/17 |
| 005 | [Mapa y lista](005-mapa-lista/spec.md) | RF-4, RF-5 | Integrada | 17/19 |
| 006 | [Despliegue e integración continua](006-despliegue-ci/spec.md) | — | En `main`, con el despliegue y los dos releases registrados | 17/32 |
| 007 | [Ficha de detalle y ruta](007-ficha-detalle-ruta/spec.md) | RF-7 | Integrada (PR #22, 07-12-2026); recorrido en navegador integrado el 08-12-2026 (PR #23); prueba en teléfonos pendiente | 16/17 |
| 008 | [Reportes, advertencias y límites por cuenta](008-reportes-control-cuenta/spec.md) | RF-9, RF-11, RF-13 | Integrada (PR #26, 09-12-2026); falta T018, el recorrido en navegador | 17/18 |
| 009 | [Purga y respaldo](009-purga-respaldo/spec.md) | RF-10; RNF-D-2 | Implementada e integrada el 09-12-2026 (PR #28); la purga corre en producción desde el release #35 y el respaldo desde el 10-12-2026, con el bucket privado de R2 y sus secretos. Falta validar una copia real y medir el RTO | 23/26 |
| 010 | [Filtros, confirmaciones y búsqueda](010-should-sprint-3/spec.md) | RF-6, RF-8, RF-12 | RF-8 planificada, implementada e integrada (PR #38, 09-12-2026); falta T008, el recorrido en navegador. RF-6 y RF-12 fuera de su plan: construidos en el cliente por el rediseño de ADR-010 e integrados (PR #42, 09-12-2026); falta probar el hook `useOfertasCercanas` (sin jsdom). En producción desde el segundo release (PR #45, 09-12-2026); falta el recorrido con sesión | 7/8 (solo RF-8) |
| 011 | [Baja voluntaria de cuenta](011-baja-cuenta/spec.md) | RF-14; PRD §8.4 y §11 | Implementada e integrada (PR #39, 09-12-2026); sin migración. La pantalla `/cuenta` llegó con el rediseño (PR #42). En producción desde el segundo release (PR #45, 09-12-2026); falta el recorrido con sesión | Ver su `tasks.md` |
| 012 | [Mis publicaciones (API)](012-mis-publicaciones/spec.md) | RF-3, RF-13; reabre P-33 (09-12-2026) | Implementada e integrada (PR #40, 09-12-2026); solo la API, sin migración. La pantalla `/mis-publicaciones` llegó con el rediseño (ADR-010, PR #42). En producción desde el segundo release (PR #45, 09-12-2026); falta el recorrido con sesión | Ver su `tasks.md` |

Las tareas sin marcar de las 001 a 006 son, en su mayoría, validaciones y mediciones que no se ejecutaron antes de la entrega del 10-12-2026. **No se marcan como hechas sin evidencia** (constitución V; enunciado §9.2). El detalle de lo que queda, por especificación:

- **001**: cobertura de `seguridad.py` e `identidad.py` (T032) y latencia desplegada (T033).
- **002**: confirmación del contrato 002→003 (T001), validaciones en computador y en teléfonos reales (T024, T025), cobertura (T026) y retiro de `/captura` (T028).
- **003**: validaciones 5 y 9 y prueba en teléfonos (T024); límites del área de servicio en OpenStreetMap (T025).
- **004**: T001 y T002 son tareas de entorno ya superadas por el trabajo hecho; faltan el `quickstart` contra la base local (T014) y la prueba en un teléfono (T017).
- **005**: `quickstart` (T018) y aviso de recortes (T019).
- **006**: el despliegue (T007, T008, T010, T011, T013) está en `main` desde el 09-12-2026 (pull request #18). Siguen T012, T014, T015 a T018, T020 a T023 y T028 a T032. T015, T016 y T032 dependen de la cuenta de Vercel y de permisos de administración, a cargo de J. San Martín.
- **007**: probar "Ir al local" en Android e iPhone (T012). T016 ya está hecha: nueve escenarios del `quickstart` se recorrieron en un navegador y el séptimo depende de teléfonos. El `tasks.md` y el `quickstart` de la 007 fechan ese recorrido el 09-12-2026, pero su commit es del 08-12-2026 en hora de Chile (`b5f01d4`).
- **008**: el recorrido manual del `quickstart` en un navegador (T018). La `0004` ya está aplicada en Supabase (`db/migrations/README.md`).
- **009**: T001 quedó a medias (sin PostGIS local; las pruebas de integración corrieron en el CI); T025 a medias: los secretos de la purga funcionan (la primera purga en producción respondió 200, quickstart §6) y desde el 10-12-2026 están el bucket privado de respaldos y sus cinco secretos, así que la copia sube y la retención de 7 días funciona (§6); el `CRON_SECRET` de Vercel sigue **por confirmar**; de T026 faltan el `pg_restore --list` de una copia real, el RTO, los minutos por ejecución y las 168 copias.

Producción se publica desde la rama `production` con un pull request de release (ADR-009). El primero, el PR #35, se integró el 09-12-2026 a las 05:32:33 UTC con la 007, la 008, la 009 y la PWA instalable; `production` quedó en `33d9bfa`. La `0004` se aplicó en Supabase antes de integrarlo (`db/migrations/README.md`), y la primera purga, a mano, borró 7 ofertas vencidas y sus 7 fotos (009 quickstart §6). El segundo, el PR #45, se integró el mismo día a las 08:15:16 UTC (merge `a67df86`) con los PR #37 a #44, entre ellos las 010 a 012 y el rediseño, sin migraciones. Vercel limitó sus despliegues automáticos por el cupo diario de Hobby y producción siguió en `33d9bfa`; se relanzaron a mano con la API de Vercel cerca de las 20:51 UTC, y a las 20:52:20 UTC la API respondía con el código nuevo (006 quickstart, registro). Desde el PR #44, Vercel despliega solo `production`.

El detalle del estado del desarrollo, los riesgos y el camino crítico está en el [plan de desarrollo](../docs/plan-desarrollo.md), §1 (con fecha 16-11-2026) y en el registro del [quickstart de la 006](006-despliegue-ci/quickstart.md).

## Backlog al cierre

El alcance Must del PRD §4.2 tiene 12 RF. Las especificaciones 001 a 006 cubren 7; la 007 cubre RF-7; las 008 y 009 cubren los 4 restantes y el `pg_dump` (RNF-D-2). Las 008 a 010 se escribieron el 07-12-2026 para dejar el alcance documentado. La 008 y la 009 se planificaron e implementaron después y se integraron el 09-12-2026 (PR #26 y #28), así que los 12 RF Must están construidos (PRD §14.4). De la 010, con los Should del sprint 3, solo RF-8 dejó el backlog: el 09-12-2026 se planificó, implementó e integró su Historia 2 (PR #38). RF-6 y RF-12 los construyó en el cliente el rediseño de ADR-010, integrado a `main` el 09-12-2026 (PR #42, merge `4409c82`), junto con las pantallas de la 011 y la 012. Todo eso está en producción desde el segundo release (PR #45, 09-12-2026). Las capturas de E2 y `docs/mockups/` ya no reflejan el aspecto actual; las nuevas están en `docs/capturas/2026-12-09-rebranding/`.

| Bloque | RF | Decisiones del PRD que lo enmarcan |
|---|---|---|
| 007 | RF-7 | P-2 y P-9, decididas antes (§13.3) |
| 008 | RF-9, RF-11, RF-13 | P-4, P-12, P-13, P-14, P-33 y P-34, cerradas el 07-12-2026; ventana de 10 min de RF-11 (§13.4); estado `oculta` y suspensión de 7 días (§13.5) |
| 009 | RF-10, RNF-D-2 | P-3 y P-39, cerradas el 07-12-2026: purga cada 30 min y todo se borra a las 24 h (§13.5); P-14 fija la retención de `evento_emisor` en 90 días. P-16 sigue como propuesta y no bloquea |
| 010 | RF-6, RF-8, RF-12 | Solo decisiones de plan (búsqueda y presentación) |

La 010 no depende de ninguna pregunta abierta del PRD: le faltan solo decisiones de plan. P-1 (calendario de moderación) y P-25 (nombres de las categorías) siguen abiertas y afectan a la 008 y a la 003, pero no las bloquean. Lo que queda, por riesgo:

1. La validación del respaldo en producción: desde el 10-12-2026 la copia sube y la retención de 7 días funciona, pero faltan el `pg_restore --list` de una copia real, el RTO cronometrado, los minutos por ejecución y las 168 copias (009, T026, quickstart §4.3 a §4.6).
2. El recorrido en navegador de la 008 (T018) y la prueba en teléfonos de la 007 (T012).
3. La 010 (Should): marcar el recorrido en navegador de RF-8 (T008; el PR #42 registra uno en local) y probar el hook `useOfertasCercanas`, pendiente porque no hay jsdom.
4. El recorrido con sesión en producción, en un navegador y en teléfonos (confirmar, baja y Mis publicaciones); las preguntas de la baja (PRD P-44 a P-46), y la decisión del equipo sobre ADR-010, que sigue en "Propuesta".

## Asignación

La asignación acordada el 12-11-2026 para la línea de corte de E3 está en el PRD §14.3. El trabajo que no es una especificación (datos de prueba, plan de pruebas, validación con usuarios, presentación de E3 y cierre del informe) también está en el PRD §14.3 y en el informe final (rama `docs/e4-estructura`).

## Cómo trabajar una especificación

1. Crea tu rama desde `main` con el nombre de la carpeta, por ejemplo `git switch -c 007-ficha-detalle-ruta`.
2. Indica a Spec Kit en qué funcionalidad trabajas. El archivo `.specify/feature.json` es local y no se sube:

   ```json
   { "feature_directory": "specs/007-ficha-detalle-ruta" }
   ```

3. Si la especificación tiene marcadores `[NEEDS CLARIFICATION]` o decisiones **Por confirmar**, resuélvelos con el equipo o con `/speckit-clarify`, y anota la decisión también en el PRD.
4. Sigue con `/speckit-plan`, `/speckit-tasks` y `/speckit-implement`.
5. Abre un pull request hacia `main`. Lo que varias ramas comparten (esquema de la base de datos, contrato de la API) se integra a `main` cuanto antes.
