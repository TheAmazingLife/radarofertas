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
| 1 | Problema y solución (C1, 12 %) | 1 a 3 | J. San Martín (1 y 2) · D. Soto (3) | 1:45 | 1:45 |
| 2 | Fundamentación del diseño (C2 20 %, C3 8 %) | 4 a 8 | A. Bustos (4 a 6) · C. Figueroa (7 y 8) | 3:30 | 5:15 |
| 3 | Demostración en vivo (C4, 25 %) | 9 | D. Soto · A. Ibacache · C. Figueroa; M. Figueroa en el respaldo | 4:00 | 9:15 |
| 4 | Calidad, costos y continuidad (C5 10 %, C6 8 %) | 10 a 13 | A. Ibacache (10 y 11) · M. Figueroa (12 y 13) | 2:55 | 12:10 |
| 5 | Cierre profesional (C7, 7 %) | 14 y 15 | M. Figueroa (14) · J. San Martín (15) | 1:35 | 13:45 |

**J. San Martín queda a cargo de la presentación**: coordina el ensayo, lleva el tiempo y mantiene al día el HTML y el PDF. En sus propios tramos —la portada, el problema y las lecciones— el cronómetro lo toma D. Soto.

Puntos de control del cronómetro:

| Al empezar la lámina | Debería ir en | Si va atrasado más de 20 s |
|---|---|---|
| 4 · Restricciones | 1:45 | Saltar el detalle de la banda de RNF de la lámina 4 |
| 9 · Demo | 5:15 | En la demo, no mostrar la lista por cercanía; ir directo del mapa a la ficha |
| 10 · RNF | 9:15 | Leer solo los veredictos que no son "Cumple": latencia solo en local, despliegue y purga |
| 14 · Estado | 12:10 | En la lámina 15 decir solo el acierto, el error y la frase final |

Los recortes no se discuten en vivo: los aplica el encargado de la presentación en cuanto el cronómetro pasa el margen de 20 s.

El reparto queda parejo y nadie queda sin hablar: cada integrante expone entre 1:45 y 2:30, con 2:14 de promedio. Los 0:20 que faltan para 13:45 son los cambios de pantalla de la demo, sin voz.

### Tiempo de habla por integrante

| Integrante | Dónde habla | Tiempo | Diferencia con 2:14 |
|---|---|---|---|
| D. Soto | Solución (3) y demo del publicador (pasos 0–4) | 2:20 | +0:06 |
| J. San Martín | Portada (1), problema (2) y lecciones (15) | 1:45 | −0:29 |
| A. Bustos | Restricciones (4), matriz (5) e iteración (6) | 2:10 | −0:04 |
| C. Figueroa | Arquitectura (7), intercambios (8) y demo del explorador (pasos 8–10 y cierre) | 2:30 | +0:16 |
| A. Ibacache | RNF (10), pruebas (11) y demo del moderador (pasos 6 y 11) | 2:20 | +0:06 |
| M. Figueroa | Costos (12), continuidad (13) y estado de los entregables (14) | 2:20 | +0:06 |

J. San Martín abre y cierra, además de coordinar la presentación; D. Soto expone la solución y la primera parte de la demo. C. Figueroa y A. Ibacache son los más cargados porque incluyen los dos pasos opcionales de la demo (reporte y restauración, 0:20 cada uno): si a las 3:15 la ficha no terminó, se saltan y quedan en 1:50 y 2:00. M. Figueroa, además de hablar, sostiene el entorno local de respaldo durante la demo.

Los roles del curso (enunciado §8.1) solo están documentados para A. Bustos, líder técnico (ADR-001). El rol de cada uno de los otros cinco: **por confirmar**; si se presentan con su rol, hay que acordarlo antes del ensayo. Lo que sí fija el informe son los responsables de la operación durante el piloto (Informe E4 §7.1), que se nombran en la lámina 13.

Regla de las cifras: el informe E4 ya se entregó y la comisión lo tiene. Toda cifra, fecha y veredicto que se diga debe coincidir con el informe; el estado de la purga es el del cierre del informe (10-12-2026, 22:20 hora de Chile).

## Qué dice cada uno

### Bloque 1 · Problema y solución · J. San Martín y D. Soto · 1:45

**Lámina 1, portada · J. San Martín (0:15).** "Buenos días. Somos RadarOfertas: Daniel, Joaquín, Alonso, Alan, Cristóbal y Martín. En quince minutos les vamos a contar qué problema atacamos, por qué lo diseñamos así, lo vamos a mostrar funcionando en vivo, y vamos a cerrar con lo que quedó y lo que no."

**Lámina 2, problema · J. San Martín (0:45).** Contar el caso concreto: la farmacia rebaja un producto hasta las 20 h y quien pasa a las 21 h no se entera. La causa es que la rebaja es transitoria y local, y nadie la digitaliza; hoy circula por WhatsApp sin ubicación ni vencimiento. Dar las dos cifras públicas (21,2 % del gasto del hogar en alimentos, INE; $21.699 de diferencia en una canasta, SERNAC, medida en la RM). Cerrar con honestidad: "Lo que no medimos es cuántas rebajas quedan sin publicar en Concepción; eso sigue como hipótesis. Daniel les cuenta cómo se ve eso en la aplicación."

**Lámina 3, solución · D. Soto (0:45).** Los cuatro pasos: fotografía, ubica, un moderador aprueba, y cualquiera la encuentra en el mapa sin crear cuenta. Unir cada paso con el problema: el mapa por cercanía es porque la información no llega a quien está cerca; las 24 h son porque la información queda obsoleta. "El valor para quien compra es ver una rebaja cercana mientras todavía existe. Alonso va a explicar por qué lo construimos así."

### Bloque 2 · Fundamentación del diseño · A. Bustos y C. Figueroa · 3:30

**Lámina 4, restricciones · A. Bustos (0:30).** "Cuatro restricciones mandaron en todas las decisiones: costo cero, la Ley 21.719, publicar con una mano en treinta segundos y el calendario del semestre." Mencionar la banda: esos son los RNF críticos que vuelven en la lámina de calidad.

**Lámina 5, matriz · A. Bustos (0:50).** Las cuatro alternativas son arquitecturas distintas, no lenguajes distintos. Los pesos: costo y fricción 25 % cada uno porque son la restricción dura y la propuesta de valor. ALT-1 gana con 4,35 frente a 4,15 del monolito en Oracle. "El margen es chico, y lo sabemos: si el egress de la base superaba 2,5 GB al mes, ganaba ALT-4. Por eso lo medimos en la prueba de concepto: 0,64 GB."

**Lámina 6, iteración · A. Bustos (0:50).** Disparador: la estimación de cómputo (~111 CU-h al mes) superaba la cuota gratuita de Neon (100) y el servicio se habría caído a fin de mes. Alternativas: seguir en Neon con mitigaciones, pagar Neon, un VPS o Supabase Free. Se eligió Supabase porque era la única a US$ 0 sin recortar horas. Efecto medido en la PoC: egress al 13 % de la cuota y primera respuesta p95 de 2,36 s. "Es la más significativa porque arrastró otras tres decisiones: un respaldo propio, sin caché de borde, y un registro de riesgos nuevo." Si preguntan: el disparador fue una estimación, no una medición fallida, y así está declarado en ADR-001. "Cristóbal sigue con la arquitectura."

**Lámina 7, arquitectura · C. Figueroa (0:40).** Seguir una oferta por los contenedores: la PWA limpia la foto en el teléfono, la API en Vercel no guarda estado y la sesión es un JWT firmado (HS256, 7 días) que viaja en la cabecera Authorization y solo lleva el id de la cuenta, la emisión y el vencimiento; el rol y el estado se leen de la base, así que una suspensión rige al instante. PostGIS responde la consulta por cercanía con índice GiST y la foto vive en R2. Una frase por caja ligada a su RNF. "La posición de quien mira el mapa viaja en el cuerpo de la solicitud y no en la URL, para que no quede en ningún log."

**Lámina 8, intercambios · C. Figueroa (0:40).** Decir cada fila con la forma "sacrificamos X para obtener Y por la restricción Z". Las tres primeras son de E2; la cuarta (T-5) salió del desarrollo: "Sacrificamos la caché de borde para que una oferta aprobada se vea al recargar y una reportada deje de verse de inmediato; el egress medido sin caché, 13 % de la cuota, nos permitía renunciar a ella sin salir de US$ 0." El recorte de los cuatro RF Must no es un intercambio del informe (es el cambio de alcance C-17): se cuenta en la lámina 14. Ceder a la demo: "Ahora lo van a ver funcionando."

### Bloque 3 · Demostración en vivo · 4:00

Guion paso a paso en [`demo.md`](demo.md). Reparto:

| Tramo | Quién maneja | Quién habla | Duración |
|---|---|---|---|
| Mapa sin cuenta, fotografiar, ubicar y publicar (pasos 0–4) | D. Soto, en el teléfono de `publicador` | D. Soto | 1:35 |
| Cola de moderación y aprobación (paso 6) | A. Ibacache, en el computador de `moderador` | A. Ibacache | 0:35 |
| Mapa, ficha y ruta al local (pasos 8–9) | C. Figueroa, en el dispositivo de `explorador` | C. Figueroa | 0:45 |
| *Opcional:* reportar una oferta (paso 10) | C. Figueroa, como `explorador` | C. Figueroa | 0:20 |
| *Opcional:* restaurarla desde la moderación (paso 11) | A. Ibacache, como `moderador` | A. Ibacache | 0:20 |
| Cambios de pantalla y cierre (pasos 5, 7 y 12) | — | C. Figueroa cierra | 0:25 |

Si a las 3:15 la ficha no terminó, los pasos 10 y 11 se saltan. Solo entran si se ensayaron en el entorno principal.

M. Figueroa no expone en la demo: tiene el entorno local levantado con el seed y, si el entorno principal falla, lo anuncia y cambia la pantalla (ver [`demo.md`](demo.md), plan de respaldo).

### Bloque 4 · Calidad, costos y continuidad · A. Ibacache y M. Figueroa · 2:55

**Lámina 10, RNF · A. Ibacache (0:45).** "Para cada requisito crítico tenemos objetivo, método y valor." Leer los veredictos, no la tabla. Cumplen con evidencia: la foto y el GPS (PoC y producción) y el error de Haversine, 0,20 % contra PostGIS. Con matiz: la latencia del mapa, p95 148 ms con 10 usuarios, se midió solo en local; la accesibilidad 1,00 es solo de la portada; el egress observado (0,005 GB) es con uso de prueba. Lo que no cumple, sin rodeos: el segundo release tardó más de 5 min porque Vercel limitó el despliegue, y la purga corrió 4 de las 89 veces programadas al cierre del informe, así que las 25 h no están garantizadas.

**Lámina 11, pruebas y validación · A. Ibacache (0:40).** Commit `691aa32` (09-12-2026): 299 pruebas de la API y 262 de la PWA, todas aprobadas. Cobertura de la API: 96 %, con las pruebas de integración contra PostGIS. PWA: los módulos de lógica con pruebas están entre 90 y 100 %, pero once no tienen pruebas y el global es 14 %: cumple en parte. Un ejemplo de por qué sirven: el CI detectó un interbloqueo (*deadlock*) entre dos reportes simultáneos de ofertas del mismo autor, y se corrigió en el PR #26. Luego, sin rodeos: "La validación diseñada, con tareas cronometradas y SUS, no la ejecutamos: el tiempo de publicar en treinta segundos sigue sin verificar. Lo que hicimos fue un cuestionario breve con 10 personas que usaron la aplicación: 9 de 10 la encontraron fácil y lo peor evaluado fue encontrar ofertas. Mide percepción, no desempeño." Ceder a Martín.

**Lámina 12, costos · M. Figueroa (0:45).** Estimado: 960 horas valorizadas a $9.230 la hora, con fuente (ingreso del primer año de la carrera, mifuturo.cl), $8.860.800; con los equipos, $9.260.800, que es valorización y no desembolso. Ejecutado: no llevamos registro de horas, decirlo; el único dato son las 60 h entre E2 y E3, frente a 180 planificadas. Infraestructura: US$ 0, sin tarjeta en ningún proveedor, según los paneles del 10-12. Si se supera el egress, Supabase Pro a US$ 25 al mes.

**Lámina 13, continuidad · M. Figueroa (0:45).** Después del semestre: el equipo decidió transferirlo como código abierto comunitario, pero todavía no hay quien lo reciba; si nadie lo asume, se cierra y se borran los datos. Durante el piloto, cada tarea de operación tiene responsable (nombrarlos). Las versiones se publican con un pull request de `main` a `production` (ADR-009, aceptado). La deuda de prioridad alta, en orden: que la purga corra con regularidad, restaurar una copia real del respaldo, completar la política de privacidad y los términos, y recorrer en producción reportes, límite y suspensión. Sigue con la lámina 14, sin cambiar de expositor.

### Bloque 5 · Cierre profesional · M. Figueroa y J. San Martín · 1:35

**Lámina 14, estado de los entregables · M. Figueroa (0:50).** Los doce RF Must están en producción desde el primer release, el 09-12 (PR #35), tarde respecto de la semana 13: para tener el flujo principal en E3 se postergaron cuatro (reportes, purga, límite y suspensión). Los Should, la baja, Mis publicaciones y el rediseño llegaron con el segundo (#45), y la política de privacidad con el tercero (#50). Decir cada "no": la purga y el respaldo corren con ejecuciones irregulares y no se ha restaurado una copia; la validación diseñada no se hizo; la política tiene nueve datos por completar y los términos no tienen texto. Si sobra tiempo, nombrar un defecto conocido (fotos pendientes accesibles por su dirección hasta la purga). Ceder a Joaquín para el cierre.

**Lámina 15, lecciones · J. San Martín (0:45).** El acierto (medir antes de decidir), el error (construir tarde y postergar la validación) y la responsabilidad: "Basta para una demostración, no para un piloto con personas reales, mientras la purga no sea regular, el respaldo no se haya restaurado y la política esté incompleta." Lo que haríamos distinto: desplegar un esqueleto apenas cerró E2, ordenar el trabajo por las restricciones no negociables y exigir la revisión de otro integrante. Cerrar con la frase de la lámina y "¿Preguntas?".

## Ensayo

Convoca y cronometra el ensayo el encargado de la presentación (J. San Martín); cada pasada se anota abajo.

| Qué | Cómo | Estado |
|---|---|---|
| Ensayo completo cronometrado, con la demo en producción | Dos pasadas; anotar el tiempo de cada bloque aquí abajo | Por hacer |
| Ensayo del cambio al entorno local en medio de la demo | Cortar el wifi del teléfono a mitad de la demo y pasar al local | Por hacer |
| Ronda de preguntas cruzadas con [`preguntas.md`](preguntas.md) | Cada integrante responde preguntas de un componente que no hizo | Por hacer |

| Pasada | Bloque 1 | Bloque 2 | Bloque 3 | Bloque 4 | Bloque 5 | Total |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
