# Preguntas probables de la comisión (E5)

Diez minutos de preguntas, y **cualquier integrante puede ser consultado sobre cualquier componente** (enunciado §6, E5). La rúbrica R5-C9 premia que respondan personas distintas según el tema, con evidencia y "reconociendo con honestidad los límites de lo que saben"; castiga que conteste siempre el mismo.

Cómo usar este banco:

- Cada pregunta tiene una respuesta corta (dos o tres frases) y su fuente. Quien responda dice la respuesta con sus palabras y, si la comisión insiste, abre la fuente.
- "Primero" indica quién conoce mejor el tema, no quién debe contestar. En el ensayo, cada uno practica preguntas de componentes que **no** hizo.
- Si no se sabe o no se midió, se dice: "No lo medimos" o "No lo sé; está en tal documento". Nunca se inventa una cifra (AGENTS.md; enunciado §9.2).
- El informe E4 ya se entregó: toda cifra debe coincidir con él, y la fuente principal de cada respuesta es su sección. El estado de la purga y del respaldo es el del cierre del informe (10-12-2026, 22:20 hora de Chile). Producción tiene el código de `main` desde tres releases: PR #35 y #45 (09-12-2026) y #50 (10-12-2026).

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
No se nota con ese volumen, y lo medimos: con 10² ofertas el p95 es 0,19 ms con o sin índice; con 10⁴, el recorrido secuencial sube a 18,1 ms y el índice lo deja en 2,7 ms. Confirma el modelo O(log n + k) frente a O(n). Con el volumen del piloto el índice no es necesario; se mantiene para escalar sin cambiar el código.
*Fuente: Informe E4 §4.1 (tabla de GiST); medición local del 09-12-2026.*

**13. ¿Por qué la posición del usuario va en el cuerpo de la solicitud?** · Primero: C. Figueroa
Para que no quede en los registros de la API ni de Vercel, que guardan la URL. La posición de quien consulta no se persiste.
*Fuente: PRD §13.3 (P-37); AGENTS.md (Ley 21.719).*

**14. ¿Cómo se actualiza el mapa cuando se aprueba una oferta?** · Primero: C. Figueroa
Al volver a la aplicación y con el botón de recarga; las respuestas con ofertas no usan caché de borde, porque una caché de 30 a 60 s rompía los 5 s de RF-3 y el ocultamiento inmediato de RF-9.
*Fuente: ADR-006; PRD §13.3 (P-36).*

**15. ¿Qué pasa si se cae Vercel o Supabase?** · Primero: M. Figueroa
La API no tiene estado y la base es PostgreSQL estándar: con `docker-compose.yml` se levanta en otro proveedor, y la mitigación declarada es migrar en menos de un día, sin medir (no se ha probado en una máquina limpia). ALT-4 sobre Oracle es el plan B. Si producción queda inutilizable tras un release, se vuelve al despliegue anterior con Instant Rollback de Vercel.
*Fuente: Informe E4 §7.1 (incidentes) y §7.4; R-10; RNF-P-1.*

**16. ¿Cuánto tarda la primera respuesta después de un rato sin uso?** · Primero: M. Figueroa
En la PoC, p95 de 2,36 s con 10 muestras (el SRS pide 20). En producción, el 09-12-2026 la primera solicitud a `/health` tardó 2,0 s y la mediana de diez fue 0,449 s, pero es una sola solicitud en frío y sin controlar los 30 min de inactividad: no es concluyente.
*Fuente: Informe E4 §5.3 (RNF-R-4); docs/poc/resultados.md (prueba 3).*

**17. ¿Cómo publican a producción?** · Primero: J. San Martín
Con el repositorio privado, Vercel Hobby solo despliega los commits del dueño de la cuenta. Por eso producción sale de la rama `production` y cada versión es un pull request `main → production` que integra el dueño (ADR-009, aceptado el 10-12-2026). Hubo tres: #35 y #45 el 09-12 y #50 el 10-12. El primero y el tercero tardaron menos de un minuto; el segundo quedó limitado por el cupo diario de Vercel y se relanzó a mano.
*Fuente: ADR-009; Informe E4 §1.3 y §5.3 (RNF-P-3).*

## Datos, seguridad y legal

**18. ¿Qué datos personales guardan?** · Primero: D. Soto
De la cuenta, solo el correo y el hash de la contraseña. No pedimos nombre, RUT, teléfono ni edad, la posición de quien consulta no se guarda y los logs no registran descripción, coordenadas ni id de cuenta.
*Fuente: PRD §11; RNF-S-1; PRD §13.3 (003, D13).*

**19. ¿Cómo guardan las contraseñas?** · Primero: D. Soto
Argon2id con sal propia. E2 decía bcrypt; se cambió porque Argon2id es la primera recomendación vigente de OWASP y no tiene el límite de 72 bytes de bcrypt.
*Fuente: PRD §13.3 (decisiones de la 001); E3 L6.*

**20. Si suspenden una cuenta, ¿el JWT sigue sirviendo?** · Primero: D. Soto
El token dura 7 días y lleva solo el id de la cuenta, la emisión y el vencimiento: no lleva rol ni estado. La API lee la cuenta de la base en cada solicitud protegida, así que el rol y el estado se aplican al instante y una suspensión no espera a que el token venza.
*Fuente: PRD §13.3 (P-10 y decisiones de la 001).*

**21. El token está en el navegador. ¿No es vulnerable a XSS?** · Primero: D. Soto
Sí, es el costo de esa decisión: viaja en la cabecera `Authorization` porque la PWA y la API están en dominios distintos y Safari bloquea las cookies entre ellos. Si quedaran bajo un mismo dominio, conviene pasar a una cookie `HttpOnly`.
*Fuente: PRD §13.3 (decisiones de la 001).*

**22. ¿Cómo garantizan que la foto no lleva la ubicación?** · Primero: J. San Martín
La foto se vuelve a codificar en el navegador, lo que descarta los metadatos, y un detector revisa cada foto procesada antes de entregarla. En la PoC ninguna salida tuvo GPS (exiftool y exifr), y una foto de producción revisada el 17-11-2026 tampoco. El servidor no revisa EXIF: esa limpieza es del cliente.
*Fuente: PRD §13.3 (002, D4; 003, D6); docs/poc/resultados.md; `specs/006-despliegue-ci/quickstart.md` (rama 006-despliegue-produccion).*

**23. ¿Cumplen la Ley 21.719?** · Primero: D. Soto
En minimización sí: correo y hash Argon2id, sin posición guardada, EXIF borrado en el teléfono. Lo que no, y lo declaramos: la política de privacidad se publicó el 10-12-2026 con nueve datos por completar, entre ellos el responsable y el correo de contacto, y los términos no tienen texto, así que aceptar al registrarse no es un consentimiento informado. Tampoco hay correo para los derechos del titular, procedimiento de portabilidad ni plazo para cuentas inactivas, y la purga en 25 h no está garantizada porque corre con huecos. Por eso el sistema no debe abrirse a personas reales todavía.
*Fuente: Informe E4 §6.5 (tabla de datos personales y «Responsabilidad»); D-3, D-18.*

**24. ¿Quién puede ver las fotos de ofertas pendientes o rechazadas?** · Primero: A. Ibacache
Cualquiera que conozca su dirección: se sirven por dirección pública con una clave aleatoria de 128 bits, no adivinable, hasta que la purga las borra. Es un defecto declarado, y cada atraso de la purga alarga ese plazo.
*Fuente: Informe E4 §5.6 (defectos abiertos) y §6.5.*

## Moderación y control comunitario

**25. ¿Quién modera y cuánto se demora una aprobación?** · Primero: A. Ibacache
Moderan integrantes del equipo; el responsable de la cola durante el piloto es C. Figueroa, pero los turnos no tienen calendario y el moderador no recibe aviso cuando llega una oferta. La espera no se midió. Es el riesgo de mayor exposición del registro (R-15, 9).
*Fuente: Informe E4 §7.1 y §6.4 (R-15).*

**26. ¿Qué pasa si dos moderadores aprueban la misma oferta a la vez?** · Primero: A. Ibacache
Gana el primero y el segundo recibe 409; una oferta se revisa una sola vez y una vencida no se revisa.
*Fuente: PRD §13.3 (004, D3 y D4).*

**27. ¿Un moderador puede aprobar su propia oferta?** · Primero: A. Ibacache
Hoy sí, y queda registrado quién la revisó. Es una decisión provisional que el equipo no confirmó; lo declaramos como defecto conocido.
*Fuente: PRD §13.3 (004, D5).*

**28. ¿Qué impide el spam o que alguien publique cien ofertas?** · Primero: A. Ibacache
La 008, en producción desde el release del 09-12-2026: límite de 3 publicaciones en 10 min por cuenta (con 20 envíos simultáneos, 3 aceptados y 17 rechazados con 429, en el CI), reportes que ocultan la oferta (RF-9) y suspensión por un moderador (RF-13). Se recorrió en local el 10-12-2026 con un navegador automatizado; en producción no se ha recorrido (D-4). Sin verificación de correo, una suspensión se puede evadir creando otra cuenta.
*Fuente: Informe E4 §5.3 (RNF-S-2) y §5.5; `docs/e4/mediciones/recorridos-008-010/`; P-31.*

## Calidad, pruebas y validación

**29. ¿Qué cobertura tienen?** · Primero: A. Ibacache
API: 96 % con las pruebas de integración contra PostGIS, 299 pruebas aprobadas (commit `691aa32`, 09-12-2026); ningún módulo bajo 87 %. PWA: 262 pruebas; los módulos de lógica con pruebas están entre 90 y 100 %, pero once módulos no tienen pruebas (dos hooks, tres que dependen del navegador y seis de constantes o tipos) y el global con las pantallas es 14 %. La API cumple la meta de 75 %; la PWA, en parte.
*Fuente: Informe E4 §5.2.*

**30. ¿Por qué no hicieron la validación con usuarios?** · Primero: A. Ibacache
Porque la construcción empezó tarde y la validación se planificó contra el despliegue público; después de E3 el tiempo se fue en los RF Must. Podíamos haberla hecho en local y no lo hicimos. En su lugar aplicamos un cuestionario breve de percepción a 10 personas, que no reemplaza la validación: no hay tiempos, completitud ni SUS, así que RNF-U-2 y RNF-U-4 siguen sin medir.
*Fuente: Informe E4 §5.4 y §8.2.*

**31. ¿Cumplen los 400 ms del mapa?** · Primero: A. Ibacache
En local sí: con k6, 10 usuarios virtuales por 10 min y 150 ofertas sintéticas, el p95 fue 148 ms, sin fallas (624 ms con 50 usuarios). En producción no hicimos carga, porque gasta cuota de egress de Supabase; diez solicitudes secuenciales a `/ofertas/categorias` dieron mediana de 0,478 s, que no reemplaza esa prueba.
*Fuente: Informe E4 §5.3 (RNF-R-1); D-7.*

**32. ¿Qué pruebas corren en el CI?** · Primero: M. Figueroa
Flake8 y Pytest en la API, contra un PostGIS temporal con las migraciones aplicadas; ESLint, verificación de tipos, Vitest y build en la PWA, en cada push a `main` y cada pull request. La protección de `main` no está configurada.
*Fuente: AGENTS.md (integración continua); `.github/workflows/ci.yml`.*

**33. ¿Qué ciencias de la ingeniería aplicaron?** · Primero: C. Figueroa
Geometría esférica (Haversine, validada contra PostGIS) y criptografía aplicada (Argon2id, JWT firmado, ventana deslizante), más la ley de Little para dimensionar.
*Fuente: PRD §9.6; E3 L6.*

**34. ¿Las pruebas encontraron algún defecto real?** · Primero: A. Ibacache
Sí. Dos reportes simultáneos contra ofertas del mismo autor se bloqueaban sobre la fila de su cuenta (`DeadlockDetected`); el CI falló en 2 de 4 corridas, se corrigió en el PR #26 y se verificó con 5 reportes en paralelo. Y el primer respaldo contra R2 falló al borrar las copias antiguas por una opción mal ubicada; el CI no podía verlo porque no llama a la CLI, y se corrigió en `499011c`.
*Fuente: Informe E4 §5.6 (defectos corregidos).*

## Costos, operación y continuidad

**35. ¿Cuánto costó el proyecto?** · Primero: M. Figueroa
Estimado: 960 horas valorizadas a $9.230 la hora, el ingreso del primer año de la carrera (mifuturo.cl) dividido por la jornada legal: $8.860.800, y $9.260.800 con los equipos. Es valorización, no desembolso. Ejecutado: no llevamos registro de horas por persona; el único dato son 60 h entre E2 y E3, frente a 180 planificadas. Infraestructura: US$ 0, sin tarjeta en ningún proveedor, según los paneles del 10-12-2026.
*Fuente: Informe E4 §6.1.*

**36. ¿Cuándo dejaría de ser gratis?** · Primero: M. Figueroa
Si el egress de Supabase pasa de 5 GB al mes (al 10-12-2026 llevaba 0,005 GB del ciclo, con uso de prueba; la PoC proyectó 0,64 GB para el piloto), si la base pasa de 500 MB o si se necesitan respaldos administrados: el escenario de pago es Supabase Pro, US$ 25 al mes. Vercel Hobby además es solo para uso no comercial.
*Fuente: Informe E4 §6.2 (tabla de cuotas); `docs/e4/mediciones/egress-supabase/`.*

**37. ¿Qué evita que Supabase pause el proyecto?** · Primero: M. Figueroa
La purga toca la base cada 30 min y el respaldo cada hora, si GitHub los ejecuta a tiempo. Al cierre del informe no fue así: 4 de 89 ejecuciones programadas, con un hueco de casi 17 h, así que esta protección de R-13 depende de resolver D-18. Supabase pausa tras 7 días de baja actividad; si ocurre, se reactiva desde el panel.
*Fuente: Informe E4 §1.3, §6.2 y §7.1 (incidentes).*

**38. ¿La purga cada 30 min cabe en los minutos gratis de GitHub Actions?** · Primero: M. Figueroa
Cabe: un solo job cada 30 min usa unos 1.440 min al mes (1.488 en un mes de 31 días). Con el plan Free (2.000 min) quedaría un margen de 12 a 15 % tras el CI; la cuenta dueña tiene el plan Pro de GitHub Education (3.000 min), y usa la mitad. El problema real no es la cuota, sino que GitHub atrasa o se salta los `schedule` (D-18).
*Fuente: Informe E4 §6.2 (memoria de cálculo de la cuota de Actions).*

**39. ¿Quién mantiene el sistema después del semestre?** · Primero: M. Figueroa
El equipo decidió el 10-12-2026 transferirlo como proyecto de código abierto comunitario, como proponía el SRS, pero todavía no hay persona u organización que lo reciba. Si nadie lo asume, se da de baja y se borran la base y los dos buckets. Durante el piloto cada tarea de operación tiene responsable: moderación C. Figueroa, cuotas A. Bustos, disponibilidad J. San Martín, purga, respaldo y migraciones M. Figueroa, y solicitudes de titulares A. Ibacache.
*Fuente: Informe E4 §7.1 y §7.4.*

## Alcance y proceso

**40. ¿Por qué quedaron fuera cuatro RF Must?** · Primero: D. Soto
El 12-11-2026, sin código y con cinco días para E3, adoptamos una línea de corte: primero el flujo publicar, aprobar y ver, que es el valor del producto. Lo demás quedó comprometido para después de E3 y no alcanzó; lo especificamos (008 y 009), lo registramos como cambio respecto de E1 (C-17) y llegó a `main` y a producción el 09-12-2026 (PR #26, #28 y #35).
*Fuente: PRD §14.1, §14.2, §14.4 y §15 (C-15, C-17).*

**41. ¿Qué nunca estuvieron dispuestos a recortar?** · Primero: D. Soto
El borrado de EXIF, la compresión de la foto y la aprobación previa: son las protecciones de datos de terceros.
*Fuente: E3 L11; PRD §14.2.*

**42. ¿Qué harían distinto?** · Primero: cualquiera
Desplegar un esqueleto vacío la semana siguiente a E2, ordenar el backlog por las restricciones no negociables (la ficha se hizo antes que la purga), validar contra el entorno local sin esperar producción, cargar datos de prueba desde el principio y exigir la revisión de otro integrante antes de integrar.
*Fuente: Informe E4 §8.4.*

**43. ¿Cómo se repartió el trabajo?** · Primero: cada uno lo suyo
Por especificación, con un responsable cada una en la línea de corte (001 D. Soto, 002 J. San Martín, 003 A. Bustos, 004 A. Ibacache, 005 C. Figueroa, 006 M. Figueroa). Después, el trabajo se concentró: de los 50 pull requests integrados al cierre, 34 se integraron desde el 08-12, la mayoría de una sola persona, y solo 2 tienen una revisión registrada. Lo declaramos como un error del proceso.
*Fuente: Informe E4 §8.2 («El trabajo se concentró en pocas personas y en pocos días»).*

**44. ¿Usaron inteligencia artificial?** · Primero: D. Soto
Sí, Claude Code con Spec Kit, para código, pruebas, especificaciones y documentación: 91 commits declaran co-autoría de Claude. Se comprobó con el CI, las pruebas y la revisión de quien lo pedía; la revisión cruzada fue escasa, y el riesgo es integrar código que nadie más del equipo entiende.
*Fuente: Informe E4, Anexo I y §8.3.*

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
Sí: es instalable en producción desde el primer release (PR #35), con manifiesto, íconos y service worker; la instalación solo se verificó en Chrome de escritorio, no en Android ni iPhone (D-8). Sin conexión abre solo la aplicación: no guarda ofertas, fotos ni el mapa, a propósito, para que lo reportado se oculte de inmediato (ADR-006).
*Fuente: Informe E4 §5.6 (defectos corregidos) y §7.2 (D-8); `apps/web/src/pwa/opciones.ts`.*

**50. ¿Qué tan rápido carga en un teléfono?** · Primero: C. Figueroa
Lighthouse móvil dio Performance 0,78 y 0,90 en dos corridas seguidas, con LCP de 4,8 y 3,4 s: la varianza es alta. El PRD no fija meta de LCP; accesibilidad dio 1,00 en la portada.
*Fuente: docs/e5/mediciones-2026-12-09.md, §4.*

**51. ¿Desde cuándo corren las 24 h?** · Primero: A. Bustos
Desde la creación, no desde la aprobación: si el moderador tarda 3 h, la oferta queda visible 21 h.
*Fuente: PRD §13.3 (P-2); RB-1.*

## Sobre el cierre (informe E4)

**52. ¿Qué dice el cuestionario de 10 personas? ¿Cómo saben que usaron la aplicación?** · Primero: C. Figueroa
Cinco afirmaciones de 1 a 5: 9 de 10 la encontraron fácil de navegar, clara y se sentirían cómodas usándola; ninguna dijo necesitar ayuda; encontrar ofertas fue lo peor evaluado (3 de 10 declararon dificultad). Durante el cuestionario se crearon 6 cuentas ajenas al equipo y se publicaron 5 ofertas desde 5 cuentas, pero no se pueden asociar a las respuestas, porque ver el mapa no exige cuenta. Es percepción con muestreo por conveniencia y sin observación: exploratorio, no reemplaza la validación.
*Fuente: Informe E4 §5.4; `docs/e4/mediciones/usabilidad/`.*

**53. ¿Por qué la purga programada corre con huecos?** · Primero: M. Figueroa
No lo sabemos todavía: está como deuda de prioridad alta (D-18). Desde que el workflow llegó a `main`, GitHub ejecutó 4 de las 89 corridas programadas esperadas hasta el cierre del informe, con huecos de casi 14, 13 y 17 h; las ejecuciones manuales sí funcionan, la última el 11-12-2026. El cron diario de Vercel acota el peor caso a unas 48 h, pero no garantiza las 25 h.
*Fuente: Informe E4 §1.3 y §7.2 (D-18); `specs/009-purga-respaldo/quickstart.md`, registro.*

**54. ¿Hicieron un análisis de seguridad del código?** · Primero: D. Soto
Semgrep con cinco conjuntos de reglas sobre 200 archivos, el 09-12-2026: 0 hallazgos en el código y 2 altos en los Dockerfile, que corren como root. Por eso RNF-S-5 no cumple (fuera de producción, porque Vercel no usa esas imágenes). Semgrep no corre en cada PR y OWASP ZAP no se corrió.
*Fuente: Informe E4 §5.3 (RNF-S-5); D-20.*

**55. ¿Los botones tienen el tamaño mínimo para el dedo?** · Primero: C. Figueroa
Medimos los controles de 10 pantallas sin sesión, emulando un teléfono: 142 de 169 miden al menos 48 × 48 px. Fallan «Ingresar» (114 × 40), el zoom del mapa (44 × 44) y la casilla del registro (24 × 24). No se midieron las pantallas con sesión ni en un teléfono real.
*Fuente: Informe E4 §5.3 (RNF-U-3); `docs/e4/mediciones/rnf-u-3/`.*

**56. La política de privacidad está publicada. ¿Por qué dicen que no cumple?** · Primero: A. Ibacache
Porque muestra nueve marcadores «Por confirmar», entre ellos el responsable, el correo de contacto y la edad mínima, y los términos siguen diciendo «Texto por redactar». El registro exige aceptarlos, y aceptar textos incompletos no es un consentimiento informado. Completarlos es la deuda D-3.
*Fuente: Informe E4 §1.3 y §6.5.*
