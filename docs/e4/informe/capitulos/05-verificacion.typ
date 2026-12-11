#import "../e4.typ": *

= Verificación y validación <vyv>

#guia(exige: [Integridad académica (enunciado §9.2): la fabricación de datos de validación o de resultados de medición es falta, no un nivel bajo de desempeño. Todo valor de este capítulo sale de una ejecución con registro adjunto; si no existe, se deja la marca de pendiente y se declara en @limitaciones.])

Este capítulo separa cuatro tipos de evidencia: las pruebas automatizadas del CI; las mediciones del sistema final del 09-12-2026; las de la prueba de concepto (PoC) de octubre de 2026, hechas sobre prototipos y teléfonos reales antes de construir; y los recorridos manuales que define cada especificación. Los resultados de la PoC y el registro de mediciones están en el repositorio (@tab-traspaso). Lo que no se midió se declara como tal.

== Estrategia de pruebas <estrategia-pruebas>

#guia(
  criterio: [C7 · 12 % (KPI 6.1, 6.2, 6.3): «estrategia de pruebas ejecutada con cobertura reportada».],
  exige: [Estrategia y ejecución de pruebas con cobertura reportada (enunciado §6, E4).],
  fuentes: [`apps/api/tests/` (Pytest, con integración contra PostGIS); `apps/web/src/**/*.test.ts` (Vitest); `.github/workflows/ci.yml`; `specs/*/tasks.md`.],
)

La estrategia parte del plan de verificación del SRS (casos TC-01 a TC-19) y de la regla de la constitución: cero errores de lint y pruebas en verde en el CI antes de integrar, con 75 % de cobertura en la lógica de negocio y los cálculos (RNF-M-1). Tiene cinco niveles:

+ *Unitarias.* En la API, lo que no necesita base: Argon2id y JWT (CI-2), tipo de foto y almacenamiento. En la PWA, los módulos de lógica: compresión, detector de GPS en EXIF (TC-01), validación, Haversine contra PostGIS (CI-1) y formatos.
+ *Integración.* Las pruebas de la API que tocan datos corren contra un PostGIS real con las migraciones aplicadas, incluidas pruebas de concurrencia (20 publicaciones simultáneas de TC-08, reportes y advertencias simultáneos) y una de respaldo y restauración.
+ *Recorridos manuales.* Cada especificación define recorridos manuales con su resultado esperado; tienen registro los de la 006 (despliegue), la 007 (ficha) y la 009 (purga y respaldo), y en local los de la 008 y la 010, hechos el 10-12-2026 por un agente de IA (Claude Code), a pedido de A. Bustos, con un navegador automatizado (Chromium con Playwright) que emula un teléfono, contra una base con datos sintéticos (`docs/e4/mediciones/recorridos-008-010/`). El agente escribió el script, lo ejecutó y registró si cada paso cumple.
+ *Mediciones.* Las de la PoC sostienen las decisiones de diseño; las del sistema final están en @medicion-rnf.
+ *Validación con usuarios.* Diseñada, no ejecutada; en su lugar, un cuestionario breve de percepción con 10 personas (@validacion).

En total hay 299 casos en la API, en 15 archivos (227 contra PostGIS), y 262 en la PWA, en 34 archivos; se listan con `pytest --collect-only` y `vitest list`. Eran 56 y 120 en E3.

Tres límites de la estrategia, declarados: no hay pruebas de componentes de interfaz ni de extremo a extremo en el CI, porque exigen un DOM de pruebas que no se agregó; la recodificación de la foto no corre en la prueba automática, porque Vitest no tiene canvas, y se prueba en su lugar el detector de GPS que revisa cada foto procesada; y la protección de `main`, que haría obligatorio el CI antes de integrar, no está configurada.

== Ejecución y cobertura <cobertura>

#guia(
  exige: [Resultados de la suite y cobertura por aplicación, con la fecha y el commit medidos.],
  fuentes: [Log del CI: la cobertura real de la API con integración sale en `gh run view --log` (en local la integración se omite si no hay base de datos). Para la PWA: `npm test -- --coverage`.],
)

#tabla([Resultados de las pruebas automatizadas])[
  #data-table(
    columns: (16%, 14%, 40%, 30%),
    header: ([Aplicación], [Pruebas aprobadas], [Cobertura (meta 75 %, RNF-M-1)], [Ejecución]),
    [API (Pytest)], [299 de 299], [96 % con la base (961 sentencias, 43 sin cubrir); ningún módulo bajo 87 %], [Local con PostGIS, commit `691aa32`; el CI de `7798140` dio también 96 %],
    [PWA (Vitest)], [262 de 262], [Módulos `.ts` con pruebas: 90 a 100 %. Once módulos `.ts` sin pruebas. Global, con los componentes `.tsx`: 14 %], [Local, commit `691aa32`],
  )
] <tab-cobertura>

- *API: cumple.* El módulo más bajo es `routers/moderacion.py`, con 87 %; nueve módulos tienen 100 %.
- *PWA: cumple en parte.* Los módulos de lógica con pruebas superan la meta (`haversine.ts`, `validar.ts`, `comprimir.ts` con 100 %; `exif.ts` con 90,5 %). Los once sin pruebas son dos _hooks_ de React, tres módulos que dependen de API del navegador (entre ellos `procesarFoto.ts`, que encadena la compresión y el borrado de EXIF ya probados por separado) y seis de constantes o tipos. RNF-M-1 no fija qué archivos cuentan como lógica; `procesarFoto.ts` y los dos _hooks_ sí la contienen.

En E3 la cobertura era 67 % en la API, sin las pruebas de integración, y 65 % en la lógica de la PWA.

== Medición de los requisitos no funcionales <medicion-rnf>

#guia(
  criterio: [C7 · 12 %. Destacado: «cada RNF medido con método reproducible y veredicto».],
  exige: [Medición de cada requisito no funcional (enunciado §6, E4). Incluir los que no se cumplieron o no se midieron, con su razón.],
  fuentes: [PRD §6 (objetivos); `docs/poc/resultados.md` y `docs/poc/datos/` (mediciones de la PoC en teléfonos reales); E3, lámina «RNF». Distinguir mediciones de la PoC de mediciones del sistema final.],
)

La tabla distingue el origen de cada valor: «PoC» es una medición de octubre de 2026 sobre el prototipo de la prueba de concepto; «Sistema» es una verificación sobre el código o el despliegue actual. Un veredicto «Cumple (PoC)» dice que la arquitectura elegida puede cumplir, no que el sistema final se midió.

#tabla([Medición de los requisitos no funcionales])[
  #data-table(
    columns: (9%, 15%, 24%, 23%, 13%, 16%),
    header: ([RNF], [Objetivo], [Método reproducible], [Valor medido], [Veredicto], [Evidencia]),
    [RNF-R-1], [p95 ≤ 400 ms, radio 5 km, 10 usuarios], [k6 sobre 150 ofertas sintéticas (TC-13): 10 usuarios virtuales (VU) por 10 min y estrés con 50 VU, contra la API y la base locales], [p95 148 ms con 10 VU y 624 ms con 50 VU, 0 solicitudes fallidas. Producción: 10 solicitudes secuenciales a `/ofertas/categorias`, mediana 0,478 s], [Cumple en local; producción sin medir], [09-12-2026. Sin pausas (≈ 100 solicitudes/s) ni red de producción],
    [RNF-R-2], [Foto ≤ 500 KB], [PoC: peso de la salida por teléfono. Sistema: la API rechaza con 413 lo que supera 500 KB], [Máx. 354 KB (iPhone 13); 298 KB en el 13 Pro tras ajustar la calidad; 29–80 KB en Android], [Cumple (PoC); control en el servidor], [PoC, prueba 1; prueba del 413 en `test_ofertas.py`. Falta la auditoría de 30 cargas],
    [RNF-R-3], [BD ≤ 100 MB], [`pg_database_size()` diario], [PoC: tablas de 72 KB como cota], [Sin medir (sistema)], [PoC, prueba 5],
    [RNF-R-4], [≤ 3 s tras 30 min sin tráfico], [Primeras solicitudes tras 30 min sin tráfico (SRS pide 20)], [PoC: p95 2,36 s, p50 1,83 s (n = 10). Sistema: primera solicitud a `/health`, 2,0 s (n = 1); mediana de 10, 0,449 s], [Cumple (PoC); sistema no concluyente], [PoC, datos crudos. Sistema: sin inactividad controlada],
    [RNF-D-1], [≥ 99 % entre 08:00 y 22:00], [UptimeRobot cada 5 min contra `/health`], [No se midió: el monitor no se configuró], [Sin medir], [—],
    [RNF-D-2], [RPO ≤ 60 min, RTO ≤ 30 min], [`pg_dump` horario a R2 y restauración cronometrada], [CI: la copia trae solo las tres tablas que persisten y se restaura sin ofertas. Producción: sin restaurar una copia real], [Parcial: RTO sin medir y RPO sin garantía], [Registro de la 009; ADR-007. El 1 s del CI no es el RTO],
    [RNF-S-1], [Solo correo y hash; tokens firmados], [Pruebas de integración sobre el esquema y los logs], [Seis columnas, hash `$argon2id$`, logs sin correo ni contraseña], [Cumple (sistema)], [`test_auth.py`],
    [RNF-S-2], [Máx. 3 publicaciones en 10 min], [20 POST concurrentes de una cuenta (TC-08)], [3 respuestas 201 y 17 con HTTP 429, contra PostGIS en el CI], [Cumple (CI); sin probar en producción], [`test_limite.py`],
    [RNF-S-3], [TLS ≥ 1.2 y HSTS; cifrado en reposo], [`openssl s_client` forzando TLS 1.1, 1.2 y 1.3, y `curl -I`, contra la PWA y la API publicadas], [TLS 1.1 rechazado; 1.2 y 1.3 aceptados. HSTS de 2 años con `preload` en ambas; HTTP redirige a HTTPS], [Cumple en tránsito; en reposo, sin verificar], [09-12-2026. No se corrió SSL Labs],
    [RNF-S-4], [0 % de fotos con GPS en EXIF], [PoC: exiftool y exifr sobre la salida. Sistema: detector `tieneGpsExif`], [PoC: 0 fotos con GPS. Producción: la foto revisada el 17-11-2026, sin GPS], [Cumple], [PoC; `exif.test.ts` (TC-01); registro de la 006],
    [RNF-S-5], [Consultas parametrizadas; campos validados; 0 hallazgos altos], [Semgrep o Snyk en cada PR; OWASP ZAP], [Semgrep 1.187.0, cinco conjuntos de reglas, 200 archivos: 0 hallazgos en el código y 2 altos en los Dockerfile, que corren como root], [No cumple (2 altos, fuera de producción)], [09-12-2026. Texto guardado sin interpretar, probado. Semgrep no corre en cada PR; ZAP no se corrió],
    [RNF-S-6], [60 consultas/min por IP sin cuenta], [—], [—], [No construido], [Adoptado en ADR-003],
    [RNF-U-1], [WCAG 2.1 AA en las 4 vistas principales], [Lighthouse CI ≥ 90 y TalkBack en la tarea principal], [Accesibilidad 1,00 en la portada (Lighthouse 13.7.0, móvil)], [Parcial], [09-12-2026. Faltan tres vistas y TalkBack],
    [RNF-U-2], [≥ 80 % sin ayuda; mediana ≤ 30 s], [Validación de uso cronometrada], [—], [Sin medir], [@validacion],
    [RNF-U-3], [Controles ≥ 48 × 48 px], [Tamaño de cada control en producción, sin sesión, con Chromium emulando un teléfono de 390 × 844 (Playwright), en vez de Lighthouse y un teléfono real], [142 de 169 en 10 pantallas. Fallan «Ingresar» (114 × 40), el zoom del mapa (44 × 44) y la casilla del registro (24 × 24); los enlaces del texto los exime WCAG 2.2], [Cumple parcialmente], [10-12-2026 (`docs/e4/mediciones/rnf-u-3/`). Sin pantallas con sesión],
    [RNF-U-4], [SUS ≥ 75], [Cuestionario SUS], [SUS no aplicado; cuestionario propio, no comparable], [Sin medir], [@validacion],
    [RNF-C-1], [Chrome y Safari (2 últimas), Firefox Android], [Playwright en tres motores y teléfonos reales], [PoC: compresión y mapa en Android y iPhone. Sistema: solo Chromium (007)], [Parcial], [PoC; recorrido de la 007],
    [RNF-C-2], [API REST con GeoJSON], [OpenAPI 3.0 validado contra RFC 7946], [Contratos OpenAPI por especificación; respuesta GeoJSON probada], [Parcial], [Sin validación formal contra RFC 7946],
    [RNF-M-1], [Cobertura ≥ 75 %], [Pytest y Vitest con cobertura], [API: 96 % (299 pruebas). PWA: módulos `.ts` con pruebas, 90 a 100 %; 11 sin pruebas], [Cumple en la API; parcial en la PWA], [Local, commit `691aa32` (@tab-cobertura)],
    [RNF-M-2], [0 errores de lint], [Flake8 y ESLint en el CI], [0 errores], [Cumple], [CI del 09-12-2026, commit `7798140`],
    [RNF-M-3], [Una línea JSON por solicitud, sin datos sensibles], [Pruebas sobre la salida del registro], [Sin correo, token, descripción ni coordenadas en los logs], [Cumple en lo probado], [`app/registro.py`; sin validar contra un esquema],
    [RNF-P-1], [Entorno local en ≤ 15 min], [Arranque en una máquina limpia siguiendo el README], [No se probó en una máquina limpia], [Sin medir], [Volumen vacío, 15-11-2026, sin tiempo],
    [RNF-P-2], [Backend ≤ 512 MB de RAM], [`podman stats` cada 5 s en la prueba de carga, con la API limitada a 512 MB], [Máximo 86,5 MB (141 muestras), con 50 VU], [Cumple], [09-12-2026],
    [RNF-P-3], [≤ 5 min desde el merge hasta producción], [Hora del merge del release frente al estado «Deployment has completed» de Vercel en el commit], [Release 1: 33 s (API) y 50 s (PWA). Release 2: relanzado a mano 12 h 37 min después; desde ahí, 21 s y 58 s. Release 3: 23 s (API) y 28 s (PWA)], [Cumple en los releases 1 y 3; no en el 2], [Commits `33d9bfa`, `a67df86` y `cb6c7b4`; 3 de 3 mediciones],
  )
] <tab-medicion-rnf>

Dos mediciones de la PoC (19, 22 y 26-10-2026, en teléfonos reales) no corresponden a una fila de la tabla: la compresión con borrado de EXIF tardó como máximo 860 ms de p95 en el teléfono de gama más baja (umbral 2 s), y 200 marcadores agrupados se movieron a 52 FPS o más (umbral 30). El egress proyectado de Supabase está en @tab-cuotas. La PoC declaró dos desviaciones: 10 muestras de arranque en frío en vez de 20 y un egress proyectado, no medido con tráfico real.

Lighthouse 13.7.0 en modo móvil sobre la portada publicada dio accesibilidad 1,00 y rendimiento entre 0,78 y 0,90 en dos corridas del 09-12-2026. La complejidad de la consulta espacial (CI-1) se midió con y sin índice; sus resultados están en @tab-gist.

== Estudio de validación con usuarios <validacion>

#guia(
  criterio: [C7 · 12 %. Destacado: «validación con usuarios diseñada, ejecutada y analizada con método adecuado». En desarrollo si es «anecdótica».],
  exige: [Diseño, ejecución y análisis del estudio de validación (enunciado §6, E4). Dos instancias (§8.3): validación del concepto y de los requisitos (fase de diseño) y validación de uso con 3 a 5 personas del perfil que ejecutan la tarea principal. Instrumentos y datos en el Anexo D.],
  fuentes: [E3, lámina «Validación» (diseño del estudio); PRD P-18; REF-9 (SUS) y REF-11 (promedio SUS 68, meta de RNF-U-4). *Observación abierta de E1* (PRD §16.1, R1-C1): resultados de la encuesta y de la observación del levantamiento.],
)

*Declaración:* ninguna de las dos instancias de validación diseñadas se ejecutó. En su lugar, el 09 y el 10-12-2026 se aplicó un cuestionario breve de percepción a 10 personas que usaron la aplicación publicada. Este apartado presenta el diseño, lo que se hizo y lo que esos datos pueden y no pueden mostrar.

=== Diseño del estudio

El diseño está en el SRS (Anexo B) y se presentó en E3. Tiene dos instancias:

- *Validación del concepto y de los requisitos* (fase de diseño, planificada para la semana 10). Cinco personas de los perfiles Cazador de ofertas y Ahorrador pragmático, sin vínculo con el equipo. Entrevista semiestructurada de 20 min con recorrido del prototipo y ordenamiento de 8 tarjetas de funciones, para confirmar o refutar tres supuestos: que las rebajas de góndola no se encuentran en línea (EV-3), que 30 s es un tiempo aceptable para publicar y que la priorización MoSCoW es correcta. Registro con notas de dos observadores, sin grabación de rostro. La acompañaban la encuesta (EV-3, n esperado ≥ 40) y la observación de 15 locales del centro (EV-4).
- *Validación de uso* (planificada para la semana 13). Entre 3 y 5 personas del perfil, fuera del equipo, por muestreo de conveniencia en el centro de Concepción y en el campus, con sus propios teléfonos. Tareas: (1) registrarse o iniciar sesión y publicar una oferta; (2) encontrar la oferta más cercana de la categoría «Farmacias» y abrir la ruta. Métricas: completitud sin ayuda (sí o no), tiempo de la tarea 1 con cronómetro, punto de bloqueo y errores de interpretación. Instrumento final: cuestionario SUS de diez afirmaciones @brooke-sus.
- *Criterios de éxito*: ≥ 80 % de completitud sin ayuda y mediana de la tarea 1 ≤ 30 s (RNF-U-2), y SUS promedio ≥ 75 (RNF-U-4), sobre el promedio de referencia de 68 @sauro-lewis-2016.
- *Análisis previsto*: proporciones con intervalo de confianza de Wilson, mediana y rango de los tiempos, y SUS individual y promedio. Con n ≤ 5 los resultados se tratan como evidencia exploratoria, que orienta y no generaliza.
- *Resguardos éticos*: consentimiento informado escrito antes de participar y sin grabación de rostro ni voz.

Hay una ambigüedad del diseño sin resolver: el SRS define la tarea 1 como «registro o login y publicar», mientras la métrica de 30 s del PRD mide solo la publicación.

=== Ejecución

No se ejecutó ninguna de las dos instancias diseñadas, ni la encuesta ni la observación de locales. Las causas registradas son de calendario: el desarrollo empezó una semana antes de E3, la validación se planificó contra el despliegue público y después de E3 el tiempo se fue en completar los RF Must (C-17). Podía haberse hecho contra el entorno local, que existía desde el 15-11-2026 (@proceso). El equipo decidió no ejecutarla antes de E5; queda como deuda (D-6 en @tab-deuda).

*Cuestionario breve de percepción.* Entre el 09-12-2026 a las 23:29 y el 10-12-2026 a las 19:02, C. Figueroa compartió la aplicación publicada por redes sociales y pidió responder un formulario en línea. Respondieron 10 personas, que dieron su consentimiento por chat privado antes de recibir el enlace y usaron la aplicación en sus teléfonos y probaron el flujo principal. El cuestionario se armó para la ocasión: cinco afirmaciones con escala de 1 (muy en desacuerdo) a 5 (muy de acuerdo), tres positivas y dos negativas, y un comentario opcional. Se aparta del diseño en tres puntos: el reclutamiento por redes sociales no asegura personas sin vínculo con el equipo; nadie observó el uso, así que no hay completitud sin ayuda, tiempos ni puntos de bloqueo; y sus cinco afirmaciones no son el SUS, así que no da un puntaje SUS. Las respuestas anonimizadas están en el Anexo D (@tab-respuestas-cuestionario).

=== Resultados y análisis

#tabla([Resultados del cuestionario breve de percepción (n = 10)])[
  #data-table(
    columns: (46%, 18%, 10%, 13%, 13%),
    header: ([Afirmación], [Respuestas en 1 · 2 · 3 · 4 · 5], [Mediana], [De acuerdo (4 o 5)], [IC 95 % (Wilson)]),
    [Me resultó fácil navegar por la aplicación y comprender su funcionamiento], [0 · 0 · 1 · 0 · 9], [5], [9 de 10], [60–98 %],
    [Encontré dificultades para localizar las ofertas de mi interés (negativa)], [3 · 3 · 1 · 2 · 1], [2], [3 de 10], [11–60 %],
    [La información de las ofertas se presenta de forma clara y comprensible], [0 · 1 · 0 · 2 · 7], [5], [9 de 10], [60–98 %],
    [Considero que necesitaría ayuda para utilizar correctamente la aplicación (negativa)], [10 · 0 · 0 · 0 · 0], [1], [0 de 10], [0–28 %],
    [Me sentiría cómodo utilizando RadarOfertas con frecuencia para encontrar ofertas], [0 · 0 · 1 · 2 · 7], [5], [9 de 10], [60–98 %],
  )
] <tab-cuestionario>

La percepción es favorable: 9 de 10 personas encontraron fácil navegar, clara la información y se sentirían cómodas usándola con frecuencia, y ninguna dijo necesitar ayuda. El punto débil es encontrar las ofertas de interés: 3 de 10 declararon dificultad y las respuestas se reparten en toda la escala. Los dos comentarios apuntan a detalles concretos: la lista tardó más de 5 s en cargar, al cancelar una publicación reaparece el borrador anterior, no se puede escribir la ubicación a mano y el precio debería verse al tocar una oferta. Con muestreo por conveniencia, sin observación y con un instrumento no validado, estos resultados son exploratorios: indican percepción, no desempeño.

Lo que sigue sin respaldo: RNF-U-2 y RNF-U-4 (no se sabe si una persona del perfil publica sin ayuda en 30 s ni cuál sería su puntaje SUS); la evidencia primaria del problema (EV-3, EV-4), y los supuestos del dimensionamiento. El riesgo R-3 se materializó en el plazo previsto. Las pruebas y las mediciones verifican que el sistema hace lo que su especificación dice, y el cuestionario sugiere que es fácil de usar; ninguno reemplaza la validación, que pregunta si eso es lo que las personas necesitan.

== Matriz de trazabilidad <trazabilidad>

#guia(
  criterio: [C7 · 12 %: «matriz de trazabilidad requisito ↔ prueba ↔ componente ↔ estado completa».],
  exige: [Matriz de trazabilidad (enunciado §6, E4). Una fila por RF y por RNF; el estado debe coincidir con lo demostrado en E5.],
  fuentes: [@tab-rf, @tab-rnf, @tab-componentes; nombres de las pruebas en `apps/*/tests` y `*.test.ts`.],
)

La matriz cruza cada requisito con su prueba o medición, el componente que lo implementa (@tab-componentes) y su estado al 09-12-2026, en dos tablas: los RF en @tab-trazabilidad y los RNF en @tab-trazabilidad-rnf, cuyo estado es el veredicto de @tab-medicion-rnf. «En producción» incluye lo publicado con el primer release (PR \#35) y con el segundo (PR \#45), ambos del 09-12-2026, y con el tercero (PR \#50, 10-12-2026). Los casos TC-n son los del plan de verificación del SRS.

#tabla([Matriz de trazabilidad de los requisitos funcionales])[
  #data-table(
    columns: (12%, 30%, 25%, 18%, 15%),
    header: ([Requisito], [Prueba o medición], [Componente], [Resultado], [Estado]),
    [RF-1], [TC-01: `comprimir`, `dimensiones` y `exif.test.ts`; `test_fotos.py`; PoC, prueba 1], [PWA `captura/`; API `fotos.py`], [CI en verde; PoC sin GPS y ≤ 500 KB], [En producción],
    [RF-2], [TC-03: `estadoUbicacion.test.ts`], [PWA `captura/`], [CI en verde; recorrido manual sin registro], [En producción],
    [RF-3], [TC-02: `test_ofertas.py`; `validar.test.ts`, `publicar/api.test.ts`], [PWA `publicar/`; API `ofertas.py`], [CI en verde], [En producción],
    [RF-4], [TC-04: `test_consultas.py`; `mapa/api.test.ts`; PoC, prueba 2], [PWA `mapa/`; API `consultas.py`], [CI en verde; PoC ≥ 30 FPS], [En producción],
    [RF-5], [TC-04 y CI-1: `haversine.test.ts` contra PostGIS; `test_consultas.py`], [PWA `mapa/`; API `consultas.py`], [Error máx. 0,20 % (meta 0,5 %)], [En producción],
    [RF-6], [TC-04: `mapa/filtros.test.ts`], [PWA `mapa/filtros.ts`], [CI en verde; el _hook_ sin prueba], [En producción (PR \#45)],
    [RF-7], [TC-11: `test_consultas.py`; `ficha/*.test.ts`; recorrido], [PWA `ficha/`; API `consultas.py`], [CI en verde; 9 de 10 escenarios del recorrido], [En producción],
    [RF-8], [TC-06: `test_confirmaciones.py`; `ficha/confirmaciones.test.ts`], [PWA `ficha/`; API `confirmaciones.py`], [CI en verde; recorrido en local, 5 de 5 pasos], [En producción (PR \#45)],
    [RF-9], [TC-07: `test_reportes.py`; `ficha/reportes.test.ts`], [PWA `ficha/`, `moderacion/`; API `reportes.py`], [CI en verde, con reportes concurrentes; recorrido en local], [En producción; recorrido solo en local],
    [RF-10], [TC-05: `test_purga.py`; exclusión de vencidas en `test_consultas.py`], [API `purga.py`; workflow `purga-respaldo.yml`], [CI en verde; cinco ejecuciones manuales y ejecuciones programadas irregulares en producción], [En producción; 25 h sin garantía],
    [RF-11], [TC-08: `test_limite.py`], [API `control_cuenta.py`, `ofertas.py`], [20 concurrentes → 3 aceptadas y 17 con 429; recorrido en local], [En producción; recorrido solo en local],
    [RF-12], [TC-12: `mapa/filtros.test.ts`], [PWA `mapa/filtros.ts`], [CI en verde], [En producción (PR \#45)],
    [RF-13], [TC-10: `test_advertencias.py`; `publicar/aviso.test.ts`], [API `control_cuenta.py`, `identidad.py`], [CI en verde, con advertencias concurrentes; recorrido en local], [En producción; recorrido solo en local],
    [RF-14], [TC-09: `test_auth.py`, `test_identidad.py`, `test_seguridad.py`; `sesion/*.test.ts`], [PWA `sesion/`; API `auth.py`, `seguridad.py`], [CI en verde; 401 sin sesión en producción], [En producción],
    [RF-15], [`test_moderacion.py`; `moderacion/*.test.ts`], [PWA `moderacion/`; API `moderacion.py`], [CI en verde], [En producción],
  )
] <tab-trazabilidad>

#tabla([Matriz de trazabilidad de los requisitos no funcionales (valores en @tab-medicion-rnf)])[
  #data-table(
    columns: (12%, 36%, 30%, 22%),
    header: ([Requisito], [Prueba o medición], [Componente], [Estado]),
    [RNF-R-1], [TC-13 (k6)], [API, BD], [Cumple en local; producción sin medir],
    [RNF-R-2], [PoC, prueba 1; 413 en `test_ofertas.py`], [PWA `src/captura/`; API], [Cumple (PoC)],
    [RNF-R-3], [`pg_database_size()`], [BD], [Sin medir],
    [RNF-R-4], [TC-13; PoC, prueba 3], [API, BD], [Cumple (PoC); sistema no concluyente],
    [RNF-D-1], [TC-15 (UptimeRobot)], [API `/health`], [Sin medir],
    [RNF-D-2], [TC-15 (restauración): paso «Respaldo y restauración» del CI], [`db/respaldo/respaldar.sh`, `restaurar.sh`; `.github/workflows/purga-respaldo.yml`], [Parcial],
    [RNF-S-1], [TC-09; `test_auth.py`], [API, BD], [Cumple],
    [RNF-S-2], [TC-08: `test_limite.py`], [API `app/control_cuenta.py`, `app/routers/ofertas.py`], [Cumple (CI)],
    [RNF-S-3], [TC-16 (`openssl s_client` y cabeceras)], [Vercel, Supabase, R2], [Cumple en tránsito],
    [RNF-S-4], [TC-01; PoC; registro de despliegue de la 006], [PWA `src/captura/`], [Cumple],
    [RNF-S-5], [TC-16 (Semgrep; ZAP sin correr)], [API], [No cumple],
    [RNF-S-6], [—], [—], [No construido],
    [RNF-U-1], [TC-14 (Lighthouse)], [PWA], [Parcial],
    [RNF-U-2], [TC-19 (validación de uso)], [PWA], [Sin medir],
    [RNF-U-3], [TC-14], [PWA], [Parcial],
    [RNF-U-4], [TC-19 (SUS)], [PWA], [Sin medir],
    [RNF-C-1], [TC-17 (Playwright)], [PWA], [Parcial],
    [RNF-C-2], [TC-17 (OpenAPI, GeoJSON)], [API], [Parcial],
    [RNF-M-1], [TC-18 (cobertura)], [API, PWA], [Cumple en la API; parcial en la PWA],
    [RNF-M-2], [TC-18 (lint en el CI)], [API, PWA], [Cumple],
    [RNF-M-3], [TC-18; pruebas de logs], [API `app/registro.py`], [Cumple en lo probado],
    [RNF-P-1], [TC-18 (máquina limpia)], [`docker-compose.yml`], [Sin medir],
    [RNF-P-2], [TC-18 (`podman stats`)], [API], [Cumple en local],
    [RNF-P-3], [TC-18 (duración del despliegue)], [CI, Vercel], [Cumple en los releases 1 y 3; no en el 2],
  )
] <tab-trazabilidad-rnf>

Al 09-12-2026 los 12 RF Must están construidos en `main` y sus pruebas pasan en el CI; su estado de despliegue está en @tab-alcance. De los 24 RNF, según los veredictos de @tab-medicion-rnf: ocho cumplen en el sistema, aunque algunos solo en local o en el CI (RNF-R-1, RNF-S-1, RNF-S-2, RNF-S-3, RNF-S-4, RNF-M-2, RNF-M-3 y RNF-P-2); dos se apoyan en la PoC (RNF-R-2, que además tiene el control de 500 KB en el servidor, y RNF-R-4); cinco son parciales (RNF-D-2, RNF-U-1, RNF-C-1, RNF-C-2 y RNF-M-1, este último por la PWA); uno no cumple (RNF-S-5, por dos hallazgos altos en los Dockerfile); uno no está construido (RNF-S-6) y siete están sin medir.

== Defectos conocidos y limitaciones <limitaciones>

#guia(
  criterio: [C7 · 12 %: «declara defectos conocidos y limitaciones con honestidad, y usa juicio de ingeniería para concluir».],
  exige: [Defectos y limitaciones declarados (enunciado §6, E4), sin eufemismos (R5-C7 pide lo mismo en la defensa).],
  fuentes: [PRD §15, C-15 (purga y respaldo), §13.2 (preguntas abiertas); issues abiertos del repositorio; resultados de @medicion-rnf que no se cumplieron.],
)

El repositorio no tiene issues abiertos. Lo que falta hacer para resolverlos está priorizado en la deuda técnica (@tab-deuda); esta sección declara qué no funciona como debería.

*Incumplimientos de restricciones del proyecto* (estado en @tab-alcance)

+ *Las ejecuciones programadas de la purga son irregulares* en producción, así que el límite de 25 h no está garantizado (D-18).
+ *El respaldo depende de la misma programación y no se ha restaurado una copia real* (RNF-D-2, R-14): la pérdida máxima de 60 min no está garantizada y el RTO sigue sin medir (D-2).
+ *La política de privacidad está publicada con nueve datos sin completar y los términos no tienen texto*, aunque el registro exige aceptarlos y la Ley 21.719 rige desde el 01-12-2026 (D-3; @etica).

*Defectos abiertos del código*

4. Con `R2_ENDPOINT_URL` mal escrita, publicar responde 500 en vez de 503: `boto3` lanza el error al crear el cliente, fuera del bloque que lo traduce (D-21).
+ Las fotos de ofertas pendientes y rechazadas son accesibles por su dirección pública para quien conozca su clave aleatoria de 128 bits, hasta que la purga las borra (provisional).
+ Un moderador puede aprobar su propia oferta; queda registrado en `revisado_por`.
+ «Restaurar» una oferta ocultada por contenido inapropiado no revierte la advertencia que generó su ocultamiento, porque `evento_emisor` no guarda a qué oferta corresponde.
+ El área de servicio es un rectángulo Tomé–Lota con límites aproximados, y el moderador no recibe aviso de ofertas pendientes.
+ Si sale una versión nueva de la PWA mientras hay un borrador a medias, la recarga lo borra (PR \#30).
+ El mapa de respaldo de CARTO se pide sin clave y el mapa pequeño de «Publicar» oculta la atribución (D-19); las imágenes de Docker corren como root (D-20).

*Defectos encontrados y corregidos durante la verificación*

- *Interbloqueo entre reportes concurrentes* (PR \#26). En la revisión del pull request, el CI falló en 2 de 4 corridas con `DeadlockDetected`: dos reportes simultáneos de ofertas del mismo autor se bloqueaban mutuamente sobre la fila de su cuenta. Se corrigió con un solo `UPDATE` de la oferta y un bloqueo de la cuenta que no choca con la revisión de la clave foránea; una prueba de regresión con 5 reportes en paralelo y 3 corridas seguidas en verde lo verificaron. Lo detectaron las pruebas de concurrencia contra una base real.
- *El respaldo fallaba al aplicar la retención con la CLI real de AWS*. La primera ejecución contra R2 (10-12-2026) subió la copia, pero terminó con error (código 252) al borrar las copias antiguas: `--endpoint-url` es una opción global y `--only-show-errors` no se acepta después del subcomando de `aws s3api`. El CI no podía detectarlo: sin bucket de respaldos, el script deja la copia en disco y no llama a la CLI. Se corrigió en el commit `499011c` y la ejecución siguiente terminó en verde (registro de validación de la 009).
- *La PWA publicada no era instalable*: el manifiesto no tenía íconos y `/sw.js` devolvía el HTML de la aplicación. El PR \#30 lo corrigió y ya está publicado; en producción el manifiesto ya trae íconos y el service worker responde como JavaScript.

*Límites de la verificación*

- Ninguna funcionalidad del sistema final se probó en teléfonos reales con registro: los 10 participantes del cuestionario breve la usaron en sus teléfonos, pero sin observación ni registro por funcionalidad. Las únicas mediciones en teléfonos son las de la PoC.
- La carga con k6, la memoria y CI-1 se midieron solo en local; en producción faltan la carga, la disponibilidad y el RTO (D-7).
- La validación de uso diseñada no se ejecutó; solo hay un cuestionario breve de percepción (@validacion).

Juicio de ingeniería: en `main` están construidos los 12 RF Must, con 299 pruebas de la API que corren contra una base PostGIS real y 262 de la PWA (medición local del 09-12-2026, commit `691aa32`), y las decisiones de arquitectura que los sostienen se midieron en la PoC. Desde el primer release (09-12-2026) los 12 están en producción. Eso basta para una demostración, no para un piloto con personas reales: antes de abrirlo hacen falta, como mínimo, que la purga corra con regularidad, una restauración de prueba del respaldo y la política de privacidad y los términos completos y publicados. Sin la validación de uso diseñada, el informe no puede afirmar que el producto resuelve el problema; solo que implementa su especificación.
