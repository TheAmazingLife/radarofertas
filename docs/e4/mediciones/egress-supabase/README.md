# Consumo de egress de Supabase · radarOfertas

Al 10 de diciembre de 2026, el resumen de Supabase muestra **0.005 / 5 GB** de Egress sin caché para la organización radarOfertas. El ciclo seleccionado es **13 Nov 2026 - 13 Dec 2026** y el filtro abarca todos los proyectos (`All projects`).

| Métrica | Usage Summary (consumo / cuota) | Used in period (detalle) |
|---|---|---|
| Egress | 0.005 / 5 GB (<1%) | 0.01 GB |
| Cached Egress | 0 / 5 GB | 0.00 GB |

Las dos vistas muestran el consumo con distinta precisión. El detalle de Egress indica **0 GB** de excedente. [Captura del resumen](supabase-egress-2026-12-10.png) · [Captura del detalle](supabase-egress-2026-12-10-detalle.png)

## Egress por día

Supabase incluye el tráfico de caché en el desglose diario. En las seis capturas con etiqueta, el gráfico atribuye el **100.0%** de cada barra a Shared Pooler Egress.

| Día | Shared Pooler Egress | Evidencia |
|---|---:|---|
| 15 Nov 2026 | 98.479KB | Lectura directa en Safari, sin captura de la etiqueta |
| 17 Nov 2026 | 624.121KB | [Captura](diario/2026-11-17.png) |
| 18 Nov 2026 | 110.748KB | [Captura](diario/2026-11-18.png) |
| 19 Nov 2026 | 1.778MB | [Captura](diario/2026-11-19.png) |
| 08 Dec 2026 | 18.129KB | [Captura](diario/2026-12-08.png) |
| 09 Dec 2026 | 479.516KB | [Captura](diario/2026-12-09.png) |
| 10 Dec 2026 | 1.971MB | [Captura del día en curso, parcial](diario/2026-12-10.png) |
