# Especificaciones

Una carpeta por funcionalidad. Las 001 a 006 son la línea de corte de E3 (PRD §14.2) y tienen código integrado a `main`; la 007 se planificó e implementó el 07-12-2026; las 008 a 010 son el **backlog declarado** al cierre del proyecto. Cada especificación cita los requisitos del PRD por su identificador; ante una diferencia, manda el PRD.

## Estado al 07-12-2026

Revisión sobre `main` en `e67743b`, las ramas remotas y los `tasks.md`. No se consultó GitHub: el estado del CI y de las revisiones queda **por confirmar**.

| # | Especificación | RF | Estado | Tareas |
|---|---|---|---|---|
| 001 | [Cuentas y sesión](001-cuentas-sesion/spec.md) | RF-14 | Integrada | 31/33 |
| 002 | [Captura de foto y ubicación](002-captura-foto-pin/spec.md) | RF-1, RF-2 | Integrada | 23/28 |
| 003 | [Publicar una oferta](003-publicar-oferta/spec.md) | RF-3 | Integrada | 25/27 |
| 004 | [Cola de aprobación](004-cola-aprobacion/spec.md) | RF-15 | Integrada | 13/17 |
| 005 | [Mapa y lista](005-mapa-lista/spec.md) | RF-4, RF-5 | Integrada | 17/19 |
| 006 | [Despliegue e integración continua](006-despliegue-ci/spec.md) | — | En `main`; despliegue registrado en una rama sin fusionar | 12/32 (+5 en la rama) |
| 007 | [Ficha de detalle y ruta](007-ficha-detalle-ruta/spec.md) | RF-7 | Implementada el 07-12-2026 y validada en navegador el 09-12-2026; prueba en teléfonos pendiente | 16/17 |
| 008 | [Reportes, advertencias y límites por cuenta](008-reportes-control-cuenta/spec.md) | RF-9, RF-11, RF-13 | Backlog, no planificada | — |
| 009 | [Purga y respaldo](009-purga-respaldo/spec.md) | RF-10; RNF-D-2 | Backlog, no planificada | — |
| 010 | [Filtros, confirmaciones y búsqueda](010-should-sprint-3/spec.md) | RF-6, RF-8, RF-12 | Backlog Should, no planificada | — |

Las tareas sin marcar de las 001 a 006 son, en su mayoría, validaciones y mediciones que no se ejecutaron antes de la entrega del 10-12-2026. **No se marcan como hechas sin evidencia** (constitución V; enunciado §9.2). El detalle de lo que queda, por especificación:

- **001**: cobertura de `seguridad.py` e `identidad.py` (T032) y latencia desplegada (T033).
- **002**: confirmación del contrato 002→003 (T001), validaciones en computador y en teléfonos reales (T024, T025), cobertura (T026) y retiro de `/captura` (T028).
- **003**: validaciones 5 y 9 y prueba en teléfonos (T024); límites del área de servicio en OpenStreetMap (T025).
- **004**: T001 y T002 son tareas de entorno ya superadas por el trabajo hecho; faltan el `quickstart` contra la base local (T014) y la prueba en un teléfono (T017).
- **005**: `quickstart` (T018) y aviso de recortes (T019).
- **006**: el despliegue está registrado en `origin/006-despliegue-produccion` (T007, T008, T010, T011, T013), sin fusionar. Siguen T012, T014, T015 a T018, T020 a T023 y T028 a T032. T015, T016 y T032 dependen de la cuenta de Vercel y de permisos de administración, a cargo de J. San Martín.
- **007**: probar "Ir al local" en Android e iPhone (T012) y recorrer los diez escenarios del `quickstart` (T016).

El detalle del estado del desarrollo, los riesgos y el camino crítico está en el [plan de desarrollo](../docs/plan-desarrollo.md), §1 (con fecha 16-11-2026) y en el registro del [quickstart de la 006](006-despliegue-ci/quickstart.md).

## Backlog al cierre

El alcance Must del PRD §4.2 tiene 12 RF. Las especificaciones 001 a 006 cubren 7; la 007 cubre RF-7; las 008 y 009 cubren los 4 restantes y el `pg_dump` (RNF-D-2). La 010 cubre los Should del sprint 3. Las 008 a 010 se escribieron el 07-12-2026 para dejar el alcance documentado, **no para implementarlo antes de la entrega**: no tienen `plan.md` ni `tasks.md`.

| Bloque | RF | Decisiones del PRD que lo enmarcan |
|---|---|---|
| 007 | RF-7 | P-2 y P-9, decididas antes (§13.3) |
| 008 | RF-9, RF-11, RF-13 | P-4, P-12, P-13, P-14, P-33 y P-34, cerradas el 07-12-2026; ventana de 10 min de RF-11 (§13.4); estado `oculta` y suspensión de 7 días (§13.5) |
| 009 | RF-10, RNF-D-2 | P-3 y P-39, cerradas el 07-12-2026: purga cada 30 min y todo se borra a las 24 h (§13.5); P-14 fija la retención de `evento_emisor` en 90 días. P-16 sigue como propuesta y no bloquea |
| 010 | RF-6, RF-8, RF-12 | Solo decisiones de plan (búsqueda y presentación) |

Ninguna de las cuatro depende ya de una pregunta abierta del PRD: lo que queda es decisión de plan. P-1 (calendario de moderación) y P-25 (nombres de las categorías) siguen abiertas y afectan a la 008 y a la 003, pero no impiden planificarlas. El orden sugerido por riesgo es 009 (la purga incumple hoy el límite de 25 h), 008 (contenido falso y spam) y 010. La 007 ya está implementada, sus pruebas de integración pasan contra el PostGIS local y sus escenarios se recorrieron en un navegador; solo le falta la prueba en teléfonos (T012 de su `tasks.md`).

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
