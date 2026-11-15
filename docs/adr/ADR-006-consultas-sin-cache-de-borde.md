# ADR-006 · Las respuestas con ofertas no usan caché de borde

| Campo | Valor |
|---|---|
| Estado | **Aceptada** |
| Fecha | 2026-11-12 (decisión P-36 del PRD); registrada como ADR el 2026-11-15 |
| Decide | Daniel Soto (aceptó la recomendación de la auditoría del PRD, §13.3) |
| Iteración | 6 (para E3, criterio C1) |
| Alcance | **Reemplaza la caché de borde de ADR-003** (decisión 3, segunda viñeta). Precisa la condición de reapertura de ADR-004, que hablaba de medir el egress "aun con la caché de borde". El límite de 60 consultas/min por IP de ADR-003 sigue vigente. No cambia la alternativa elegida ni la arquitectura. |

## Contexto

ADR-003 protegió las lecturas anónimas con dos medidas: un límite por IP y una **caché de borde de 30–60 s** en la consulta geográfica, para que las lecturas repetidas no llegaran a Supabase (R-13). ADR-004 hizo además de la caché una condición de la prueba de egress.

Dos requisitos chocan con esa caché (PRD P-36):

- **RF-3:** una oferta aprobada debe verse en el mapa en 5 s o menos. Con una caché de 30–60 s, una oferta recién aprobada puede tardar hasta un minuto en aparecer.
- **RF-9:** una oferta ocultada por reportes debe dejar de verse de inmediato. Con la caché, la respuesta anterior la sigue mostrando.

## Disparador

Auditoría del PRD del 12-11-2026 (pregunta P-36): inconsistencia entre una mitigación de riesgo (la caché de R-13) y dos requisitos funcionales. No es una medición ni un riesgo materializado.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| A. Mantener la caché de 30–60 s de ADR-003 | Incumple los 5 s de RF-3 y el ocultamiento inmediato de RF-9. |
| **B. Sin caché de borde en las respuestas con ofertas** | **Elegida.** La PoC ya midió el egress sin caché y quedó en 13 % de la cuota. |

## Decisión

Texto de P-36 (PRD §13.3):

1. **Las respuestas con ofertas no usan caché de borde.**
2. El mapa se actualiza al volver a la aplicación y con un botón de recarga.
3. Los "≤ 5 s" de RF-3 se cuentan desde la recarga.

## Consecuencias

**Positivas**
- RF-3 y RF-9 se pueden cumplir sin invalidar ninguna caché.
- El margen de egress ya está medido sin caché: 0,64 GB/mes, 13 % de 5 GB. ADR-004 lo declaró como "cota superior" y dejó constancia de que la caché no hizo falta (efecto verificado de ADR-004; `docs/poc/resultados.md`, prueba 4).

**Negativas o a vigilar**
- **R-13 pierde una mitigación.** El disparador del riesgo sigue igual: más de 3 GB de egress al día 20 (PRD §12).
- **Scraping:** sin caché, la única protección de la base frente a lecturas masivas es el límite por IP de ADR-003, que se construye después de E3 (PRD §13.3, P-15). Hasta entonces, las lecturas anónimas no tienen protección contra el abuso.
- **Condición de reapertura de ADR-004:** ahora se lee "si el egress medido **sin caché** supera 2,5 GB/mes". Si ocurre, se decide en un ADR nuevo qué hacer.
- Las fotos se sirven desde R2 (P-9) y no las afecta esta decisión.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Una oferta aprobada se ve en otro teléfono en ≤ 5 s desde la recarga | Escenario de aceptación de la 005 (FR-012) | E3 |
| El egress de la BD se mantiene ≤ 2,5 GB/mes sin caché | Panel *Usage* de Supabase | Piloto, semanas 12–14 |

## Efecto verificado (completar en E3)

| Medición | Resultado | Veredicto |
|---|---|---|
| Visible en ≤ 5 s desde la recarga | — | *Pendiente* (E3) |
| Egress de la BD durante el piloto | — | *Pendiente* (piloto) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| ADR-003 | Campo Estado: la caché de borde queda reemplazada por este ADR | Hecho (15-11-2026) |
| ADR-004 | Campo Estado: la condición de reapertura la precisa este ADR | Hecho (15-11-2026) |
| PRD | R-13 sin caché de borde (§12); efecto de P-36 reflejado (§13.3); C-14 en el registro de cambios (§15) | Hecho (15-11-2026) |
| `specs/005-mapa-lista/spec.md` | Ya lo aplica (FR-012) | Sin cambio |

## Fuentes

- PRD §13.2 (P-36) y §13.3 (decisiones del 12-11-2026).
- ADR-003, decisión 3; ADR-004, condición de reapertura y efecto verificado.
- `docs/poc/resultados.md`, prueba 4 (egress).
