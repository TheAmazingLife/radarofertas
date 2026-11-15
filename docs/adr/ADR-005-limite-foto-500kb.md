# ADR-005 · El límite de la foto publicada sube de 250 KB a 500 KB (RNF-R-2)

| Campo | Valor |
|---|---|
| Estado | **Aceptada** (pendiente de informar al equipo) |
| Fecha | 2026-10-19 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 5 (para E3, criterio C1) |
| Alcance | RNF-R-2 y RF-1 (criterio de aceptación y Gherkin), TC-01, dimensionamiento del almacenamiento de imágenes, paso 2 de la secuencia «publicar oferta» y la relación arquitectura ↔ RNF (informe §2, §5.2, §5.3). No cambia la matriz de decisión. |

## Contexto

El SRS v1.0.0 fija RNF-R-2 en **≤ 250 KB por imagen transferida**, con esta justificación: «minimiza el consumo de paquetes de datos móviles de prepago en usuarios en terreno». RF-1 y TC-01 exigen además que la salida sea **WebP**.

Las fotos se guardan en **Cloudflare R2** (secuencia «publicar», paso 5: API → R2), no en Supabase. Supabase solo guarda la clave de la imagen.

## Disparador

Resultados de la PoC (prueba 1, 19-10-2026) y revisión del supuesto de red:

1. **Safari/iOS no genera WebP** y entrega JPEG. Con la calidad 0,8 de la PoC, la salida pesó **354 KB** (iPhone 13, iOS 27.0.1) y **611 KB** (iPhone 13 Pro). Android quedó en 44–80 KB (WebP).
2. **El supuesto de red del SRS ya no se cumple.** El estándar en Chile es 4G + 5G: a junio de 2026 hay 11,4 M de conexiones 4G y 10,8 M de 5G (Subtel). La mediana de descarga móvil es ~84 Mbps (Ookla, fines de 2025), y el consumo medio es de 30,8 GB al mes por conexión.
3. **Ninguna cuota gratuita impone el límite.** R2 Free incluye 10 GB-mes, 1 M de escrituras, 10 M de lecturas y egress sin costo. El volumen vivo en el pico es de 150 fotos.

## Análisis

| Argumento | Con 250 KB | Con 500 KB | Comentario |
|---|---|---|---|
| Almacenamiento en R2 (pico de 150 fotos) | 37,5 MB (0,4 % de 10 GB) | 75 MB (0,7 %) | No limita |
| Egress de R2 (≈ 1.500 fotos vistas/día) | ~11 GB/mes | ~22 GB/mes | Sin costo en R2 |
| Datos de quien mira (15 fotos/día, al máximo) | ~110 MB/mes | ~225 MB/mes | 0,4 % y 0,7 % de 30,8 GB/mes |
| Subida en 4G (~10 Mbps de subida, supuesto) | ~0,2 s | ~0,4 s | Despreciable frente a los 30 s para publicar |
| Supabase | No aplica | No aplica | Las fotos no pasan por Supabase |

Si las fotos se movieran a Supabase Storage, el egress (5 GB sin caché en Free) **no alcanzaría** con ninguno de los dos límites. Por eso R2 sigue siendo necesario.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| A′. Mantener 250 KB y reescribir su justificación (señal débil en interiores) | Viable y sin costo de cumplimiento (la PoC ya ajusta la calidad en iOS), pero su justificación se apoya en un supuesto no medido. |
| **B. Subir a 500 KB** | **Elegida.** Se apoya en datos verificados de red y de cuotas, deja holgura técnica y reduce el ajuste necesario en iOS. |
| C. 250 KB más una miniatura para el mapa | Descartada: con 4G/5G el ahorro de datos ya no compensa guardar dos objetos por oferta. |
| D. Bajar a 150 KB | Descartada: obliga a calidad baja o menos resolución en iOS y arriesga que no se lea el precio en la etiqueta. |

## Decisión

1. **RNF-R-2: ≤ 500 KB por imagen transferida.** Nueva justificación: acota el tiempo de subida y los datos del usuario con holgura. No lo impone ninguna cuota: R2 no cobra el egress y las fotos no pasan por Supabase.
2. **RF-1 y TC-01: «WebP donde el navegador lo soporte, JPEG en iOS».** Se reemplaza «WebP < 250 KB» por «≤ 500 KB».
3. **Lado mayor ≤ 1280 px** (antes decía «≤ 1280 × 720», lo que no coincide con fotos 4:3).
4. **Se mantiene el ajuste automático de calidad** (0,8 → 0,5 y luego resolución) como red de seguridad. Así una foto con mucho detalle en iOS igual queda bajo el límite.

## Consecuencias

**Positivas**
- La justificación de RNF-R-2 resiste la pregunta «¿por qué ese número?» con datos de 2026.
- En iOS, la calidad 0,8 ya cumple en uno de los dos equipos medidos (354 KB). El otro (611 KB) necesita un paso de ajuste.
- Ninguna cuota gratuita se acerca a su límite.

**Negativas o a vigilar**
- Se aparta del SRS v1.0.0. Hay que llevarlo a la v1.1.
- Quien tenga mala señal dentro del supermercado tarda el doble en subir la foto. No está medido. Se verifica en el sprint 1 si aparecen quejas de lentitud al publicar.
- **No cambia la matriz de decisión.** RNF-R-2 alimenta el criterio de fricción, pero el cambio aplica igual a todas las alternativas.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| La salida queda en ≤ 500 KB en Android y en iOS | PoC, prueba 1, con la página que ajusta la calidad, en al menos un iPhone | Antes de E2 |
| Publicar sigue tomando ≤ 30 s | Prueba de usabilidad del sprint 1 | Sprint 1 |
| La comisión acepta la revisión del requisito | Observaciones de la comisión en E2 | E2 |

## Efecto verificado (completar en E3)

Actualizado el 22-10-2026 con la prueba de concepto (`E2-pdr/poc/resultados.md`, datos crudos en `E2-pdr/poc/datos/`). Lo que todavía no se puede medir queda como *Pendiente*, con su fecha.

| Medición | Resultado | Veredicto |
|---|---|---|
| Tamaño de salida en Android | 29–80 KB en WebP (Motorola G20, dos A55, S24 FE) | **Cumple** (≤ 500 KB) |
| Tamaño de salida en iOS con la página nueva | Con la antigua (calidad fija 0,8, 960×1280): iPhone 13, 354 KB (cumple); iPhone 13 Pro, 611 KB (no cumple). **Con la nueva (26-10-2026), iPhone 13 Pro, iOS 26.6:** 298 KB, p95 168 ms (n = 30), calidad 0,8 en 1 intento: con esa foto el ajuste no se activó | **Cumple**, con salvedad: el ajuste de calidad queda por verificar con una foto > 500 KB (sprint 1) |
| Tiempo de publicación en el sprint 1 | — | *Pendiente* (sprint 1) |
| Observaciones de la comisión sobre el cambio del requisito | — | *Pendiente* (E2) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `E2-pdr/informe/main.typ` | §2 (almacenamiento), §5.2 (paso 2 de la secuencia), §5.3 (arquitectura ↔ RNF), anexo de la bitácora | Hecho (19-10-2026) |
| `E2-pdr/poc/public/index.html` y `E2-pdr/poc/resultados.md` | Límite de 500 KB y veredictos | Hecho (19-10-2026) |
| Presentación E2 (Google Slides; versión del 17-10 en `E2-pdr/presentacion_e2_17-10.pdf`) | L.1 (foto ≤ 250 KB → ≤ 500 KB) y L.7 (resultados de la PoC) | Pendiente |
| SRS v1.0.0 → v1.1 | RNF-R-2, RF-1 (criterio y Gherkin), TC-01, §2.3 (almacenamiento) | Pendiente para después de E2 |

## Fuentes

- Subtel, estadísticas del primer semestre de 2026, vía chocale.cl (2026-08) y diarioestrategia.cl.
- DataReportal, «Digital 2026: Chile» (mediana de descarga móvil de Ookla).
- Cloudflare R2 Pricing: developers.cloudflare.com/r2/pricing.
- Supabase Pricing y «Bandwidth & Storage Egress»: supabase.com/pricing, supabase.com/docs/guides/storage/serving/bandwidth.
- PoC RadarOfertas: `E2-pdr/poc/resultados.md`, `E2-pdr/poc/datos/foto_iphone-13*.csv`.
