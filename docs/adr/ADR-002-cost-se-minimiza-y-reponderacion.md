# ADR-002 · *Cost* pasa de «exactamente US$ 0» a costo minimizado, y se reponderan los criterios

| Campo | Valor |
|---|---|
| Estado | **Aceptada** (pendiente de informar al equipo) |
| Fecha | 2026-10-19 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 2 (para E3, criterio C1) |
| Alcance | La restricción *cost* del SRS, los pesos y la escala de costo de la matriz de decisión (§8.2 del SRS; §4 del informe E2). **No cambia la alternativa elegida (ALT-1) ni la arquitectura.** |

## Contexto

El SRS v1.0.0 declara *cost* como restricción obligatoria: «el costo de infraestructura y servicios externos debe ser **exactamente US$ 0** mensuales durante todo el ciclo lectivo». Eso generaba tres problemas:

1. **Ambigüedad en la matriz.** El informe E2 v0.2 trataba *cost* como criterio eliminatorio, pero aun así puntuaba a ALT-2 y ALT-4. La presentación, en cambio, las puntuaba sin declararlo. Ante la comisión no había una postura única.
2. **La escala de costo no estaba definida.** El SRS solo fijaba «5 = US$ 0». Por eso ALT-2 (US$ 124 el primer año, con las dos tiendas) y ALT-4 (US$ 6–12/mes) tenían puntajes difíciles de defender: ALT-2 tenía 3 en las láminas y 2 en el informe.
3. **Los pesos no reflejaban las prioridades reales.** El equipo prioriza **el bajo costo y el acceso sin barreras** (sin instalar, en gama baja y con pocos datos). Sin embargo, el calendario pesaba lo mismo (20 %) que esas dos prioridades.

## Disparador

Revisión de la matriz por el líder técnico al reconciliar el informe con la presentación (19-10-2026). El equipo confirmó que *cost* **no es eliminatorio**: es una prioridad que se minimiza. No es una medición ni un riesgo materializado.

> **Nota para E3:** el enunciado (§4.2.2) nombra como disparadores una medición fallida, una prueba fallida, la retroalimentación de un usuario, un riesgo materializado o una observación de la revisión. Esta iteración surge de una revisión interna del diseño. Si la comisión de E2 comenta la matriz, conviene vincular esa observación a este ADR. Si no, en E3 se presenta como iteración menor y se prioriza otra como «la más significativa».

## Alternativas consideradas

| Opción | Problema |
|---|---|
| A. Mantener «exactamente US$ 0» como **filtro eliminatorio** | No refleja la postura del equipo; una matriz compensatoria que incluye alternativas descartadas de antemano es incoherente. |
| B. **Costo 1** para las alternativas que incumplen US$ 0, sin cambiar la restricción | Castiga igual a US$ 2/mes y a US$ 12/mes; sigue sin escala. |
| C. **Relajar la restricción a un tope** (p. ej. ≤ US$ 20/mes) | El equipo no tiene un presupuesto que justifique un tope concreto. |
| **D. Costo minimizado, sin tope, con escala absoluta y objetivo US$ 0** | Elegida. |

## Decisión

1. **Restricción *cost* (SRS v1.1):** «Costo objetivo: US$ 0/mes en el total a 12 meses (semestre y mantención posterior). Todo costo mayor debe mejorar otro criterio de la matriz y quedar justificado en un ADR». Verificación: facturación de los proveedores y la existencia del ADR.
2. **Medida del costo:** el **equivalente mensual del total a 12 meses**. Captura los pagos únicos y anuales sin esconder la operación posterior al curso. Se descartó un horizonte semestral, porque el SRS y las cuotas gratuitas son mensuales y el sistema debe operar después del semestre.
3. **Escala de costo**, fijada antes de puntuar:

   | Nivel | Definición |
   |---|---|
   | 5 | US$ 0, con uso estimado ≤ 50 % de cada cuota gratuita |
   | 4 | US$ 0, con uso estimado > 50 % de alguna cuota |
   | 3 | > US$ 0 y ≤ US$ 3/mes |
   | 2 | > US$ 3 y ≤ US$ 10/mes |
   | 1 | > US$ 10/mes |

   Los rangos de precio se puntúan por su punto medio.
4. **ALT-2 se costea solo con Google Play** (US$ 25 único ≈ US$ 2,1/mes). El SRS ya decía «App Store si el presupuesto lo permite».
5. **Pesos.** Se propusieron argumentados, en lugar de derivarlos por AHP (el líder técnico prefirió no hacer las 15 comparaciones):

   | Criterio | v0.2 | **v0.3** | Argumento |
   |---|---|---|---|
   | Costo de operación (12 meses) | 20 | **25** | Prioridad declarada; no hay presupuesto para operar después del semestre |
   | Fricción y accesibilidad de entrada | 20 | **25** | Prioridad declarada; es la propuesta de valor |
   | Factibilidad en el calendario | 20 | **15** | Obligatoria, pero ninguna alternativa es imposible en el plazo |
   | Minimización de datos personales | 15 | **15** | Legal; las que cumplen lo hacen por igual |
   | Rendimiento del mapa y la consulta | 15 | **10** | Con 10² ofertas casi cualquier alternativa cumple; lo acota la PoC |
   | Control de moderación y caducidad | 10 | **10** | Discrimina poco |

6. **Puntajes revisados uno por uno** con el líder técnico. Se confirmaron los del informe v0.2, salvo el costo de ALT-2, que sube de 2 a 3.

## Consecuencias

**Matriz resultante** (informe §4.2):

| | Costo | Calendario | Fricción y accesibilidad | Datos | Rendimiento | Moderación | **Total** |
|---|---|---|---|---|---|---|---|
| ALT-1 | 5† | 3 | 4 | 5 | 4† | 5 | **4,35** |
| ALT-4 | 2 | 4 | 4 | 5 | 3 | 5 | 3,65 |
| ALT-3 | 5 | 5 | 2 | 1 | 2 | 3 | 3,15 |
| ALT-2 | 3 | 2 | 2 | 4 | 4 | 4 | 2,95 |

**Positivas**
- Hay una sola postura ante la comisión: ninguna restricción es filtro y todo se compara en la matriz.
- La sensibilidad mejora:
  - Con ±10 puntos en cualquier peso, ALT-1 gana en los 12 casos; el margen mínimo sube de 0,24 a **0,39**.
  - Con ±1 en cualquier puntaje, ALT-1 sigue ganando; el margen mínimo es **0,45**.
  - En el peor caso de la PoC, ALT-1 baja a **4,00** y sigue sobre los 3,65 de ALT-4.
- **La decisión no depende de los pesos nuevos:** con los de la v0.2, ALT-1 también gana (4,25 frente a 3,70).
- La pregunta «¿por qué el costo pesa 25 %?» tiene una respuesta directa: es una de las dos prioridades del equipo, y ALT-1 gana con cualquier peso de costo sobre 2,2 %.

**Negativas o a vigilar**
- **La ventaja de ALT-1 sobre ALT-4 proviene casi por completo del costo:** si el costo no las distinguiera, ALT-4 ganaría por 0,05. Se declara en el informe (§4.3 y §4.4).
- **Relación con ADR-001:** ADR-001 descartó Neon Launch (~US$ 12/mes) porque «viola la restricción *cost*». Con esta redefinición, el argumento correcto es que **cuesta más sin mejorar otro criterio** frente a Supabase Free (escala: nivel 1 frente a 5). La decisión de ADR-001 no cambia. Según las reglas de la bitácora, ADR-001 no se edita: esta nota lo complementa.
- La restricción queda sin tope. Cualquier costo futuro necesita un ADR que muestre qué criterio mejora.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| La comisión no observa incoherencia entre la restricción *cost* y la matriz | Observaciones de la comisión en E2 | E2 (jueves 29-10-2026) |
| ALT-1 sigue primera tras la PoC | Recalcular la matriz con los puntajes † medidos | Antes de E2 |
| La facturación se mantiene en US$ 0 | Paneles de facturación de Vercel, Supabase y Cloudflare | Mensual, semanas 12–14 |

## Efecto verificado (completar en E3)

Actualizado el 22-10-2026 con la prueba de concepto (`E2-pdr/poc/resultados.md`, datos crudos en `E2-pdr/poc/datos/`). Lo que todavía no se puede medir queda como *Pendiente*, con su fecha.

| Medición | Resultado | Veredicto |
|---|---|---|
| Observaciones de la comisión sobre la matriz | — | *Pendiente* (E2, jueves 29-10-2026) |
| Total de ALT-1 con puntajes medidos | **4,35**, sin cambio: la PoC confirmó los puntajes † (costo 5 con 0,64 GB/mes de egress; rendimiento 4 con 2,36 s y ≥ 52 FPS). ALT-4 sigue en 4,15 | **Cumple**: ALT-1 sigue primera |
| Facturación del período | — | *Pendiente* (mensual, semanas 12–14) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `E2-pdr/informe/main.typ` | v0.3: §1 (fila 5), §3 (costo equivalente; ALT-2 solo Google Play), §4.1–§4.4, §7 (presupuesto US$ 20), anexos y declaración de IA | Hecho (19-10-2026) |
| Presentación E2 (Google Slides; versión del 17-10 en `E2-pdr/presentacion_e2_17-10.pdf`) | Láminas 1, 4, 5, 6 y 13 (lista en `E2-pdr/registro_lider_tecnico.md` §3) | Pendiente |
| SRS v1.0.0 → v1.1 | Restricción *cost* (§2.6), §8.1 (costo de ALT-2), §8.2 (pesos, criterio y escala) | Pendiente para después de E2 |
