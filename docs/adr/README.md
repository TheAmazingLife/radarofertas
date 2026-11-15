# Bitácora de decisiones de diseño (ADR) · RadarOfertas

Artefacto del **líder técnico** (enunciado §8.1: "diagramas formales, matriz de decisión y bitácora de decisiones de diseño").

**Dónde se usa:**
- **E2:** se cita desde el informe (anexos) para justificar los cambios respecto del SRS v1.0.0.
- **E3:** criterio C1 de la rúbrica. Cada iteración debe tener disparador, alternativas consideradas, decisión y efecto verificado.
- **E4:** va como anexo "Bitácora de decisiones de diseño".

Está en la raíz y no dentro de una entrega porque cruza E2 → E4. Cuando exista el repositorio del software, se puede mover a `docs/adr/` conservando la numeración.

## Índice

| ADR | Fecha | Título | Estado | Iteración |
|---|---|---|---|---|
| [ADR-001](ADR-001-supabase-reemplaza-neon.md) | 2026-10-18 | Supabase reemplaza a Neon como PostgreSQL + PostGIS | Aceptada | Iteración 1 |
| [ADR-002](ADR-002-cost-se-minimiza-y-reponderacion.md) | 2026-10-19 | *Cost* pasa de «exactamente US$ 0» a costo minimizado; reponderación de la matriz (25/25/15/15/10/10) | Aceptada | Iteración 2 |
| [ADR-003](ADR-003-explorar-sin-cuenta.md) | 2026-10-19 | El perfil Explorador consulta sin cuenta; registro perezoso y límite de 60 consultas/min por IP | Aceptada | Iteración 3 |
| [ADR-004](ADR-004-hosting-gratuito-alt4-alt3-y-condicion-egress.md) | 2026-10-19 | ALT-4 (Oracle *Always Free*) y ALT-3 se evalúan con su hosting gratuito verificado; la decisión queda condicionada al egress | Aceptada; condición cumplida el 22-10-2026 (egress 0,64 GB/mes) | Iteración 4 |
| [ADR-005](ADR-005-limite-foto-500kb.md) | 2026-10-19 | El límite de la foto publicada sube de 250 KB a 500 KB (RNF-R-2); JPEG en iOS | Aceptada | Iteración 5 |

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
