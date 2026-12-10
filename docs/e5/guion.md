# Guion de la defensa E5

Reparto de la exposición de 15 minutos estrictos (enunciado §6, E5). Las láminas están en [`presentacion/`](presentacion/) y el HTML con notas en `RadarOfertas_E5_Defensa.html`. La demo tiene su guion propio en [`demo.md`](demo.md) y las preguntas probables, en [`preguntas.md`](preguntas.md).

Reglas que gobiernan este guion (enunciado §6, E5; rúbrica R5):

- A los 15:00 la exposición se interrumpe y lo no expuesto no se evalúa. El guion suma **13:45**: quedan 1:15 para los cambios de expositor y algún imprevisto de la demo. El tope de trabajo es **14:30**.
- Los seis integrantes intervienen.
- No se lee la lámina: cada lámina tiene una idea y el expositor la cuenta con sus palabras. Los textos de abajo son la idea a transmitir, no un libreto para memorizar.
- Ninguna cifra que no esté en la lámina o en `docs/`. Si alguien pregunta por algo que no se midió, se dice que no se midió.

## Reparto por bloque

| # | Bloque (criterio R5) | Láminas | Expositor | Duración | Acumulado |
|---|---|---|---|---|---|
| 1 | Problema y solución (C1, 12 %) | 1 a 3 | D. Soto | 1:45 | 1:45 |
| 2 | Fundamentación del diseño (C2 20 %, C3 8 %) | 4 a 8 | A. Bustos (4 a 6) · C. Figueroa (7 y 8) | 3:30 | 5:15 |
| 3 | Demostración en vivo (C4, 25 %) | 9 | J. San Martín · A. Ibacache · C. Figueroa; M. Figueroa en el respaldo | 4:00 | 9:15 |
| 4 | Calidad, costos y continuidad (C5 10 %, C6 8 %) | 10 a 13 | A. Ibacache (10 y 11) · M. Figueroa (12 y 13) | 2:55 | 12:10 |
| 5 | Cierre profesional (C7, 7 %) | 14 y 15 | D. Soto | 1:35 | 13:45 |

Puntos de control para quien lleve el cronómetro (**por asignar**; conviene alguien que no exponga en ese momento, por ejemplo M. Figueroa hasta la lámina 12):

| Al empezar la lámina | Debería ir en | Si va atrasado más de 20 s |
|---|---|---|
| 4 · Restricciones | 1:45 | Saltar el detalle de la banda de RNF de la lámina 4 |
| 9 · Demo | 5:15 | En la demo, no mostrar la lista por cercanía; ir directo del mapa a la ficha |
| 10 · RNF | 9:15 | Leer solo las filas "Por confirmar" que se hayan medido y el veredicto |
| 14 · Estado | 12:10 | En la lámina 15 decir solo el acierto, el error y la frase final |

Los roles del curso (enunciado §8.1) solo están documentados para A. Bustos, líder técnico (ADR-001). El rol de cada uno de los otros cinco: **por confirmar**; si se presentan con su rol, hay que acordarlo antes del ensayo.

## Qué dice cada uno

### Bloque 1 · Problema y solución · D. Soto · 1:45

**Lámina 1, portada (0:15).** "Buenos días. Somos RadarOfertas: Daniel, Joaquín, Alonso, Alan, Cristóbal y Martín. En quince minutos les vamos a contar qué problema atacamos, por qué lo diseñamos así, lo vamos a mostrar funcionando en vivo, y vamos a cerrar con lo que quedó y lo que no."

**Lámina 2, problema (0:45).** Contar el caso concreto: la farmacia rebaja un producto hasta las 20 h y quien pasa a las 21 h no se entera. La causa es que la rebaja es transitoria y local, y nadie la digitaliza; hoy circula por WhatsApp sin ubicación ni vencimiento. Dar las dos cifras públicas (21,2 % del gasto del hogar en alimentos, INE; $21.699 de diferencia en una canasta, SERNAC, medida en la RM). Cerrar con honestidad: "Lo que no medimos es cuántas rebajas quedan sin publicar en Concepción; eso sigue como hipótesis."

**Lámina 3, solución (0:45).** Los cuatro pasos: fotografía, ubica, un moderador aprueba, y cualquiera la encuentra en el mapa sin crear cuenta. Unir cada paso con el problema: el mapa por cercanía es porque la información no llega a quien está cerca; las 24 h son porque la información queda obsoleta. "El valor para quien compra es ver una rebaja cercana mientras todavía existe. Alonso va a explicar por qué lo construimos así."

### Bloque 2 · Fundamentación del diseño · 3:30

**Lámina 4, restricciones · A. Bustos (0:30).** "Cuatro restricciones mandaron en todas las decisiones: costo cero, la Ley 21.719, publicar con una mano en treinta segundos y el calendario del semestre." Mencionar la banda: esos son los RNF críticos que vuelven en la lámina de calidad.

**Lámina 5, matriz · A. Bustos (0:50).** Las cuatro alternativas son arquitecturas distintas, no lenguajes distintos. Los pesos: costo y fricción 25 % cada uno porque son la restricción dura y la propuesta de valor. ALT-1 gana con 4,35 frente a 4,15 del monolito en Oracle. "El margen es chico, y lo sabemos: si el egress de la base superaba 2,5 GB al mes, ganaba ALT-4. Por eso lo medimos en la prueba de concepto: 0,64 GB."

**Lámina 6, iteración · A. Bustos (0:50).** Disparador: la estimación de cómputo (~111 CU-h al mes) superaba la cuota gratuita de Neon (100) y el servicio se habría caído a fin de mes. Alternativas: seguir en Neon con mitigaciones, pagar Neon, un VPS o Supabase Free. Se eligió Supabase porque era la única a US$ 0 sin recortar horas. Efecto medido en la PoC: egress al 13 % de la cuota y primera respuesta p95 de 2,36 s. "Es la más significativa porque arrastró otras tres decisiones: un respaldo propio, sin caché de borde, y un registro de riesgos nuevo." Si preguntan: el disparador fue una estimación, no una medición fallida, y así está declarado en ADR-001. "Cristóbal sigue con la arquitectura."

**Lámina 7, arquitectura · C. Figueroa (0:40).** Seguir una oferta por los contenedores: la PWA limpia la foto en el teléfono, la API en Vercel no guarda estado, PostGIS responde la consulta por cercanía con índice GiST y la foto vive en R2. Una frase por caja ligada a su RNF. "La posición de quien mira el mapa viaja en el cuerpo de la solicitud y no en la URL, para que no quede en ningún log."

**Lámina 8, intercambios · C. Figueroa (0:40).** Decir cada fila con la forma "sacrificamos X para obtener Y por la restricción Z". Detenerse en la cuarta: "Sacrificamos cuatro requisitos Must del SRS, los reportes, la purga, el límite por cuenta y la suspensión, para tener el flujo principal desplegado a tiempo. Llegaron a `main` y a producción recién el 09-12, después de E3." Ceder a la demo: "Ahora lo van a ver funcionando."

### Bloque 3 · Demostración en vivo · 4:00

Guion paso a paso en [`demo.md`](demo.md). Reparto:

| Tramo | Quién maneja | Quién habla | Duración |
|---|---|---|---|
| Mapa sin cuenta, fotografiar, ubicar y publicar (pasos 0–4) | J. San Martín, en el teléfono de `publicador` | J. San Martín | 1:35 |
| Cola de moderación y aprobación (paso 6) | A. Ibacache, en el computador de `moderador` | A. Ibacache | 0:35 |
| Mapa, ficha y ruta al local (pasos 8–9) | C. Figueroa, en el dispositivo de `explorador` | C. Figueroa | 0:45 |
| *Opcional:* reportar una oferta (paso 10) | C. Figueroa, como `explorador` | C. Figueroa | 0:20 |
| *Opcional:* restaurarla desde la moderación (paso 11) | A. Ibacache, como `moderador` | A. Ibacache | 0:20 |
| Cambios de pantalla y cierre (pasos 5, 7 y 12) | — | C. Figueroa cierra | 0:25 |

Si a las 3:15 la ficha no terminó, los pasos 10 y 11 se saltan. Solo entran si se ensayaron en el entorno principal.

M. Figueroa no expone en la demo: tiene el entorno local levantado con el seed y, si el entorno principal falla, lo anuncia y cambia la pantalla (ver [`demo.md`](demo.md), plan de respaldo).

### Bloque 4 · Calidad, costos y continuidad · 2:55

**Lámina 10, RNF · A. Ibacache (0:45).** "Para cada requisito crítico tenemos objetivo, método y valor." Leer los veredictos, no la tabla. Interpretar: la foto y el GPS cumplen con evidencia de la PoC y de producción; el error de Haversine, 0,20 % contra PostGIS; accesibilidad 1,00 en Lighthouse, solo en la portada. Lo que no cumple o no se midió se dice así: la primera respuesta en producción (2,0 s) es una sola solicitud y no es concluyente; la latencia del mapa con k6 no se midió. Egress y despliegue siguen "Por confirmar (medición)": si no se miden antes, decir "no lo medimos".

**Lámina 11, pruebas y validación · A. Ibacache (0:40).** CI de la 009, 09-12-2026: 235 pruebas de la API, ninguna omitida, y 156 de la PWA. Cobertura de la API: 96 %, con las pruebas de integración contra PostGIS. Cobertura de la PWA: 96 a 100 % en los módulos de lógica, 22,3 % global porque las pantallas no tienen pruebas. Explicar la estrategia: unitarias de la lógica crítica e integración contra PostGIS en cada cambio. Un ejemplo de por qué sirve: en la revisión del PR de la 008, el CI detectó un interbloqueo (*deadlock*): dos reportes simultáneos contra ofertas del mismo autor se bloqueaban entre sí. Se corrigió antes de integrar (`specs/008-reportes-control-cuenta/research.md`). Luego, sin rodeos: "La validación con usuarios no la ejecutamos. Tenemos el protocolo, pero no tenemos resultados de éxito, tiempo ni SUS, así que el tiempo de publicar en treinta segundos sigue sin verificar." Ceder a Martín.

**Lámina 12, costos · M. Figueroa (0:45).** Estimado: 960 horas del semestre valorizadas en $14,8 millones con un valor hora que todavía no tiene fuente. Ejecutado: horas de la bitácora (**Por confirmar**) y facturación de los paneles (**Por confirmar**, objetivo US$ 0). Operación proyectada: US$ 0 mientras el egress quede bajo la cuota; si se supera, Supabase Pro a US$ 25 al mes.

**Lámina 13, continuidad · M. Figueroa (0:45).** Quién mantiene después del semestre (nombre **por confirmar**; la rúbrica pide un responsable identificado), cómo se publica una versión (pull request de `main` a `production`), qué se vigila cada semana y el backlog en orden de riesgo: la política de privacidad, validar una copia real del respaldo y recorrer con sesión, en producción, lo que trajo el segundo release (las 010 a 012 y el rediseño). Lo que se vigila incluye los minutos de GitHub Actions, porque la purga cada 30 min deja poco margen, y que `schedule` puede atrasarse. "Daniel cierra."

### Bloque 5 · Cierre profesional · D. Soto · 1:35

**Lámina 14, estado de los entregables (0:50).** Los doce RF Must están en `main` y en producción desde el primer release, el 09-12 (PR #35), con la migración `0004` aplicada; la primera purga borró 7 ofertas vencidas y sus 7 fotos. Los tres Should, la baja, Mis publicaciones y el rediseño llegaron el mismo día con el segundo release (PR #45), probados solo sin sesión. Decirlo sin rodeos: "La purga corre en producción desde el 09-12 y el respaldo desde el 10-12, con su bucket privado; falta validar una copia real". Decir también cada "no": la validación que no se hizo y la política de privacidad sin texto. Si sobra tiempo, nombrar un defecto conocido (fotos pendientes accesibles por su dirección pública).

**Lámina 15, lecciones (0:45).** El acierto (medir antes de decidir), el error (construir tarde y postergar la validación) y la responsabilidad (el sistema no está listo para un piloto abierto mientras falte la política de privacidad). Lo que haríamos distinto: fijar la validación con fecha y empezar a construir apenas cerró E2. Cerrar con la frase de la lámina y "¿Preguntas?".

## Ensayo

| Qué | Cómo | Estado |
|---|---|---|
| Ensayo completo cronometrado, con la demo en producción | Dos pasadas; anotar el tiempo de cada bloque aquí abajo | Por hacer |
| Ensayo del cambio al entorno local en medio de la demo | Cortar el wifi del teléfono a mitad de la demo y pasar al local | Por hacer |
| Ronda de preguntas cruzadas con [`preguntas.md`](preguntas.md) | Cada integrante responde preguntas de un componente que no hizo | Por hacer |

| Pasada | Bloque 1 | Bloque 2 | Bloque 3 | Bloque 4 | Bloque 5 | Total |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
