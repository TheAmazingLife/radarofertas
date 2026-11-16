# Especificaciones

Una carpeta por funcionalidad de la línea de corte de E3 (PRD §14.2). Cada especificación cita los requisitos del PRD por su identificador; ante una diferencia, manda el PRD.

| # | Especificación | RF | Depende de | Preguntas del PRD por resolver | Responsable |
|---|---|---|---|---|---|
| 001 | [Cuentas y sesión](001-cuentas-sesion/spec.md) | RF-14 | Base | — | Daniel Soto (integrada) |
| 002 | [Captura de foto y ubicación](002-captura-foto-pin/spec.md) | RF-1, RF-2 | Base (solo cliente) | — | Joaquín San Martín |
| 003 | [Publicar una oferta](003-publicar-oferta/spec.md) | RF-3 | 001 y 002 | P-25 | Alonso Bustos |
| 004 | [Cola de aprobación](004-cola-aprobacion/spec.md) | RF-15 | 001; ofertas de 003 | — | Alan Ibacache |
| 005 | [Mapa y lista](005-mapa-lista/spec.md) | RF-4, RF-5 | Base (se prueba con seeds) | — | Cristóbal Figueroa |
| 006 | [Despliegue e integración continua](006-despliegue-ci/spec.md) | — | Base | P-21 | Martín Figueroa |

Al 16-11-2026 las seis tienen su código integrado a `main`. De la 006 falta el despliegue en Vercel, y en todas quedan tareas de validación abiertas en su `tasks.md`. El estado al día está en el [plan de desarrollo](../docs/plan-desarrollo.md), §1.

Asignación acordada el 12-11-2026. El trabajo que no es una especificación (datos de prueba, plan de pruebas, validación con usuarios, presentación de E3) está en el PRD §14.3.

Antes de empezar, lee el [plan de desarrollo](../docs/plan-desarrollo.md): dice qué archivos son de cada especificación, qué contrato entrega o recibe cada una y cómo se integran las migraciones.

## Cómo trabajar una especificación

1. Crea tu rama desde `main` con el nombre de la carpeta, por ejemplo `git switch -c 002-captura-foto-pin`.
2. Indica a Spec Kit en qué funcionalidad trabajas. El archivo `.specify/feature.json` es local y no se sube:

   ```json
   { "feature_directory": "specs/002-captura-foto-pin" }
   ```

3. Si la especificación tiene marcadores `[NEEDS CLARIFICATION]`, resuélvelos con el equipo o con `/speckit-clarify`, y anota la decisión también en el PRD.
4. Sigue con `/speckit-plan`, `/speckit-tasks` y `/speckit-implement`.
5. Abre un pull request hacia `main`. Lo que varias ramas comparten (esquema de la base de datos, contrato de la API) se integra a `main` cuanto antes.
