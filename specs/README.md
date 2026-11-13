# Especificaciones

Una carpeta por funcionalidad de la línea de corte de E3 (PRD §14.2). Cada especificación cita los requisitos del PRD por su identificador; ante una diferencia, manda el PRD.

| # | Especificación | RF | Depende de | Preguntas del PRD por resolver | Responsable |
|---|---|---|---|---|---|
| 001 | [Cuentas y sesión](001-cuentas-sesion/spec.md) | RF-14 | Base | — | Por asignar |
| 002 | [Captura de foto y ubicación](002-captura-foto-pin/spec.md) | RF-1, RF-2 | Base (solo cliente) | — | Por asignar |
| 003 | [Publicar una oferta](003-publicar-oferta/spec.md) | RF-3 | 001 y 002 | P-25 | Por asignar |
| 004 | [Cola de aprobación](004-cola-aprobacion/spec.md) | RF-15 | 001; ofertas de 003 | — | Por asignar |
| 005 | [Mapa y lista](005-mapa-lista/spec.md) | RF-4, RF-5 | Base (se prueba con seeds) | — | Por asignar |
| 006 | [Despliegue e integración continua](006-despliegue-ci/spec.md) | — | Base | P-21 | Por asignar |

002, 005 y 006 pueden partir de inmediato. 003 y 004 necesitan que 001 defina cómo se identifica una solicitud; mientras tanto avanzan con una cuenta y ofertas de prueba.

## Cómo trabajar una especificación

1. Crea tu rama desde `main` con el nombre de la carpeta, por ejemplo `git switch -c 002-captura-foto-pin`.
2. Indica a Spec Kit en qué funcionalidad trabajas. El archivo `.specify/feature.json` es local y no se sube:

   ```json
   { "feature_directory": "specs/002-captura-foto-pin" }
   ```

3. Si la especificación tiene marcadores `[NEEDS CLARIFICATION]`, resuélvelos con el equipo o con `/speckit-clarify`, y anota la decisión también en el PRD.
4. Sigue con `/speckit-plan`, `/speckit-tasks` y `/speckit-implement`.
5. Abre un pull request hacia `main`. Lo que varias ramas comparten (esquema de la base de datos, contrato de la API) se integra a `main` cuanto antes.
