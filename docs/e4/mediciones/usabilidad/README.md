# Cuestionario breve de percepción de uso (09 y 10-12-2026)

| Dato | Valor |
|---|---|
| Aplicó | C. Figueroa |
| Periodo | 09-12-2026, 23:29, a 10-12-2026, 19:02 (hora de Chile, GMT-3) |
| Reclutamiento | La aplicación publicada (<https://radarofertas-web.vercel.app>) se compartió por redes sociales; muestreo de conveniencia |
| Participantes | 10, con consentimiento dado por chat privado antes de recibir el enlace; usaron la aplicación en sus teléfonos y probaron el flujo principal (según el equipo) |
| Instrumento | Formulario en línea armado para la ocasión: cinco afirmaciones con escala de 1 (muy en desacuerdo) a 5 (muy de acuerdo) y un comentario opcional |
| Datos | [`respuestas-anonimizadas.csv`](respuestas-anonimizadas.csv): participantes P1 a P10 en orden de respuesta, solo con la fecha |

El formulario original identifica a cada persona por su correo. Ese archivo no se guarda en el repositorio: la anonimización quitó el correo y la hora.

## Uso registrado en producción

El cuestionario no prueba que las personas usaran la aplicación. Para respaldarlo, A. Bustos contó en la base de producción, el 10-12-2026, la actividad durante el cuestionario, sin las cuentas del equipo. La consulta está en [`uso-produccion.sql`](uso-produccion.sql), con los correos del equipo reemplazados por un marcador. El resultado está en [`uso-produccion-2026-12-10.png`](uso-produccion-2026-12-10.png).

| Dato (10-12-2026, 02:29 a 22:02 UTC) | Valor |
|---|---|
| Cuentas nuevas | 6 |
| Ofertas publicadas | 5 |
| Cuentas que publicaron | 5 |

Las publicaciones salen de `evento_emisor`, que se guarda 90 días, y no de `oferta`, que se borra a las 25 h. La consulta devuelve solo totales. Estos datos no se pueden asociar a las respuestas del cuestionario: consultar el mapa no exige cuenta ni deja registro, y no se sabe cuáles de las 10 personas crearon cuenta o publicaron.

## Afirmaciones

| # | Afirmación | Sentido |
|---|---|---|
| p1 | Me resultó fácil navegar por la aplicación y comprender su funcionamiento. | Positiva |
| p2 | Encontré dificultades para localizar las ofertas de mi interés. | Negativa |
| p3 | La información de las ofertas se presenta de forma clara y comprensible. | Positiva |
| p4 | Considero que necesitaría ayuda para utilizar correctamente la aplicación. | Negativa |
| p5 | Me sentiría cómodo utilizando RadarOfertas con frecuencia para encontrar ofertas. | Positiva |

## Resultados

«De acuerdo» es responder 4 o 5. El intervalo es de Wilson al 95 %.

| # | 1 | 2 | 3 | 4 | 5 | Mediana | De acuerdo | IC 95 % |
|---|---|---|---|---|---|---|---|---|
| p1 | 0 | 0 | 1 | 0 | 9 | 5 | 9 de 10 | 60–98 % |
| p2 | 3 | 3 | 1 | 2 | 1 | 2 | 3 de 10 | 11–60 % |
| p3 | 0 | 1 | 0 | 2 | 7 | 5 | 9 de 10 | 60–98 % |
| p4 | 10 | 0 | 0 | 0 | 0 | 1 | 0 de 10 | 0–28 % |
| p5 | 0 | 0 | 1 | 2 | 7 | 5 | 9 de 10 | 60–98 % |

## Límites

- No es la validación de uso del SRS (Anexo B):
  - no hubo tareas ni observador, así que no hay completitud sin ayuda, tiempo para publicar ni puntos de bloqueo (RNF-U-2);
  - las cinco afirmaciones no son el cuestionario SUS, así que no hay puntaje SUS (RNF-U-4).
- El reclutamiento por redes sociales no asegura la condición «sin vínculo con el equipo» del diseño.
- El instrumento no está validado. Los resultados miden percepción, no desempeño, y son exploratorios.
