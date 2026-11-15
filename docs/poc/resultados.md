# PoC RadarOfertas · Resultados

**Responsable:** A. Bustos · **Fechas de medición:** 19-10-2026 y 22-10-2026 (Motorola G20) · **Datos crudos:** `poc/datos/`
**BD:** Supabase Free (cambio desde Neon por ADR-001, 18-10-2026)

## Condiciones declaradas

| Condición | Valor |
|---|---|
| Región de Supabase / de Vercel | sa-east-1 / gru1 (el plan Free ofreció sa-east-1: sí; host del pooler `aws-1-sa-east-1`) |
| Versión de Postgres y de PostGIS | `17.11` / `3.3.7 a0c7967` |
| Instancia de Supabase | Nano (Free): CPU compartida, 0,5 GB de RAM |
| Teléfono (modelo, Android, Chrome) | Dos Samsung Galaxy A55 (**gama media**, no gama baja: ver desviaciones), Android 16: el propio (Chrome 155) y el de un compañero (Chrome 154, foto JPEG de 2,6 MB desde Fotos, sin GPS). **Gama baja: Motorola G20** (22-10-2026), Chrome 155, pantalla de 90 Hz; versión de Android sin confirmar (el user agent reducido de Chrome siempre dice "Android 10; K"). Foto JPEG de 1,9 MB desde Fotos, con el GPS ya redactado |
| iPhone (modelo, iOS, Safari) | iPhone 13 Pro, **iOS 26.6**, Safari 26.6 (el user agent dice iOS 18.7 porque Safari 26 congela esa cifra; versión real confirmada por el dueño el 26-10-2026). Foto de entrada: JPEG de 3,1 MB elegida desde Fotos, llegó sin GPS. **iPhone 13**, iOS 27.0.1, Safari 27.0.1: HEIC de 2,2 MB elegida desde Archivos, **llegó con GPS** |
| Foto de entrada (MB, resolución, con GPS) | Teléfono: JPEG de 6,4 MB y de 2,3 MB, 9:16 (salida 720×1280); **GPS borrado por Android 16** al entregarla a Chrome, tanto desde Fotos como desde Archivos. PC: JPEG sintético de 3,9 MB, 4000×3000, con GPS escrito por exiftool |
| Método del egress | Tamaño medio de 5 respuestas × 1.500 consultas/día × 30 + tamaño de tablas × 720 respaldos (**proyección**, plan de un día) |
| Purga incluida en el tráfico | No (consultas de purga despreciables frente a la consulta geográfica) |

## Resultados frente a los umbrales (completa la lámina 7)

| Prueba | Umbral | Resultado | Veredicto | Datos crudos | Decisión que dispara |
|---|---|---|---|---|---|
| 1 · Compresión WebP + EXIF (Android) | < 2 s (p95) | p50 617 ms · **p95 776 ms** · máx. 944 ms (n = 50; 6,4 MB: p95 776 ms) · salida 77–80 KB (≤ 500 KB) · GPS en la salida: **ninguno** (verificado en el PC con exiftool). Segundo A55: p50 368 ms · **p95 458 ms** · máx. 491 ms (n = 30) · salida 44 KB. S24 FE: p50 340 ms · **p95 392 ms** · máx. 396 ms (n = 30) · salida 58 KB. Redmi Note 14 Pro: p50 387 ms · p95 453 ms (n = 20) · salida 188 KB, **no válido como medición**: la entrada era una imagen de 264 KB y 896×1200, no una foto de cámara (no hubo reducción). **Motorola G20 (gama baja):** p50 675 ms · **p95 860 ms** (máx.; n = 10) · salida WebP de 29 KB, 960×1280 | **Cumple** | `datos/foto_motorola-g20.csv`, `datos/foto_samsung-s24-fe.csv`, `datos/foto_redmi-note-14-pro.csv`, `datos/foto_samsung-a55.csv`, `datos/foto_samsung-a55_archivos.csv`, `datos/foto_galaxy-a55-companero.csv`, `datos/exif_pc_verificacion.txt` | Si supera 2 s: pasa al servidor |
| 1 · Compresión (iPhone) | < 2 s (p95) y ≤ 500 KB (ADR-005; era 250 KB) | iPhone 13 Pro: p50 146 ms · **p95 209 ms** (n = 30) · salida **JPEG de 611 KB**. iPhone 13: p50 191 ms · **p95 295 ms** (n = 10) · salida **JPEG de 354 KB** · entrada con GPS → **salida sin GPS** (leído con exifr en el teléfono). Ambas 960×1280; Safari no genera WebP. **Repetición del 26-10-2026, iPhone 13 Pro con la página nueva:** foto de cámara de 2,77 MB desde Fotos · p50 153 ms · **p95 168 ms** · máx. 263 ms (n = 30) · salida **JPEG de 298 KB**, calidad 0,8, 1 intento · sin GPS | **Cumple, con salvedad.** Tiempo y borrado de GPS cumplen en ambos iPhone. Tamaño: iPhone 13 **cumple** (354 KB); iPhone 13 Pro **no cumplía** con la página antigua (611 KB) y **cumple** con la página nueva (298 KB). Salvedad: con esta foto la página no tuvo que bajar la calidad (0,8, 1 intento), así que el ajuste para fotos que superan 500 KB queda sin verificar; se prueba con una foto más pesada en el sprint 1 | `datos/foto_iphone-13-pro.csv`, `datos/foto_iphone-13-pro_26-10.csv`, `datos/foto_iphone-13.csv` | Safari no genera WebP → JPEG en iOS (ADR-005). Si la salida supera 500 KB, la página baja la calidad del JPEG hasta quedar bajo el límite; volver a medir el tiempo en el iPhone 13 Pro |
| 2 · 200 marcadores agrupados | ≥ 30 FPS | A55, sin animación (4 recorridos): media 59,6–59,9 FPS · **peor segundo 58 FPS**; con animación (1): media 59,4 · peor segundo 52. iPhone 13 Pro, sin animación (3): media 59,8–60,0 · **peor segundo 57 FPS**. iPhone 13, con animación (1): media 59,9 · peor segundo 58. Segundo A55, sin animación (3): media 59,7–59,8 · **peor segundo 57**. Redmi Note 14 Pro, sin animación (1): media 61,2 · peor segundo 59. S24 FE (1): media 33,3 · peor segundo **0**, **no válido**: un segundo sin cuadros indica que la página quedó oculta ~8 s (cambio de app o pantalla apagada); hay que repetir. **Motorola G20 (gama baja), con animación (1):** media 87,5 FPS · **peor segundo 81 FPS** (supera 60 porque la pantalla es de 90 Hz) | **Cumple** | `datos/mapa_motorola-g20.csv`, `datos/mapa_samsung-s24-fe.csv`, `datos/mapa_redmi-note-14-pro.csv`, `datos/mapa_galaxy-a55-companero.csv`, `datos/mapa_samsung-a55.csv`, `datos/mapa_iphone-13-pro.csv`, `datos/mapa_iphone-13.csv` | Si baja de 30: menor radio por defecto o agrupar en el servidor |
| 3 · Arranque en frío (10 muestras; el SRS pide 20) | ≤ 3 s | p50 1,83 s · p95 2,36 s (máx.; n = 10, 10/10 en frío) | **Cumple** | `datos/arranque_frio.csv` | Si supera 3 s: rendimiento de ALT-1 baja a 3 |
| 4 · Egress de la BD (**decisiva**, ADR-004) | ≤ 2,5 GB/mes | 12,7 KB/respuesta (13.003 B, 117 ofertas en 5 km) → 0,59 GB/mes consultas + 0,05 GB/mes respaldos = **0,64 GB/mes** (13 % de 5 GB) | **Cumple** | `datos/egress.csv` | Si supera: caché de borde y volver a medir; si sigue sobre 2,5 GB, costo de ALT-1 = 4, gana ALT-4 y se reabre |
| 5 · Respaldo `pg_dump` | ≤ 1 MB y ≤ 60 s | **Postergado al sprint 1**; tamaño de tablas como cota: 72 KB (73.728 B) | — | `sql/tamano.sql` | No mueve puntajes; condición de implementación de RNF-D-2 |

### Desviaciones declaradas (plan de un día)

- ~~Compresión solo en Android (sin iPhone)~~ → **medida en un iPhone 13 Pro** (19-10-2026). Es gama alta, así que sus tiempos son optimistas.
- **Hallazgo en iOS:** Safari entrega JPEG de 354 KB (iPhone 13) y 611 KB (iPhone 13 Pro) con la calidad 0,8 fija de la PoC, sobre el límite original de 250 KB (RNF-R-2). **ADR-005 sube el límite a 500 KB** (4G/5G en Chile, R2 sin costo de egress) y la página ajusta la calidad hasta quedar bajo el límite. En iOS hay que ajustar la calidad o la resolución hasta quedar bajo el límite y volver a medir el tiempo. No cambia ningún puntaje de la matriz (el tiempo sobra: p95 209 ms), pero es una condición de implementación y va en el ADR de JPEG en iOS.
- Arranque en frío con 10 muestras en vez de 20.
- Egress proyectado desde el tamaño medio de 5 respuestas en vez de 2 h de tráfico con k6 (el egress es lineal en el número de consultas).
- Respaldo `pg_dump` postergado al sprint 1; para el egress se usa el tamaño de las tablas como cota superior.
- ~~Teléfono de gama media (Samsung A55) en vez de gama baja~~ → **medido en un Motorola G20 de gama baja** (22-10-2026): p95 860 ms frente a 2 s y peor segundo de 81 FPS frente a 30. Cumple con margen amplio. Solo se hizo 1 ronda de 10 fotos y 1 recorrido **con** animación.
- iPhone 13: solo 1 ronda de 10 fotos (no 3) y 1 recorrido de mapa **con** animación (no 3 sin animación). El margen es amplio, así que no se repite.
- **Borrado de GPS en el teléfono: verificado en iOS** (iPhone 13: HEIC con GPS desde Archivos → JPEG sin GPS, leído con exifr). **En Android, verificado en el PC.** Android 16 entrega a Chrome las fotos con la ubicación ya borrada (sin `ACCESS_MEDIA_LOCATION`), desde Fotos y desde Archivos, así que en el teléfono no hay entrada con GPS. Se pasó una foto con GPS por la misma función `comprimir()` en Chromium headless y `exiftool` no encontró campos GPS ni EXIF en la salida (solo un perfil sRGB). El tiempo del teléfono sigue siendo válido: el GPS no cambia el trabajo de compresión. El Motorola G20 también entregó la foto con el GPS redactado (desde Fotos), así que no es exclusivo del A55. Hallazgo para el diseño: en Android la ubicación de la foto no llega al navegador, así que la de la oferta debe venir de la Geolocation API, no del EXIF.

### Desglose del arranque en frío

| Componente | p50 | p95 |
|---|---|---|
| Conexión al pooler de Supabase (`db_connect_ms`) | 81 ms | 148 ms |
| Consulta (`db_query_ms`) | 331 ms | 388 ms |
| Total visto por el cliente (`t_total_s`) | 1,83 s | 2,36 s |
| Muestras con la función de Vercel fría | 10 / 10 | |

Muestras 1–8: 04:05–07:35 (1,74–1,88 s). Se detuvo la prueba para mover el PC y se reanudó a las 09:41 con el mismo protocolo (30 min sin tráfico antes de cada muestra). Muestras 9–10: 10:11 y 10:41 (2,36 s), ~0,5 s más lentas, probablemente por otra red o por la carga diurna. Conexión y consulta a la BD no cambiaron (≈ 0,45 s): el resto del tiempo es el arranque de la función de Vercel. Con n = 10, el p95 es el máximo.

## Efecto en la matriz de decisión (informe §4.2)

| Resultado | Criterio que ajusta | Puntaje provisional de ALT-1 | Puntaje nuevo |
|---|---|---|---|
| FPS del mapa y arranque en frío | Rendimiento del mapa (10 %) | 4 † | **4** (confirmado: 58 FPS y 2,36 s) |
| Compresión | Factibilidad / calendario (15 %) | 3 | **3** (sin cambio: la compresión en el cliente es factible; no hay regla que suba el puntaje) |
| Egress de la BD | Costo de operación, 12 meses (25 %) | 5 † (era 4 con Neon) | **5** (confirmado: 0,64 GB/mes) |

Puntaje ponderado nuevo de ALT-1: **4,35, sin cambio: las cuatro pruebas cumplen y ALT-1 sigue primera** (las † quedan confirmadas; informe v0.3 con ADR-004: ALT-1 4,35; ALT-4 4,15; ALT-2 2,95; ALT-3 2,75). **Regla de ADR-004:** si falla solo el arranque en frío, ALT-1 queda en 4,25 y sigue primera; **si falla el egress (aun con caché de borde), ALT-1 baja a 4,10 o 4,00, gana ALT-4 (4,15) y la decisión se reabre.** Si cambia, recalcular la sensibilidad (informe §4.3, láminas 5 y 6) y completar "Efecto verificado" en ADR-001, ADR-002 y ADR-004.
