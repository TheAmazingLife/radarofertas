# ADR-003 · El perfil Explorador consulta sin cuenta

| Campo | Valor |
|---|---|
| Estado | **Aceptada** (pendiente de verificar con usuarios). La caché de borde (decisión 3) la reemplaza [ADR-006](ADR-006-consultas-sin-cache-de-borde.md) |
| Fecha | 2026-10-19 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 3 (para E3, criterio C1) |
| Alcance | Quién necesita cuenta y para qué. Afecta §2.4 (perfiles), §2.3 (dimensionamiento), R-9 y la protección de las lecturas anónimas de la API. **No cambia la alternativa elegida ni la arquitectura.** |

## Contexto

El SRS v1.0.0 se contradice:

- La tabla de perfiles (§2.4) describe al Ahorrador Pragmático (Usuario Explorador) como **«Usuario registrado / lector»**.
- La mitigación de **R-9** («fricción en el registro provoque deserción de exploradores») dice lo contrario: «permitir explorar el mapa en modo lectura y exigir registro exclusivamente para publicar, votar o reportar».
- Los requisitos de exploración (**RF-4** mapa, **RF-5** lista, **RF-6** filtros, **RF-7** ficha y ruta, **RF-12** búsqueda) no piden cuenta: sus precondiciones son solo conectividad y posición. La cuenta aparece únicamente en las acciones de escritura: publicar (RF-1 a RF-3, RF-11), confirmar (RF-8), reportar (RF-9) y suspender (RF-13).

Además, el ADR-002 fijó como una de las dos prioridades del equipo el **acceso sin barreras**.

## Disparador

Inconsistencia detectada en la revisión del SRS para E2 (R-9 frente a §2.4), en un riesgo ya registrado.

> **Nota para E3:** la verificación (abajo) pide que la validación del concepto pregunte por la exigencia de cuenta. Si los participantes lo confirman, el disparador pasa a ser también **retroalimentación de usuarios**, uno de los que nombra el enunciado (§4.2.2), y fortalece esta iteración.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Explorar sin cuenta**; cuenta solo para publicar, confirmar o reportar | Elegida. |
| B. Cuenta obligatoria para todo | Pone una barrera justo donde está el valor (ver ofertas). Obliga a tratar el correo de todos los usuarios, contra la minimización de la Ley 21.719. Exige cambiar 5 RF. |
| C. Mapa sin cuenta, pero fotos o detalles solo con cuenta | Barrera a medias y confusa. No protege nada real (registrarse es gratis e inmediato) y requiere requisitos nuevos. |

## Decisión

1. **Lectura anónima:** mapa, lista, filtros, búsqueda, ficha y enlace de ruta (RF-4 a RF-7, RF-12) quedan disponibles sin cuenta.
2. **Registro perezoso:** la cuenta se pide en el momento en que alguien intenta publicar, confirmar o reportar. Se conserva la identidad que exigen los «tres reportes independientes» (RF-9), el límite de publicaciones por cuenta (RF-11, RNF-S-2) y las suspensiones (RF-13).
3. **Protección de las lecturas anónimas:**
   - **Límite de tasa por IP: 60 consultas/min.** Es muy superior al uso humano (el perfil del piloto es ~1 consulta cada 34 s) y suficiente para frenar el *scraping*. Responde HTTP 429 con `Retry-After`.
   - **Caché de borde de 30–60 s** en la consulta geográfica (ya prevista para R-13), para que las lecturas repetidas no lleguen a Supabase.
4. **Respuestas públicas sin datos personales:** las lecturas devuelven solo atributos públicos de la oferta. Nunca `user_id`, correo ni cuentas de votos por usuario.

## Consecuencias

**Positivas**
- **Acceso sin barreras:** quien abre la PWA ve ofertas en segundos. Es coherente con la prioridad del ADR-002 y con el mercado de dos lados (sin exploradores, nadie publica).
- **Menos datos personales (Ley 21.719):** solo tienen cuenta los contribuyentes y validadores.
- **El SRS queda coherente:** basta corregir §2.4. Los RF ya estaban escritos así.
- **La moderación no se debilita:** el abuso está en escribir, y escribir sigue exigiendo cuenta.

**Negativas o a vigilar**
- **Scraping y egress (R-13):** se mitigan con el límite por IP y la caché de borde. Un atacante con muchas IP podría eludir el límite, pero la caché sigue protegiendo la BD.
- **Métricas:** los exploradores ya no se cuentan por cuenta. Se miden con solicitudes anónimas (registro estructurado de RNF-M-3) y con la conversión explorar → registrarse.
- **Dimensionamiento (§2.3):** «~500 registrados» pasa a «~500 usuarios activos, de los cuales solo los contribuyentes y validadores tienen cuenta». La tabla Usuario queda más pequeña.
- **Matriz:** sin cambios. La fricción y accesibilidad de ALT-1 se mantiene en 4, porque el flujo crítico de 30 s (publicar) sigue pidiendo cuenta, y ALT-4 podría adoptar la misma regla.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Los usuarios prefieren explorar sin cuenta | Validación del concepto (A. Ibacache): pregunta explícita sobre la exigencia de cuenta | Semana 10–11 |
| El rebote en el registro no supera el 40 % (disparador de R-9) | Conversión explorar → registrarse en el piloto | Semanas 12–14 |
| El límite por IP no afecta a usuarios reales | 0 respuestas 429 a usuarios del piloto (registros de RNF-M-3); prueba con ráfaga > 60/min que sí recibe 429 | Sprint 1–2 y piloto |
| Las lecturas no exponen datos personales | Revisión del esquema de respuesta de la API en cada PR | Continuo |

## Efecto verificado (completar en E3)

Actualizado el 22-10-2026 con la prueba de concepto (`E2-pdr/poc/resultados.md`, datos crudos en `E2-pdr/poc/datos/`). Lo que todavía no se puede medir queda como *Pendiente*, con su fecha.

| Medición | Resultado | Veredicto |
|---|---|---|
| Opinión de los participantes sobre la exigencia de cuenta | Sin datos: la validación del concepto (A. Ibacache) no se ha registrado | *Pendiente* (semana 10–11) |
| Rebote en el registro / conversión explorar → registrarse | — | *Pendiente* (piloto, semanas 12–14) |
| Respuestas 429 a usuarios reales | — | *Pendiente* (sprint 1–2 y piloto) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `E2-pdr/informe/main.typ` | R-9 (mitigación adoptada), nota de §6.2, fricción de ALT-1 (§4.2), anexos (desviaciones y ADR) | Hecho (19-10-2026) |
| SRS v1.0.0 → v1.1 | §2.4 (Explorador: «usuario anónimo / lector»), §2.3 (registrados), R-9, nuevo requisito de límite por IP para lecturas anónimas (o ampliar RNF-S-2) | Pendiente para después de E2 |
| Guion de la validación del concepto | Agregar la pregunta sobre la exigencia de cuenta | Pendiente (A. Ibacache) |
