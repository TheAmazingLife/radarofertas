# Bitácora de decisiones de diseño (ADR) · RadarOfertas

Artefacto del **líder técnico** (enunciado §8.1: "diagramas formales, matriz de decisión y bitácora de decisiones de diseño").

**Dónde se usa:**
- **E2:** se cita desde el informe (anexos) para justificar los cambios respecto del SRS v1.0.0.
- **E3:** criterio C1 de la rúbrica. Cada iteración debe tener disparador, alternativas consideradas, decisión y efecto verificado.
- **E4:** va como anexo "Bitácora de decisiones de diseño".

Está aparte de las entregas porque cruza E2 → E4.

## Traslado al repositorio (15-11-2026)

Los ADR-001 a ADR-005 se escribieron fuera del repositorio, en la carpeta de trabajo del equipo, en las fechas de su índice. El 15-11-2026 se copiaron aquí **sin cambios**, conservando la numeración (PRD, P-20). Ese mismo día se actualizó solo su campo Estado: el equipo ya estaba informado, y ADR-006 y ADR-007 reemplazan partes de ADR-001, ADR-003 y ADR-004. Junto con ellos llegaron los resultados de la prueba de concepto que citan como evidencia.

Las rutas que aparecen dentro de los ADR-001 a ADR-005 son las de esa carpeta. Equivalen a:

| Ruta citada en los ADR | Dónde está ahora |
|---|---|
| `E2-pdr/poc/resultados.md` | [`docs/poc/resultados.md`](../poc/resultados.md) |
| `E2-pdr/poc/datos/` | [`docs/poc/datos/`](../poc/datos/) |
| `E2-pdr/RadarOfertas_E2_Revision_de_Diseno.pdf` (presentación final) | [`docs/e2/`](../e2/) |
| `E2-pdr/informe/main.typ`, `E2-pdr/presentacion_e2_17-10.pdf`, `E2-pdr/registro_lider_tecnico.md`, y el kit desplegable de la PoC (`api/`, `public/`, `sql/`, `herramientas/`, `README.md`) | Fuera del repositorio |

Según las reglas de abajo, la decisión de un ADR no se edita. Se actualizan solo el campo Estado, cuando otro ADR la reemplaza, y la sección "Efecto verificado", con lo medido.

## Índice

| ADR | Fecha | Título | Estado | Iteración |
|---|---|---|---|---|
| [ADR-001](ADR-001-supabase-reemplaza-neon.md) | 2026-10-18 | Supabase reemplaza a Neon como PostgreSQL + PostGIS | Aceptada; lo que se respalda lo reemplaza ADR-007 | Iteración 1 |
| [ADR-002](ADR-002-cost-se-minimiza-y-reponderacion.md) | 2026-10-19 | *Cost* pasa de «exactamente US$ 0» a costo minimizado; reponderación de la matriz (25/25/15/15/10/10) | Aceptada | Iteración 2 |
| [ADR-003](ADR-003-explorar-sin-cuenta.md) | 2026-10-19 | El perfil Explorador consulta sin cuenta; registro perezoso y límite de 60 consultas/min por IP | Aceptada; la caché de borde la reemplaza ADR-006 | Iteración 3 |
| [ADR-004](ADR-004-hosting-gratuito-alt4-alt3-y-condicion-egress.md) | 2026-10-19 | ALT-4 (Oracle *Always Free*) y ALT-3 se evalúan con su hosting gratuito verificado; la decisión queda condicionada al egress | Aceptada; condición cumplida el 22-10-2026 (egress 0,64 GB/mes) y precisada por ADR-006 | Iteración 4 |
| [ADR-005](ADR-005-limite-foto-500kb.md) | 2026-10-19 | El límite de la foto publicada sube de 250 KB a 500 KB (RNF-R-2); JPEG en iOS | Aceptada | Iteración 5 |
| [ADR-006](ADR-006-consultas-sin-cache-de-borde.md) | 2026-11-12 | Las respuestas con ofertas no usan caché de borde (P-36) | Aceptada | Iteración 6 |
| [ADR-007](ADR-007-respaldo-solo-lo-que-persiste.md) | 2026-11-15 | El respaldo `pg_dump` incluye solo lo que persiste (P-38) | Aceptada | Iteración 7 |
| [ADR-008](ADR-008-tailwind-para-los-estilos-de-la-pwa.md) | 2026-11-16 | Tailwind CSS para los estilos de la PWA | Aceptada | No cuenta como iteración |
| [ADR-009](ADR-009-rama-production-y-releases.md) | 2026-11-18 | Producción se publica desde la rama `production` con releases manuales | Aceptada (10-12-2026) | Iteración 8 (por confirmar) |
| [ADR-010](ADR-010-identidad-visual-y-flujo-de-la-pwa.md) | 2026-12-09 | Identidad visual nueva y rediseño del flujo de la PWA | **Propuesta** | Por confirmar |

## Reglas

- Un archivo por decisión: `ADR-NNN-titulo-corto.md`. La numeración no se reutiliza.
- Una decisión aceptada no se edita. Si cambia, se crea un ADR nuevo que la *reemplaza* y se marca la anterior como "Reemplazada por ADR-NNN".
- Cada ADR declara su **efecto esperado** y **cómo se verificará**. En E3 se completa la sección "Efecto verificado" con lo medido.

## Plantilla

```markdown
# ADR-NNN · Título

| Campo | Valor |
|---|---|
| Estado | Propuesta / Aceptada / Reemplazada por ADR-NNN |
| Fecha | AAAA-MM-DD |
| Decide | Nombre (rol) |
| Iteración | N (para E3) |

## Contexto
## Disparador
## Alternativas consideradas
## Decisión
## Consecuencias
## Efecto esperado y verificación
## Efecto verificado (completar en E3)
## Documentos afectados
## Fuentes
```
