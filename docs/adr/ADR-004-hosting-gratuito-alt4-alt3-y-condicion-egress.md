# ADR-004 · ALT-4 y ALT-3 se evalúan con su hosting gratuito verificado; la decisión queda condicionada al egress

| Campo | Valor |
|---|---|
| Estado | **Aceptada**. [ADR-006](ADR-006-consultas-sin-cache-de-borde.md) precisa la condición de reapertura: el egress se mide sin caché de borde |
| Fecha | 2026-10-19 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 4 (para E3, criterio C1) |
| Alcance | Puntajes de costo y calendario de ALT-3 y ALT-4 en la matriz (informe §3, §4.2–§4.4, §7). **Complementa a ADR-002**, cuyos totales quedan reemplazados por los de este ADR. ALT-1 sigue elegida, pero con una condición explícita para reabrir la decisión. |

## Contexto

Tras ADR-002 quedaban dos supuestos sin fuente en la matriz:

1. **ALT-4** se costeaba con un VPS de pago (US$ 6–12/mes → costo 2), sin revisar si existía una VM gratuita.
2. **ALT-3** declaraba «cómputo gratuito para el bot» (costo 5) sin decir dónde, y «uMap vía API» sin verificar que esa API existiera.

## Disparador

Investigación con fuentes oficiales de los proveedores (19-10-2026), pedida por el líder técnico para cerrar supuestos antes de E2. Es **evidencia nueva**, no un cambio de preferencias.

## Hallazgos

**ALT-4 (VM gratuita)**
- **Oracle Cloud *Always Free*** ofrece:
  - Una VM Ampere A1 de hasta 2 OCPU y 12 GB de RAM, sin plazo.
  - Región Santiago (sa-santiago-1).
  - 10 TB/mes de egress.
- Sus riesgos:
  - Pide tarjeta.
  - **Recupera VM inactivas**: si en 7 días el p95 de CPU, red y memoria queda bajo 20 %. Un piloto pequeño cae ahí.
  - Hay errores de capacidad en A1.
  - La región de la cuenta no se puede cambiar.
  - Oracle redujo la cuota a la mitad sin aviso en 2025–26.
- Las demás opciones no sirven para 12 meses:
  - AWS: máximo 6 meses desde julio de 2025.
  - Google e2-micro: solo regiones de EE. UU. y 1 GB de egress.
  - Azure for Students: vence a los 12 meses y tiene ~1 GB de RAM.
  - Fly.io y Render: sin nivel gratuito útil.
- Fuentes: docs.oracle.com (FreeTier, Always Free Resources), aws.amazon.com (Free Tier 2025), docs.cloud.google.com/free, azure.microsoft.com/free/students, render.com/docs/free, docs.fly.io/about/pricing.

**ALT-3 (bot)**
- Con el diseño actual (python-telegram-bot por webhook en Vercel Hobby, estado en Supabase Free, caducidad con cron de GitHub Actions) el costo es US$ 0 y el uso de cuotas es muy bajo. Los riesgos son de plataforma:
  - La cláusula no comercial de Vercel Hobby.
  - La pausa de Supabase tras 7 días sin actividad.
  - La desactivación del cron de GitHub tras 60 días sin actividad en el repositorio.
- **uMap no tiene API oficial de escritura.** Las issues #175 y #1333 siguen abiertas, y el mantenedor advierte que la API interna puede cambiar sin aviso.
- `deleteMessage` solo borra mensajes con menos de 48 h de antigüedad.
- Fuentes: vercel.com/docs/plans/hobby, supabase.com/pricing, docs.github.com (eventos programados), github.com/umap-project/umap/issues/1333, core.telegram.org/bots/api#deletemessage.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. ALT-4 evaluada en su mejor versión (Oracle *Always Free*, costo 4)** | Elegida. Evita comparar contra una versión innecesariamente cara de la rival. |
| B. Mantener ALT-4 con VPS de pago (costo 2) y mostrar Oracle solo en la sensibilidad | Conserva márgenes amplios, pero expone la matriz a la crítica de «hombre de paja». |
| **C. ALT-3 con su diseño actual (costo 4, calendario 4)** | Elegida para ALT-3. Es la alternativa tal como se definió en el SRS. |
| D. ALT-3 en su mejor versión (Cloudflare Workers + D1, uMap leyendo un GeoJSON remoto: costo 5, calendario 4) | Descartada: sería otra alternativa (bot reescrito sin python-telegram-bot, uMap solo como visor). No cambiaría la ganadora (3,00). |

## Decisión

1. **ALT-4 = costo 4** (US$ 0 con riesgo material de perder la VM). El VPS de pago queda como su plan B (costo 2).
2. **ALT-3 = costo 4 y calendario 4**, por los riesgos de plataforma y la falta de API de escritura en uMap.
3. **ALT-1 sigue elegida** (4,35 frente a 4,15), con una **condición explícita para reabrir la decisión**: si el egress de la BD medido en la PoC supera 2,5 GB/mes **aun con la caché de borde**, el costo de ALT-1 baja a 4, ALT-4 sobre Oracle pasa a ganar (4,15 frente a 4,10) y la decisión se reabre con ALT-4 como candidata, en un ADR nuevo.

**Por qué ALT-1 recibe 5 y ALT-4 recibe 4,** si ambas son US$ 0 con riesgo de «inactividad»:
- Supabase pausa tras 7 días **sin actividad**, y el tráfico diario y el respaldo horario lo evitan de forma legítima.
- Oracle recupera la VM por **bajo uso de recursos**, y un piloto pequeño nunca alcanza el 20 % de una VM de 12 GB sin carga artificial.

## Consecuencias

**Matriz resultante** (pesos de ADR-002):

| | Costo | Calendario | Fricción y accesibilidad | Datos | Rendimiento | Moderación | **Total** |
|---|---|---|---|---|---|---|---|
| ALT-1 | 5† | 3 | 4 | 5 | 4† | 5 | **4,35** |
| ALT-4 | 4 | 4 | 4 | 5 | 3 | 5 | 4,15 |
| ALT-2 | 3 | 2 | 2 | 4 | 4 | 4 | 2,95 |
| ALT-3 | 4 | 4 | 2 | 1 | 2 | 3 | 2,75 |

**Positivas**
- La matriz ya no tiene supuestos de costo sin fuente, y resiste la pregunta «¿y una VM gratis?».
- La condición para reabrir la decisión es medible y está atada a una prueba ya planificada (PoC, prueba 4).

**Negativas o a vigilar**
- **La decisión deja de ser robusta frente a ALT-4.** Con ±10 puntos en cualquier peso, ALT-1 gana en los 12 casos, pero el margen mínimo es 0,06 (calendario +10). Mover en ±1 el costo o la fricción de ALT-1 o de ALT-4 cambia la ganadora. ALT-4 gana si el calendario pesa ≥ 29,2 % o el costo ≤ 6,3 %.
- **El egress pasa a ser la medición más importante de la PoC.** La caché de borde deja de ser opcional y debe estar activa durante la prueba 4.
- Los totales de ADR-002 (4,35 / 2,95 / 3,15 / 3,65) quedan reemplazados. ADR-002 no se edita, según las reglas de la bitácora.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| El egress de ALT-1, con caché de borde, es ≤ 2,5 GB/mes y ALT-1 se mantiene | PoC, prueba 4 (k6 + panel *Usage* de Supabase) | Antes de E2 |
| La comisión no observa una comparación sesgada contra ALT-4 | Observaciones de la comisión en E2 | E2 |

## Efecto verificado (completar en E3)

Actualizado el 22-10-2026 con la prueba de concepto (`E2-pdr/poc/resultados.md`, datos crudos en `E2-pdr/poc/datos/`). Lo que todavía no se puede medir queda como *Pendiente*, con su fecha.

| Medición | Resultado | Veredicto |
|---|---|---|
| Egress extrapolado con caché | **0,64 GB/mes sin caché** (13 % de la cuota). La caché de borde no hizo falta; el valor sin caché es una cota superior | **Cumple** (≤ 2,5 GB/mes) |
| ¿Se reabrió la decisión? | **No.** ALT-1 queda con costo 5 y total 4,35, frente a 4,15 de ALT-4. ALT-4 sobre Oracle queda como plan B si el egress real del piloto supera 2,5 GB/mes aun con caché (R-13) | **Decisión confirmada** |
| Observaciones de la comisión sobre la comparación con ALT-4 | — | *Pendiente* (E2) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `E2-pdr/informe/main.typ` | §3 (tecnologías, costo e incertidumbre de ALT-3 y ALT-4), §4.2, §4.3, §4.4 (condición de reapertura), §7 (presupuesto), anexos | Hecho (19-10-2026) |
| Presentación E2 (Google Slides; versión del 17-10 en `E2-pdr/presentacion_e2_17-10.pdf`) | Láminas 4, 5, 6 y 13 (lista en `E2-pdr/registro_lider_tecnico.md` §3) | Pendiente |
| `E2-pdr/poc/README.md` | Prueba 4 con la caché de borde activa | Pendiente |
| SRS v1.0.0 → v1.1 | §8.1 (tecnologías y costo de ALT-3 y ALT-4) y §8.2 | Pendiente para después de E2 |
