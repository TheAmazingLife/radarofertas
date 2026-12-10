# Preguntas probables de la comisión (E5)

Diez minutos de preguntas, y **cualquier integrante puede ser consultado sobre cualquier componente** (enunciado §6, E5). La rúbrica R5-C9 premia que respondan personas distintas según el tema, con evidencia y "reconociendo con honestidad los límites de lo que saben"; castiga que conteste siempre el mismo.

Cómo usar este banco:

- Cada pregunta tiene una respuesta corta (dos o tres frases) y su fuente. Quien responda dice la respuesta con sus palabras y, si la comisión insiste, abre la fuente.
- "Primero" indica quién conoce mejor el tema, no quién debe contestar. En el ensayo, cada uno practica preguntas de componentes que **no** hizo.
- Si no se sabe o no se midió, se dice: "No lo medimos" o "No lo sé; está en tal documento". Nunca se inventa una cifra (AGENTS.md; enunciado §9.2).
- Las respuestas marcadas **Por confirmar** se completan cuando el equipo tenga el dato (plan de Actions, horas, facturación, responsable). El primer release a producción se hizo el 09-12-2026 (PR #35). El segundo (PR #45), con las 010 a 012 y el rediseño, también se hizo el 09-12-2026; se probó en producción solo sin sesión.

## Problema y valor

**1. ¿Cómo saben que el problema existe en Concepción?** · Primero: D. Soto
Con fuentes públicas sabemos que la alimentación pesa en el gasto del hogar (21,2 %, INE) y que los precios varían según el lugar ($21.699 en una canasta, SERNAC, medido en la RM). La encuesta y la observación de 15 locales que comprometía el SRS no tienen resultados documentados, así que la frecuencia de rebajas no publicadas en Concepción sigue como hipótesis. Es la observación C1 de E1 que no cerramos.
*Fuente: PRD §1.3 (EV-1 a EV-4), §1.4 y §16.1; P-18.*

**2. ¿Cuánto ahorra un usuario?** · Primero: D. Soto
El SRS estima unos $9.200 al mes por hogar, pero con dos supuestos sin medir: que el 10 % del gasto en alimentos se compre con rebaja y que el descuento medio sea 30 %. No lo presentamos como resultado.
*Fuente: SRS §7.4; PRD §1.4.*

**3. ¿Por qué un moderador si es una aplicación comunitaria?** · Primero: A. Ibacache
Porque las fotos pueden traer rostros o patentes de terceros y el spam llegaría directo al mapa. Sacrificamos inmediatez (la oferta aparece al aprobarse) por la restricción legal; el riesgo que deja es la demora en la aprobación (R-15).
*Fuente: PRD §12.1 (T3), §15 (C-8); E2 L11.*

## Alternativas, matriz e iteraciones

**4. El margen entre ALT-1 y ALT-4 es de 0,2. ¿No es una decisión débil?** · Primero: A. Bustos
Es estrecho y lo declaramos: con ±10 puntos en cada peso ALT-1 gana los 12 casos, pero mover un punto el costo o la fricción de ALT-1 o ALT-4 cambia la ganadora. Por eso la decisión quedó condicionada a una medición, el egress de la base: si pasaba 2,5 GB/mes ganaba ALT-4. La PoC midió 0,64 GB/mes.
*Fuente: PRD §9.1; ADR-004; docs/poc/resultados.md.*

**5. ¿Cómo midieron el egress de 0,64 GB/mes?** · Primero: A. Bustos
Es una proyección: el tamaño medio de 5 respuestas reales (12,7 KB con 117 ofertas en 5 km) por 1.500 consultas al día durante 30 días, más los respaldos. No es tráfico real con k6. Si el tráfico del piloto fuera mayor que el dimensionado, el margen cambia (P-6).
*Fuente: docs/poc/resultados.md (prueba 4 y desviaciones); PRD §2.3.*

**6. ¿De dónde salen los pesos de la matriz?** · Primero: A. Bustos
Se argumentaron uno por uno en ADR-002, no por AHP: costo y fricción 25 % por ser la restricción dura y la propuesta de valor; calendario 15 % porque ninguna alternativa era imposible en plazo; rendimiento 10 % porque con 10² ofertas casi todas cumplen.
*Fuente: ADR-002, decisión 5.*

**7. ¿Por qué Supabase y no seguir en Neon?** · Primero: A. Bustos
El cómputo estimado (~111 CU-h/mes) superaba las 100 gratuitas de Neon y el servicio se habría suspendido a fin de mes. Supabase Free no limita horas de cómputo. A cambio, no tiene respaldos ni PITR y pausa el proyecto tras 7 días de baja actividad: por eso el `pg_dump` propio y el job periódico.
*Fuente: ADR-001; PRD §15 (C-1 a C-3).*

**8. El disparador de esa iteración fue una estimación. ¿Cuenta como iteración?** · Primero: A. Bustos
ADR-001 lo declara: no fue una medición fallida, sino un riesgo cuya estimación ya superaba la cuota. Lo que sí está medido es el efecto (egress y primera respuesta en la PoC). Si la comisión prefiere un disparador medido, la iteración de la foto lo tiene: el iPhone 13 Pro entregó un JPEG de 611 KB, se ajustó la calidad y se volvió a medir 298 KB.
*Fuente: ADR-001 (nota para E3); ADR-005; docs/poc/resultados.md.*

**9. ¿Por qué no usaron Supabase Auth y Storage, si ya estaban en Supabase?** · Primero: D. Soto
Supabase se usa solo como base de datos. La autenticación propia mantiene la lógica y la criptografía aplicada (CI-2) en la API, y las fotos van a R2 porque la cuota crítica de Supabase es el egress y R2 no cobra salida.
*Fuente: ADR-001 (decisión); PRD §10.1.*

**10. ¿Por qué una PWA y no una app nativa?** · Primero: J. San Martín
Una sola base de código y cero instalación, por la restricción de calendario. Lo que se sacrificó: notificaciones push y presencia en tiendas. ALT-2 (nativa) sacó 2,95, con fricción 2.
*Fuente: PRD §12.1 (T1); ADR-004.*

## Arquitectura y tecnología

**11. ¿Dónde se calcula la distancia? ¿Usan Haversine o PostGIS?** · Primero: C. Figueroa
Las dos cosas: PostGIS con `geography` e índice GiST selecciona las ofertas dentro del radio; Haversine en el teléfono calcula la distancia que muestra la lista. Validamos Haversine contra `ST_Distance` de PostGIS: error máximo 0,20 %, con meta de 0,5 %.
*Fuente: PRD §13.3 (P-40); E3 L6; `apps/web/src/mapa/haversine.ts`.*

**12. ¿El índice GiST sirve con 150 ofertas?** · Primero: C. Figueroa
Probablemente no se nota con ese volumen; el PRD lo deja como provisional. La medición con 10², 10³ y 10⁴ filas, con y sin índice, está **Por confirmar (medición)**.
*Fuente: PRD §8.3; SRS CI-1.*

**13. ¿Por qué la posición del usuario va en el cuerpo de la solicitud?** · Primero: C. Figueroa
Para que no quede en los registros de la API ni de Vercel, que guardan la URL. La posición de quien consulta no se persiste.
*Fuente: PRD §13.3 (P-37); AGENTS.md (Ley 21.719).*

**14. ¿Cómo se actualiza el mapa cuando se aprueba una oferta?** · Primero: C. Figueroa
Al volver a la aplicación y con el botón de recarga; las respuestas con ofertas no usan caché de borde, porque una caché de 30 a 60 s rompía los 5 s de RF-3 y el ocultamiento inmediato de RF-9.
*Fuente: ADR-006; PRD §13.3 (P-36).*

**15. ¿Qué pasa si se cae Vercel o Supabase?** · Primero: M. Figueroa
La API no tiene estado y la base es PostgreSQL estándar: con Docker Compose se levanta todo en local y la mitigación declarada es migrar en menos de un día (no está medido). ALT-4 sobre Oracle es el plan B.
*Fuente: PRD §12 (R-10); RNF-P-1; `docker-compose.yml`.*

**16. ¿Cuánto tarda la primera respuesta después de un rato sin uso?** · Primero: M. Figueroa
En la PoC, p95 de 2,36 s con 10 muestras (el SRS pide 20). En producción, el 09-12-2026 la primera solicitud a `/health` tardó 2,0 s y la mediana de diez fue 0,449 s, pero es una sola solicitud en frío y sin controlar los 30 min de inactividad: no es concluyente.
*Fuente: docs/poc/resultados.md (prueba 3); docs/e5/mediciones-2026-12-09.md, §4.*

**17. ¿Cómo publican a producción?** · Primero: J. San Martín
Con el repositorio privado, Vercel Hobby solo despliega commits del dueño de la cuenta. Por eso producción sale de la rama `production` y cada versión es un pull request `main → production` que integra el dueño. Está como propuesta en ADR-009 (PR #24), y el primer release fue el PR #35, el 09-12-2026.
*Fuente: ADR-009; `specs/006-despliegue-ci/research.md`, D13; `specs/006-despliegue-ci/quickstart.md`, registro.*

## Datos, seguridad y legal

**18. ¿Qué datos personales guardan?** · Primero: D. Soto
De la cuenta, solo el correo y el hash de la contraseña. No pedimos nombre, RUT, teléfono ni edad, la posición de quien consulta no se guarda y los logs no registran descripción, coordenadas ni id de cuenta.
*Fuente: PRD §11; RNF-S-1; PRD §13.3 (003, D13).*

**19. ¿Cómo guardan las contraseñas?** · Primero: D. Soto
Argon2id con sal propia. E2 decía bcrypt; se cambió porque Argon2id es la primera recomendación vigente de OWASP y no tiene el límite de 72 bytes de bcrypt.
*Fuente: PRD §13.3 (decisiones de la 001); E3 L6.*

**20. Si suspenden una cuenta, ¿el JWT sigue sirviendo?** · Primero: D. Soto
El token dura 7 días, pero la API lee la cuenta de la base en cada solicitud protegida, así que el rol y el estado se aplican al instante.
*Fuente: PRD §13.3 (P-10 y decisiones de la 001).*

**21. El token está en el navegador. ¿No es vulnerable a XSS?** · Primero: D. Soto
Sí, es el costo de esa decisión: viaja en la cabecera `Authorization` porque la PWA y la API están en dominios distintos y Safari bloquea las cookies entre ellos. Si quedaran bajo un mismo dominio, conviene pasar a una cookie `HttpOnly`.
*Fuente: PRD §13.3 (decisiones de la 001).*

**22. ¿Cómo garantizan que la foto no lleva la ubicación?** · Primero: J. San Martín
La foto se vuelve a codificar en el navegador, lo que descarta los metadatos, y un detector revisa cada foto procesada antes de entregarla. En la PoC ninguna salida tuvo GPS (exiftool y exifr), y una foto de producción revisada el 17-11-2026 tampoco. El servidor no revisa EXIF: esa limpieza es del cliente.
*Fuente: PRD §13.3 (002, D4; 003, D6); docs/poc/resultados.md; `specs/006-despliegue-ci/quickstart.md` (rama 006-despliegue-produccion).*

**23. ¿Cumplen la Ley 21.719?** · Primero: D. Soto
En minimización sí: correo y hash, sin posición persistida, EXIF borrado. Lo que falta, y lo declaramos: la política de privacidad no tiene texto, no está definida la portabilidad (P-27) ni el plazo para cuentas inactivas (P-43), falta confirmar el DPA de Supabase en São Paulo (P-8) y el respaldo, que guarda correos y hashes por 7 días, corre desde el 10-12-2026 con su bucket privado. La purga sí: corre desde el release del 09-12-2026 y la primera ejecución borró 7 ofertas vencidas y sus 7 fotos.
*Fuente: PRD §11, §14.4 y §16.1.*

**24. ¿Quién puede ver las fotos de ofertas pendientes o rechazadas?** · Primero: A. Ibacache
Cualquiera que conozca su dirección: se sirven por dirección pública con una clave aleatoria de 128 bits, no adivinable. Es un riesgo abierto que la purga, en producción desde el 09-12-2026, acota a unas 24 h.
*Fuente: PRD §13.3 (P-9; 003, D5; 004, D7).*

## Moderación y control comunitario

**25. ¿Quién modera y cuánto se demora una aprobación?** · Primero: A. Ibacache
Moderan integrantes del equipo por turnos, pero el calendario de turnos no se definió y no hay aviso al moderador cuando llega una oferta. La espera no se midió. Es el riesgo de mayor exposición (R-15, 9).
*Fuente: PRD §12 (R-15); §13.3 (P-1); §13.2 (P-32).*

**26. ¿Qué pasa si dos moderadores aprueban la misma oferta a la vez?** · Primero: A. Ibacache
Gana el primero y el segundo recibe 409; una oferta se revisa una sola vez y una vencida no se revisa.
*Fuente: PRD §13.3 (004, D3 y D4).*

**27. ¿Un moderador puede aprobar su propia oferta?** · Primero: A. Ibacache
Hoy sí, y queda registrado quién la revisó. Es una decisión provisional que el equipo no confirmó; lo declaramos como defecto conocido.
*Fuente: PRD §13.3 (004, D5).*

**28. ¿Qué impide el spam o que alguien publique cien ofertas?** · Primero: A. Ibacache
La 008, en producción desde el release del 09-12-2026: límite de 3 publicaciones en 10 min por cuenta (RF-11, la cuarta recibe 429), reportes que ocultan la oferta (RF-9) y suspensión de cuentas por un moderador (RF-13). No se ha recorrido en un navegador (T018). Sin verificación de correo, una suspensión se puede evadir creando otra cuenta (P-31).
*Fuente: PRD §14.4; `specs/008-reportes-control-cuenta/spec.md`; P-31.*

## Calidad, pruebas y validación

**29. ¿Qué cobertura tienen?** · Primero: A. Ibacache
API: 96 % en el CI de la 009 (09-12-2026), con 235 pruebas y ninguna omitida, incluidas las de integración contra PostGIS. PWA: los módulos de lógica están entre 96 y 100 %, sobre la meta de 75 %; el total global es 22,3 % porque las pantallas `.tsx` no tienen pruebas, y la meta habla de "lógica de negocio y cálculos". El CI corre 156 pruebas de la PWA.
*Fuente: CI de la 009, corrida 48232766195; docs/e5/mediciones-2026-12-09.md, §2; RNF-M-1.*

**30. ¿Por qué no hicieron la validación con usuarios?** · Primero: A. Ibacache
Porque la construcción empezó tarde y se priorizó tener el flujo principal desplegado; la validación se fue postergando hasta no hacerse. La consecuencia es que no podemos afirmar el tiempo de publicar ni la satisfacción (RNF-U-2 y RNF-U-4 sin verificar). El protocolo está listo: 3 a 5 personas, éxito, tiempo y SUS.
*Fuente: PRD §14.4; SRS Anexo B.2 y B.3; E3 L9.*

**31. ¿Cumplen los 400 ms del mapa?** · Primero: A. Ibacache
No lo medimos: requiere k6 con 10 usuarios y 150 ofertas sintéticas, y no se hizo carga sobre producción. Diez solicitudes secuenciales a `/ofertas/categorias` dieron mediana de 0,478 s desde una red doméstica, pero no reemplazan esa prueba.
*Fuente: docs/e5/mediciones-2026-12-09.md, §4; RNF-R-1.*

**32. ¿Qué pruebas corren en el CI?** · Primero: M. Figueroa
Flake8 y Pytest en la API, contra un PostGIS temporal con las migraciones aplicadas; ESLint, verificación de tipos, Vitest y build en la PWA, en cada push a `main` y cada pull request. La protección de `main` no está configurada.
*Fuente: AGENTS.md (integración continua); `.github/workflows/ci.yml`.*

**33. ¿Qué ciencias de la ingeniería aplicaron?** · Primero: C. Figueroa
Geometría esférica (Haversine, validada contra PostGIS) y criptografía aplicada (Argon2id, JWT firmado, ventana deslizante), más la ley de Little para dimensionar.
*Fuente: PRD §9.6; E3 L6.*

**34. ¿Las pruebas encontraron algún defecto real?** · Primero: A. Ibacache
Sí. En la revisión del PR de la 008, el CI falló con un interbloqueo (`DeadlockDetected`): dos reportes simultáneos contra ofertas del mismo autor se esperaban mutuamente al bloquear la cuenta. Se corrigió antes de integrar y la prueba concurrente quedó en el CI.
*Fuente: `specs/008-reportes-control-cuenta/research.md` (interbloqueo corregido).*

## Costos, operación y continuidad

**35. ¿Cuánto costó el proyecto?** · Primero: M. Figueroa
Estimado: 960 horas y $14.800.000 valorizados, con un valor hora de $15.000 que todavía no tiene fuente (P-7). Ejecutado: horas **Por confirmar (bitácora)**; infraestructura **Por confirmar (paneles de facturación)**, con objetivo US$ 0.
*Fuente: SRS §9.3; PRD §13.1; E3 L10.*

**36. ¿Cuándo dejaría de ser gratis?** · Primero: M. Figueroa
Si el egress de Supabase pasa de 5 GB/mes, la base pasa de 500 MB o se necesitan respaldos administrados: el escenario de pago es Supabase Pro, US$ 25/mes. Vercel Hobby además es solo para uso no comercial.
*Fuente: PRD §10.1 y nota del §15.*

**37. ¿Qué evita que Supabase pause el proyecto?** · Primero: M. Figueroa
El job de la 009 (purga cada 30 min y respaldo horario a R2) mantiene actividad (R-13). La purga corre en producción desde el release del 09-12-2026; su primera ejecución programada está **por confirmar**, y hasta observarla la pausa tras 7 días de baja actividad sigue como riesgo abierto. El respaldo corre desde el 10-12-2026: bucket privado de R2 y retención de 7 días (009 quickstart §6).
*Fuente: PRD §10.1 (R-13); `specs/009-purga-respaldo/spec.md`.*

**38. ¿La purga cada 30 min cabe en los minutos gratis de GitHub Actions?** · Primero: M. Figueroa
Justo. Son unos 1.440 a 1.488 min al mes de los 2.000 del plan Free, y deja unos 500 para el CI; el plan de la cuenta dueña está por confirmar. El otro riesgo es que GitHub atrase un `schedule`: con más de ~30 min de atraso, una oferta puede pasar de las 25 h. El cron diario de Vercel acota el peor caso a ~48 h y una alerta avisa, pero no lo impide.
*Fuente: `specs/009-purga-respaldo/research.md`, D6 y D7.*

**39. ¿Quién mantiene el sistema después del semestre?** · Primero: M. Figueroa
**Por confirmar**: el equipo debe nombrar un responsable antes de la defensa. El SRS supone un mantenedor con unas 2 horas a la semana. El backlog está priorizado por riesgo: la política de privacidad, validar una copia real del respaldo y recorrer con sesión, en producción, lo que trajo el segundo release (las 010 a 012 y el rediseño).
*Fuente: SRS §2.3; PRD §2.1; `specs/README.md`.*

## Alcance y proceso

**40. ¿Por qué quedaron fuera cuatro RF Must?** · Primero: D. Soto
El 12-11-2026, sin código y con cinco días para E3, adoptamos una línea de corte: primero el flujo publicar, aprobar y ver, que es el valor del producto. Lo demás quedó comprometido para después de E3 y no alcanzó; lo especificamos (008 y 009), lo registramos como cambio respecto de E1 (C-17) y llegó a `main` y a producción el 09-12-2026 (PR #26, #28 y #35).
*Fuente: PRD §14.1, §14.2, §14.4 y §15 (C-15, C-17).*

**41. ¿Qué nunca estuvieron dispuestos a recortar?** · Primero: D. Soto
El borrado de EXIF, la compresión de la foto y la aprobación previa: son las protecciones de datos de terceros.
*Fuente: E3 L11; PRD §14.2.*

**42. ¿Qué harían distinto?** · Primero: cualquiera
Empezar a construir apenas cerró E2, fijar la validación con usuarios con fecha en la semana 10 y sembrar datos de prueba desde el principio.
*Fuente: lámina 15; PRD §14.1.*

**43. ¿Cómo se repartió el trabajo?** · Primero: cada uno lo suyo
Por especificación, con un responsable cada una (001 D. Soto, 002 J. San Martín, 003 A. Bustos, 004 A. Ibacache, 005 C. Figueroa, 006 M. Figueroa). El número de pull requests por persona al cierre: **Por confirmar (historial de GitHub)**.
*Fuente: PRD §14.3; E3 L4.*

**44. ¿Usaron inteligencia artificial?** · Primero: D. Soto
Sí; se declara en el informe final, en el anexo de uso de IA generativa, con qué se usó y cómo se revisó.
*Fuente: docs/e4/README.md; enunciado §6, E4 (anexos).*

## Sobre la demo

**45. ¿Esos datos son reales?** · Primero: J. San Martín
No: son ofertas sintéticas con precios inventados. En local salen de `db/seeds/demo.sql`, cargado poco antes porque viven 24 h; en producción se publican por la PWA esa mañana, con carteles impresos por el equipo. El seed nunca se carga en producción.
*Fuente: [demo.md](demo.md), datos sintéticos; `db/seeds/README.md`.*

**46. ¿Por qué la demo no fue en producción?** · Primero: M. Figueroa
(Solo si se hizo en local.) Porque no alcanzamos a ensayar el guion completo en producción, aunque la 008 y la 009 están ahí desde el release del 09-12-2026. Preferimos mostrar en local un recorrido ensayado y decirlo.
*Fuente: [demo.md](demo.md), qué entorno es el principal.*

**47. ¿Qué pasa si el usuario niega el permiso de ubicación?** · Primero: J. San Martín
El mapa se centra en la Plaza de la Independencia y se pide ubicar el pin a mano. Si el GPS no responde en 5 s, se trata igual.
*Fuente: PRD §5.1 (RF-2 EX-1); §13.3 (002).*

**48. ¿Y si publico dos veces por un reintento?** · Primero: A. Bustos
El cliente genera el id de la oferta; repetir con el mismo id devuelve la oferta existente, sin duplicar.
*Fuente: PRD §13.3 (003, D9).*

**49. ¿Se puede instalar como aplicación? ¿Funciona sin conexión?** · Primero: J. San Martín
En `main` sí, desde el #30: manifiesto con íconos y service worker. En producción todavía no: la medición del 09-12-2026, hecha sobre producción, encontró el manifiesto sin íconos y sin service worker. Sin conexión abre solo la aplicación: el service worker guarda el HTML, el JS y los íconos, pero no las ofertas, las fotos ni el mapa, a propósito, para que lo reportado se oculte de inmediato (ADR-006) y no quede la posición en caché. El borrador sin conexión (RF-3 EX-3) ya estaba fuera del MVP.
*Fuente: docs/e5/mediciones-2026-12-09.md, §4; `apps/web/src/pwa/opciones.ts` (PR #30); PRD §14.2.*

**50. ¿Qué tan rápido carga en un teléfono?** · Primero: C. Figueroa
Lighthouse móvil dio Performance 0,78 y 0,90 en dos corridas seguidas, con LCP de 4,8 y 3,4 s: la varianza es alta. El PRD no fija meta de LCP; accesibilidad dio 1,00 en la portada.
*Fuente: docs/e5/mediciones-2026-12-09.md, §4.*

**51. ¿Desde cuándo corren las 24 h?** · Primero: A. Bustos
Desde la creación, no desde la aprobación: si el moderador tarda 3 h, la oferta queda visible 21 h.
*Fuente: PRD §13.3 (P-2); RB-1.*
