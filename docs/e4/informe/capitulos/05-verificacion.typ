#import "../e4.typ": *

= Verificación y validación <vyv>

#guia(exige: [Integridad académica (enunciado §9.2): la fabricación de datos de validación o de resultados de medición es falta, no un nivel bajo de desempeño. Todo valor de este capítulo sale de una ejecución con registro adjunto; si no existe, se deja la marca de pendiente y se declara en @limitaciones.])

Este capítulo separa cuatro tipos de evidencia: las pruebas automatizadas del CI; las mediciones del sistema final del 09-12-2026 (`docs/e5/mediciones-2026-12-09-local.md`); las de la prueba de concepto (PoC) de octubre de 2026, hechas sobre prototipos y teléfonos reales antes de construir; y los recorridos manuales de los `quickstart.md` de cada especificación. Lo que no se midió se declara como tal.

== Estrategia de pruebas <estrategia-pruebas>

#guia(
  criterio: [C7 · 12 % (KPI 6.1, 6.2, 6.3): «estrategia de pruebas ejecutada con cobertura reportada».],
  exige: [Estrategia y ejecución de pruebas con cobertura reportada (enunciado §6, E4).],
  fuentes: [`apps/api/tests/` (Pytest, con integración contra PostGIS); `apps/web/src/**/*.test.ts` (Vitest); `.github/workflows/ci.yml`; `specs/*/tasks.md`.],
)

La estrategia parte del plan de verificación del SRS (§10, casos TC-01 a TC-19) y de la regla de la constitución: cero errores de lint y pruebas en verde en el CI antes de integrar, con 75 % de cobertura en la lógica de negocio y los cálculos (RNF-M-1). Tiene cinco niveles:

+ *Unitarias.* En la API, lo que no necesita base: Argon2id y JWT (CI-2), tipo de foto y almacenamiento. En la PWA, los módulos de lógica: compresión, detector de GPS en EXIF (TC-01), validación, Haversine contra PostGIS (CI-1) y formatos.
+ *Integración.* Las pruebas de la API que tocan datos corren contra un PostGIS real con las migraciones aplicadas, incluidas pruebas de concurrencia (20 publicaciones simultáneas de TC-08, reportes y advertencias simultáneos) y una de respaldo y restauración.
+ *Recorridos manuales.* Cada `quickstart.md` define escenarios con su resultado esperado; tienen registro los de la 006 (despliegue), la 007 (ficha) y la 009 (purga y respaldo).
+ *Mediciones.* Las de la PoC sostienen las decisiones de diseño; las del sistema final están en @medicion-rnf.
+ *Validación con usuarios.* Diseñada, no ejecutada (@validacion).

En total hay 299 casos en la API, en 15 archivos (227 contra PostGIS), y 262 en la PWA, en 34 archivos; se listan con `pytest --collect-only` y `vitest list`. Eran 56 y 120 en E3 (E3, lámina 7).

Tres límites de la estrategia, declarados: no hay pruebas de componentes de interfaz ni de extremo a extremo en el CI, porque exigen un DOM de pruebas que no se agregó (spec 002, research D8); la recodificación de la foto no corre en la prueba automática, porque Vitest no tiene canvas, y se prueba en su lugar el detector de GPS que revisa cada foto procesada (spec 002, research D4); y la protección de `main`, que haría obligatorio el CI antes de integrar, no está configurada.

== Ejecución y cobertura <cobertura>

#guia(
  exige: [Resultados de la suite y cobertura por aplicación, con la fecha y el commit medidos.],
  fuentes: [Log del CI: la cobertura real de la API con integración sale en `gh run view --log` (en local la integración se omite si no hay base de datos). Para la PWA: `npm test -- --coverage`.],
)

#tabla([Resultados de las pruebas automatizadas])[
  #data-table(
    columns: (16%, 14%, 40%, 30%),
    header: ([Aplicación], [Pruebas aprobadas], [Cobertura (meta 75 %, RNF-M-1)], [Ejecución]),
    [API (Pytest)], [299 de 299], [96 % con la base (961 sentencias, 43 sin cubrir); ningún módulo bajo 87 %], [Local con PostGIS, commit `691aa32` (`docs/e5/mediciones-2026-12-09-local.md` §1); el CI de `7798140` dio también 96 %],
    [PWA (Vitest)], [262 de 262], [Módulos `.ts` con pruebas: 90 a 100 %. Once módulos `.ts` sin pruebas. Global, con los componentes `.tsx`: 14 %], [Local, commit `691aa32` (`docs/e5/mediciones-2026-12-09-local.md` §2)],
  )
] <tab-cobertura>

- *API: cumple.* El módulo más bajo es `routers/moderacion.py`, con 87 %; nueve módulos tienen 100 %.
- *PWA: cumple en parte.* Los módulos de lógica con pruebas superan la meta (`haversine.ts`, `validar.ts`, `comprimir.ts` con 100 %; `exif.ts` con 90,5 %). Los once sin pruebas son dos _hooks_ de React, tres módulos que dependen de API del navegador (entre ellos `procesarFoto.ts`, que encadena la compresión y el borrado de EXIF ya probados por separado) y seis de constantes o tipos. RNF-M-1 no fija qué archivos cuentan como lógica; `procesarFoto.ts` y los dos _hooks_ sí la contienen.

En E3 la cobertura era 67 % en la API, sin las pruebas de integración, y 65 % en la lógica de la PWA (E3, láminas 7 y 8).

== Medición de los requisitos no funcionales <medicion-rnf>

#guia(
  criterio: [C7 · 12 %. Destacado: «cada RNF medido con método reproducible y veredicto».],
  exige: [Medición de cada requisito no funcional (enunciado §6, E4). Incluir los que no se cumplieron o no se midieron, con su razón.],
  fuentes: [PRD §6 (objetivos); `docs/poc/resultados.md` y `docs/poc/datos/` (mediciones de la PoC en teléfonos reales); E3, lámina «RNF». Distinguir mediciones de la PoC de mediciones del sistema final.],
)

La tabla distingue el origen de cada valor: «PoC» es una medición de octubre de 2026 sobre el prototipo de la prueba de concepto (`docs/poc/resultados.md`, con los datos crudos en `docs/poc/datos/`); «Sistema» es una verificación sobre el código o el despliegue actual. Un veredicto «Cumple (PoC)» dice que la arquitectura elegida puede cumplir, no que el sistema final se midió.

#tabla([Medición de los requisitos no funcionales])[
  #data-table(
    columns: (10%, 18%, 25%, 15%, 12%, 20%),
    header: ([RNF], [Objetivo], [Método reproducible], [Valor medido], [Veredicto], [Evidencia]),
    [RNF-R-1], [p95 ≤ 400 ms, radio 5 km, 10 usuarios concurrentes], [k6: 10 VU por 10 min y estrés con 50 VU sobre 150 ofertas sintéticas (TC-13), contra la API y la base locales en contenedores (`docs/e5/scripts/tc13.js`)], [Local: p95 148 ms con 10 VU (61.131 solicitudes, 0 fallidas); p95 624 ms con 50 VU (13.157, 0 fallidas)], [Cumple en local; producción sin medir], [Medición del 09-12-2026 (`docs/e5/mediciones-2026-12-09-local.md` §8). Las VU no hacen pausas: unas 100 solicitudes/s, mucho más que 10 personas mirando el mapa. No incluye la red ni el arranque de Vercel ni Supabase; en producción solo hay 10 solicitudes secuenciales a `/ofertas/categorias` (mediana 0,478 s), que no sustituyen la prueba de carga],
    [RNF-R-2], [Foto ≤ 500 KB], [PoC: peso de la salida por teléfono. Sistema: la API rechaza con 413 lo que supera 500 KB], [PoC: máx. 354 KB (iPhone 13); 298 KB en el iPhone 13 Pro tras ajustar la calidad; 29–80 KB en Android], [Cumple (PoC); control en el servidor], [`docs/poc/resultados.md`, prueba 1; `test_una_foto_de_mas_de_500_kb_responde_413`. Falta la auditoría de 30 cargas en DevTools],
    [RNF-R-3], [BD ≤ 100 MB], [`pg_database_size()` diario], [PoC: tablas de 72 KB como cota], [Sin medir (sistema)], [`docs/poc/resultados.md`, prueba 5. La purga que acota el tamaño está en `main` pero no en producción, donde la base crece (@limitaciones)],
    [RNF-R-4], [Primera respuesta tras 30 min sin tráfico ≤ 3 s], [Primeras solicitudes tras 30 min sin tráfico (SRS pide 20)], [PoC: p95 2,36 s, p50 1,83 s (n = 10). Sistema: la primera solicitud de una serie a `/health` tardó 2,0 s (n = 1)], [Cumple (PoC); sistema no concluyente], [`docs/poc/datos/arranque_frio.csv`; E2, lámina 7. Medición del 09-12-2026: sin 30 min de inactividad controlada ni 20 muestras],
    [RNF-D-1], [≥ 99 % entre 08:00 y 22:00], [UptimeRobot cada 5 min contra `/health`], [#pend(body: [Por confirmar (medición)])], [Sin medir], [`/health` respondió 200 en producción el 17-11-2026 (spec 006, quickstart, registro)],
    [RNF-D-2], [RPO ≤ 60 min, RTO ≤ 30 min], [`pg_dump` horario a R2 y restauración cronometrada (spec 009, SC-004)], [CI: la copia trae solo `usuario`, `evento_emisor` y `categoria`; restaurada en una base nueva quedan 1, 1 y 7 filas y `oferta` 0. RTO en producción: #pend(body: [Por confirmar (medición): RTO cronometrado con una copia real, spec 009, quickstart §4.4])], [Parcial: construido y probado en el CI; no corre en producción], [Spec 009, quickstart §6; PR \#28 y \#37; ADR-007. El 1 s del CI, sobre una base casi vacía, no es el RTO. Faltan el bucket privado de R2 y sus secretos (T025), y el workflow omite el respaldo con un aviso; luego, la validación en producción (T026)],
    [RNF-S-1], [Solo correo y hash; tokens firmados], [Pruebas de integración sobre el esquema y los logs; revisión de la tabla `usuario` (spec 001, quickstart)], [Seis columnas, hash `$argon2id$`, logs sin correo ni contraseña], [Cumple (sistema)], [`test_registro_guarda_solo_correo_y_hash`; `test_los_logs_no_contienen_correo_password_ni_token`],
    [RNF-S-2], [Máx. 3 publicaciones en 10 min], [20 POST concurrentes → 3 aceptados y 17 HTTP 429 (TC-08)], [3 respuestas 201 y 17 con HTTP 429, contra PostGIS en el CI], [Cumple (CI); sin probar en producción], [`test_limite.py` (spec 008, SC-003)],
    [RNF-S-3], [TLS ≥ 1.2 y HSTS; cifrado en reposo], [Negociación con `openssl s_client` forzando TLS 1.1, 1.2 y 1.3 contra la PWA y la API publicadas; cabeceras con `curl -I`; documentación de cifrado de Supabase y R2], [TLS 1.1 rechazado por ambos servidores (alerta 70, _protocol version_); TLS 1.2 y 1.3 aceptados. HSTS `max-age=63072000; includeSubDomains; preload` en ambos], [Cumple en tránsito; en reposo, según la documentación del proveedor, sin verificar], [Medición del 09-12-2026 (`docs/e5/mediciones-2026-12-09-local.md`). La PWA por HTTP redirige a HTTPS (308) y la conexión al pooler va cifrada (spec 006, quickstart, registro). No se corrió SSL Labs],
    [RNF-S-4], [0 % de fotos con GPS en EXIF], [PoC: exiftool y exifr sobre la salida. Sistema: detector `tieneGpsExif` en cada foto procesada], [PoC: 0 fotos con GPS. Producción: la foto revisada el 17-11-2026 no trae GPS], [Cumple], [`docs/poc/resultados.md`; `exif.test.ts` (TC-01); spec 006, quickstart, registro 1.4],
    [RNF-S-5], [Consultas parametrizadas; campos validados; 0 hallazgos altos], [Semgrep o Snyk en cada PR; OWASP ZAP baseline], [Semgrep 1.187.0 con las reglas `p/python`, `p/typescript`, `p/react`, `p/owasp-top-ten` y `p/secrets` sobre 200 archivos: 0 hallazgos en el código; 2 de severidad alta en los Dockerfile, que no declaran `USER` y corren como root], [No cumple (2 altos, fuera del código de producción)], [Medición del 09-12-2026 (`docs/e5/mediciones-2026-12-09-local.md` §9). Las imágenes son las del entorno local y la contingencia R-10; producción corre en funciones de Vercel. Validación por esquema y texto guardado sin interpretar (`test_el_html_se_guarda_como_texto`). Semgrep no corre en cada PR, y OWASP ZAP no se corrió],
    [RNF-S-6], [60 consultas/min por IP en el mapa sin cuenta], [—], [—], [No construido], [Adoptado en ADR-003; ninguna especificación lo cubre (spec 008, supuestos)],
    [RNF-U-1], [WCAG 2.1 AA en las 4 vistas principales], [Lighthouse CI ≥ 90 y TalkBack en la tarea principal], [Accesibilidad 1,00 en la portada (Lighthouse 13.7.0, móvil)], [Parcial], [Medición del 09-12-2026. Faltan las otras tres vistas y TalkBack],
    [RNF-U-2], [≥ 80 % publica sin ayuda; mediana ≤ 30 s], [Validación de uso cronometrada (SRS Anexo B.2)], [—], [Sin medir], [Validación no ejecutada (@validacion)],
    [RNF-U-3], [Controles ≥ 48 × 48 px], [Lighthouse «tap targets» y revisión en un teléfono de 6"], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Validación 18 del `quickstart` de la 002, sin registro],
    [RNF-U-4], [SUS ≥ 75], [Cuestionario SUS (SRS Anexo B.3)], [—], [Sin medir], [Validación no ejecutada (@validacion)],
    [RNF-C-1], [Chrome Android y Safari iOS (2 últimas), Firefox Android], [Playwright en tres motores y teléfonos reales], [PoC: compresión y mapa en 6 Android y 2 iPhone. Sistema: solo Chromium (007)], [Parcial], [`docs/poc/resultados.md`; spec 007, quickstart. Sin prueba en teléfonos del sistema final],
    [RNF-C-2], [API REST con GeoJSON], [OpenAPI 3.0 validado contra RFC 7946], [Contratos OpenAPI por especificación; respuesta GeoJSON probada], [Parcial], [`specs/*/contracts/`; `test_responde_geojson_sin_datos_de_la_cuenta`. Sin validación formal contra RFC 7946],
    [RNF-M-1], [Cobertura ≥ 75 %], [Pytest y Vitest con cobertura], [API: 96 % con base (299 pruebas). PWA: módulos `.ts` con pruebas entre 90 y 100 %; 11 módulos `.ts` sin pruebas], [Cumple en la API; parcial en la PWA], [Medición local del 09-12-2026, commit `691aa32` (@tab-cobertura); CI, corrida 48233026954],
    [RNF-M-2], [0 errores de lint], [Flake8 y ESLint en el CI], [0 errores], [Cumple], [CI de `main`, corrida 48233026954, 09-12-2026, commit `7798140`],
    [RNF-M-3], [Una línea JSON por solicitud con id, ruta, código y latencia; sin datos sensibles], [Pruebas sobre la salida del registro], [Sin correo, token, descripción ni coordenadas en los logs], [Cumple en lo probado], [`app/registro.py`; pruebas de logs de `test_auth.py`, `test_ofertas.py`, `test_consultas.py` y `test_health.py`. No se valida cada línea contra un esquema],
    [RNF-P-1], [Entorno local con Docker Compose en ≤ 15 min], [Arranque en una máquina limpia siguiendo el README], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Probado desde un volumen vacío el 15-11-2026, sin máquina limpia ni tiempo (spec 006, quickstart, registro)],
    [RNF-P-2], [Backend ≤ 512 MB de RAM], [`podman stats` cada 5 s durante la prueba de carga y estrés, con la API limitada a 512 MB], [Máximo 86,5 MB (141 muestras), con 50 VU], [Cumple], [Medición del 09-12-2026 (`docs/e5/mediciones-2026-12-09-local.md` §8)],
    [RNF-P-3], [≤ 5 min desde merge hasta producción], [Tres mediciones de merge a despliegue (spec 006, quickstart 2.3–2.5)], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Falta comprobar que Vercel despliega solo al integrar (spec 006, T032)],
  )
] <tab-medicion-rnf>

La PoC del 19, 22 y 26-10-2026, en siete teléfonos, respaldó las decisiones de diseño (E2, lámina 7; `docs/poc/resultados.md`): la compresión con borrado de EXIF tardó como máximo 860 ms de p95 en el teléfono de gama más baja (umbral 2 s) y ninguna foto conservó GPS; 200 marcadores agrupados se movieron a 52 FPS o más (umbral 30); el arranque en frío dio 2,36 s de p95 (umbral 3 s), y el egress proyectado de Supabase, 0,64 GB/mes, 13 % de la cuota. Las desviaciones declaradas son 10 muestras de arranque en frío en vez de 20 y un egress proyectado, no medido con tráfico real.

Lighthouse 13.7.0 en modo móvil sobre la portada publicada dio accesibilidad 1,00 y rendimiento entre 0,78 y 0,90 en dos corridas del 09-12-2026. La complejidad de la consulta espacial (CI-1) se midió con y sin índice; sus resultados están en @tab-gist.

== Estudio de validación con usuarios <validacion>

#guia(
  criterio: [C7 · 12 %. Destacado: «validación con usuarios diseñada, ejecutada y analizada con método adecuado». En desarrollo si es «anecdótica».],
  exige: [Diseño, ejecución y análisis del estudio de validación (enunciado §6, E4). Dos instancias (§8.3): validación del concepto y de los requisitos (fase de diseño) y validación de uso con 3 a 5 personas del perfil que ejecutan la tarea principal. Instrumentos y datos en el Anexo D.],
  fuentes: [E3, lámina «Validación» (diseño del estudio); PRD P-18; REF-9 (SUS) y REF-11 (promedio SUS 68, meta de RNF-U-4). *Observación abierta de E1* (PRD §16.1, R1-C1): resultados de la encuesta y de la observación del levantamiento.],
)

*Declaración:* ninguna de las dos instancias de validación con usuarios se ejecutó. Este apartado presenta el diseño y las consecuencias de no haberlo ejecutado; no contiene resultados, porque no existen (PRD §14.4).

=== Diseño del estudio

El diseño está en el SRS (Anexo B) y se presentó en E3 (lámina 9). Tiene dos instancias:

- *Validación del concepto y de los requisitos* (fase de diseño, planificada para la semana 10; SRS Anexo B.1). Cinco personas de los perfiles Cazador de ofertas y Ahorrador pragmático, sin vínculo con el equipo. Entrevista semiestructurada de 20 min con recorrido del prototipo y ordenamiento de 8 tarjetas de funciones, para confirmar o refutar tres supuestos: que las rebajas de góndola no se encuentran en línea (EV-3), que 30 s es un tiempo aceptable para publicar y que la priorización MoSCoW es correcta. Registro con notas de dos observadores, sin grabación de rostro. La acompañaban la encuesta (EV-3, n esperado ≥ 40) y la observación de 15 locales del centro (EV-4) (SRS Anexo A).
- *Validación de uso* (planificada para la semana 13; SRS Anexo B.2; E3, lámina 9). Entre 3 y 5 personas del perfil, fuera del equipo, por muestreo de conveniencia en el centro de Concepción y en el campus (PRD §2.2), con sus propios teléfonos. Tareas: T1, registrarse o iniciar sesión y publicar una oferta; T2, encontrar la oferta más cercana de la categoría «Farmacias» y abrir la ruta. Métricas: completitud sin ayuda (sí o no), tiempo de T1 con cronómetro, punto de bloqueo y errores de interpretación. Instrumento final: cuestionario SUS de diez afirmaciones @brooke-sus.
- *Criterios de éxito*: ≥ 80 % de completitud sin ayuda y mediana de T1 ≤ 30 s (RNF-U-2), y SUS promedio ≥ 75 (RNF-U-4), sobre el promedio de referencia de 68 @sauro-lewis-2016.
- *Análisis previsto*: proporciones con intervalo de confianza de Wilson, mediana y rango de los tiempos, y SUS individual y promedio. Con n ≤ 5 los resultados se tratan como evidencia exploratoria, que orienta y no generaliza (SRS Anexo B.2; E3, lámina 9).
- *Resguardos éticos*: consentimiento informado escrito antes de participar (SRS Anexo F) y sin grabación de rostro ni voz (PRD §11).

Hay una ambigüedad del diseño sin resolver: el SRS define T1 como «registro o login y publicar», mientras la métrica de 30 s del PRD mide solo la publicación (PRD P-41).

=== Ejecución

No se ejecutó ninguna de las dos instancias, ni la encuesta ni la observación de locales (P-18). Las causas registradas son de calendario: el desarrollo empezó una semana antes de E3 (E3, lámina 10), la validación se planificó contra el despliegue público (plan de desarrollo §1) y después de E3 el tiempo se fue en completar los RF Must (C-17). Podía haberse hecho contra el entorno local, que existía desde el 15-11-2026 (@proceso). Fecha de ejecución antes de E5, si la hay: #pend(body: [Por confirmar (equipo)]).

=== Resultados y análisis

No hay resultados que analizar. Lo que queda sin respaldo por no haber validado: RNF-U-2 y RNF-U-4 (no se sabe si una persona del perfil publica sin ayuda en 30 s ni cómo califica la usabilidad); la evidencia primaria del problema (EV-3, EV-4), y los supuestos del dimensionamiento. El riesgo R-3 se materializó. Las pruebas y las mediciones verifican que el sistema hace lo que su especificación dice; no reemplazan la validación, que pregunta si eso es lo que las personas necesitan.

== Matriz de trazabilidad <trazabilidad>

#guia(
  criterio: [C7 · 12 %: «matriz de trazabilidad requisito ↔ prueba ↔ componente ↔ estado completa».],
  exige: [Matriz de trazabilidad (enunciado §6, E4). Una fila por RF y por RNF; el estado debe coincidir con lo demostrado en E5.],
  fuentes: [@tab-rf, @tab-rnf, @tab-componentes; nombres de las pruebas en `apps/*/tests` y `*.test.ts`.],
)

La matriz cruza cada requisito con su prueba o medición, el componente que lo implementa (@tab-componentes) y su estado al 09-12-2026. Los casos TC-n son los del plan de verificación del SRS (§10); los valores de cada RNF están en @tab-medicion-rnf.

#tabla([Matriz de trazabilidad])[
  #data-table(
    columns: (12%, 30%, 25%, 18%, 15%),
    header: ([Requisito], [Prueba o medición], [Componente], [Resultado], [Estado]),
    [RF-1], [TC-01: `comprimir`, `dimensiones` y `exif.test.ts`; `test_fotos.py`; PoC, prueba 1], [PWA `captura/`; API `fotos.py`], [CI en verde; PoC sin GPS y ≤ 500 KB], [En producción],
    [RF-2], [TC-03: `estadoUbicacion.test.ts`], [PWA `captura/`], [CI en verde; recorrido manual sin registro], [En producción],
    [RF-3], [TC-02: `test_ofertas.py`; `validar.test.ts`, `publicar/api.test.ts`], [PWA `publicar/`; API `ofertas.py`], [CI en verde], [En producción],
    [RF-4], [TC-04: `test_consultas.py`; `mapa/api.test.ts`; PoC, prueba 2], [PWA `mapa/`; API `consultas.py`], [CI en verde; PoC ≥ 30 FPS], [En producción],
    [RF-5], [TC-04 y CI-1: `haversine.test.ts` contra PostGIS; `test_consultas.py`], [PWA `mapa/`; API `consultas.py`], [Error máx. 0,20 % (meta 0,5 %)], [En producción],
    [RF-6], [TC-04: `mapa/filtros.test.ts`], [PWA `mapa/filtros.ts`], [CI en verde; el _hook_ sin prueba], [En `main`],
    [RF-7], [TC-11: `test_consultas.py`; `ficha/*.test.ts`; recorrido (spec 007)], [PWA `ficha/`; API `consultas.py`], [CI en verde; 9 de 10 escenarios del recorrido], [En producción],
    [RF-8], [TC-06: `test_confirmaciones.py`; `ficha/confirmaciones.test.ts`], [PWA `ficha/`; API `confirmaciones.py`], [CI en verde], [En `main`],
    [RF-9], [TC-07: `test_reportes.py`; `ficha/reportes.test.ts`], [PWA `ficha/`, `moderacion/`; API `reportes.py`], [CI en verde, con reportes concurrentes], [En producción; sin recorrido manual],
    [RF-10], [TC-05: `test_purga.py`; exclusión de vencidas en `test_consultas.py`], [API `purga.py`; workflow `purga-respaldo.yml`], [CI en verde; una ejecución manual en producción], [En producción, sin ejecuciones programadas],
    [RF-11], [TC-08: `test_limite.py`], [API `control_cuenta.py`, `ofertas.py`], [20 concurrentes → 3 aceptadas y 17 con 429], [En producción],
    [RF-12], [TC-12: `mapa/filtros.test.ts`], [PWA `mapa/filtros.ts`], [CI en verde], [En `main`],
    [RF-13], [TC-10: `test_advertencias.py`; `publicar/aviso.test.ts`], [API `control_cuenta.py`, `identidad.py`], [CI en verde, con advertencias concurrentes], [En producción; sin recorrido manual],
    [RF-14], [TC-09: `test_auth.py`, `test_identidad.py`, `test_seguridad.py`; `sesion/*.test.ts`], [PWA `sesion/`; API `auth.py`, `seguridad.py`], [CI en verde; 401 sin sesión en producción], [En producción],
    [RF-15], [`test_moderacion.py`; `moderacion/*.test.ts`], [PWA `moderacion/`; API `moderacion.py`], [CI en verde], [En producción],
    [RNF-R-1], [TC-13 (k6)], [API, BD], [Cumple en local: p95 148 ms con 10 VU], [Verificado en local; producción pendiente],
    [RNF-R-2], [PoC, prueba 1; 413 en `test_ofertas.py`], [PWA `src/captura/`; API], [Cumple (PoC)], [Verificado (PoC)],
    [RNF-R-3], [`pg_database_size()`], [BD], [Sin medir], [Pendiente],
    [RNF-R-4], [TC-13; PoC, prueba 3], [API, BD], [Cumple (PoC); sistema no concluyente (n = 1)], [Verificado (PoC)],
    [RNF-D-1], [TC-15 (UptimeRobot)], [API `/health`], [Sin medir], [Pendiente],
    [RNF-D-2], [TC-15 (restauración); spec 009, SC-003, SC-004: paso «Respaldo y restauración» del CI], [`db/respaldo/respaldar.sh`, `restaurar.sh`; `.github/workflows/purga-respaldo.yml`], [Copia y restauración correctas en el CI; RPO y RTO sin medir en producción], [Parcial],
    [RNF-S-1], [TC-09; `test_auth.py`], [API, BD], [Cumple], [Verificado],
    [RNF-S-2], [TC-08: `test_limite.py`], [API `app/control_cuenta.py`, `app/routers/ofertas.py`], [Cumple en el CI; desplegado el 09-12-2026], [Verificado (CI)],
    [RNF-S-3], [TC-16 (`openssl s_client` y cabeceras; SSL Labs no se corrió)], [Vercel, Supabase, R2], [TLS 1.1 rechazado; TLS 1.2 y 1.3 aceptados; HSTS], [Verificado en tránsito],
    [RNF-S-4], [TC-01; PoC; registro 1.4 de la spec 006], [PWA `src/captura/`], [Cumple], [Verificado],
    [RNF-S-5], [TC-16 (Semgrep, ZAP)], [API], [Semgrep: 0 en el código; 2 altos en los Dockerfile. ZAP sin correr], [No cumple; corrección pendiente],
    [RNF-S-6], [—], [—], [—], [No construido],
    [RNF-U-1], [TC-14 (Lighthouse)], [PWA], [Accesibilidad 1,00 solo en la portada], [Parcial],
    [RNF-U-2], [TC-19 (validación de uso)], [PWA], [No ejecutada], [Pendiente],
    [RNF-U-3], [TC-14], [PWA], [Sin medir], [Pendiente],
    [RNF-U-4], [TC-19 (SUS)], [PWA], [No ejecutada], [Pendiente],
    [RNF-C-1], [TC-17 (Playwright)], [PWA], [Parcial: PoC en teléfonos; sistema solo en Chromium], [Parcial],
    [RNF-C-2], [TC-17 (OpenAPI, GeoJSON)], [API], [Parcial: contratos y respuesta GeoJSON probada], [Parcial],
    [RNF-M-1], [TC-18 (cobertura)], [API, PWA], [API 96 % (299 pruebas); PWA: módulos `.ts` con pruebas entre 90 y 100 %, 11 sin pruebas], [Verificado en la API; parcial en la PWA],
    [RNF-M-2], [TC-18 (lint en el CI)], [API, PWA], [0 errores], [Verificado],
    [RNF-M-3], [TC-18; pruebas de logs], [API `app/registro.py`], [Cumple en lo probado], [Verificado],
    [RNF-P-1], [TC-18 (máquina limpia)], [`docker-compose.yml`], [Sin medir], [Pendiente],
    [RNF-P-2], [TC-18 (`podman stats`)], [API], [Máximo 86,5 MB con 50 VU], [Verificado en local],
    [RNF-P-3], [TC-18 (duración del despliegue)], [CI, Vercel], [Sin medir], [Pendiente],
  )
] <tab-trazabilidad>

Al 09-12-2026 los 12 RF Must están construidos en `main` y sus pruebas pasan en el CI (corrida 48233026954). Siete están en producción desde el despliegue del 17-11-2026, la línea de corte de E3: RF-1, RF-2, RF-3, RF-4, RF-5, RF-14 y RF-15. RF-7, RF-9, RF-10, RF-11 y RF-13 llegaron con el primer release, el 09-12-2026 (PR \#35). De los 24 RNF del PRD §6, seis están verificados en el sistema (RNF-S-1, RNF-S-2, RNF-S-4, RNF-M-1, RNF-M-2 y RNF-M-3; RNF-S-2 solo en el CI: la 008 está en producción, pero el límite no se ha probado allí), dos se apoyan en la PoC (RNF-R-2, que además tiene el control de 500 KB en el servidor, y RNF-R-4), cuatro son parciales (RNF-C-1, RNF-C-2, RNF-U-1 y RNF-D-2, este último probado en el CI pero sin correr en producción), uno no está construido (RNF-S-6) y once están sin medir.

== Defectos conocidos y limitaciones <limitaciones>

#guia(
  criterio: [C7 · 12 %: «declara defectos conocidos y limitaciones con honestidad, y usa juicio de ingeniería para concluir».],
  exige: [Defectos y limitaciones declarados (enunciado §6, E4), sin eufemismos (R5-C7 pide lo mismo en la defensa).],
  fuentes: [PRD §15, C-15 (purga y respaldo), §13.2 (preguntas abiertas); issues abiertos del repositorio; resultados de @medicion-rnf que no se cumplieron.],
)

Los defectos y limitaciones están registrados en el PRD y en las especificaciones; el repositorio no tiene issues abiertos. Lo que falta hacer para resolverlos está priorizado en la deuda técnica (@tab-deuda); esta sección declara qué no funciona como debería.

*Incumplimientos de restricciones del proyecto* (estado en @tab-alcance)

+ *La purga no tiene ejecuciones programadas* en producción, así que el límite de 25 h no está garantizado (D-18).
+ *No hay respaldo de la base en producción* (RNF-D-2, R-14): falta el bucket privado de R2 (D-1).
+ *La política de privacidad y los términos no tienen texto*, aunque el registro exige aceptarlos y la Ley 21.719 rige desde el 01-12-2026 (D-3; @etica).

*Defectos abiertos del código*

4. Con `R2_ENDPOINT_URL` mal escrita, publicar responde 500 en vez de 503: `boto3` lanza el error al crear el cliente, fuera del bloque que lo traduce (D-21).
+ Las fotos de ofertas pendientes y rechazadas son accesibles por su dirección pública para quien conozca su clave aleatoria de 128 bits, hasta que la purga las borra (P-9, provisional).
+ Un moderador puede aprobar su propia oferta; queda registrado en `revisado_por` (spec 004, research D5).
+ «Restaurar» una oferta ocultada por contenido inapropiado no revierte la advertencia que generó su ocultamiento, porque `evento_emisor` no guarda a qué oferta corresponde (spec 008, research D5).
+ El área de servicio es un rectángulo Tomé–Lota con límites aproximados (P-24), y el moderador no recibe aviso de ofertas pendientes (P-32).
+ Si sale una versión nueva de la PWA mientras hay un borrador a medias, la recarga lo borra (PR \#30).
+ El mapa de respaldo de CARTO se pide sin clave y el mapa pequeño de «Publicar» oculta la atribución (D-19); las imágenes de Docker corren como root (D-20).

*Defectos encontrados y corregidos durante la verificación*

- *Interbloqueo entre reportes concurrentes* (spec 008, PR \#26). En la revisión del pull request, el CI falló en 2 de 4 corridas con `DeadlockDetected`: dos reportes simultáneos de ofertas del mismo autor se bloqueaban mutuamente sobre la fila de su cuenta. Se corrigió con un solo `UPDATE` de la oferta y un bloqueo de la cuenta que no choca con la revisión de la clave foránea; una prueba de regresión con 5 reportes en paralelo y 3 corridas seguidas en verde lo verificaron. Lo detectaron las pruebas de concurrencia contra una base real.
- *La PWA publicada no era instalable*: el manifiesto no tenía íconos y `/sw.js` devolvía el HTML de la aplicación. El PR \#30 lo corrigió y ya está publicado; en producción el manifiesto ya trae íconos y el service worker responde como JavaScript (`docs/e5/mediciones-2026-12-09-local.md` §5).

*Límites de la verificación*

- Ninguna funcionalidad del sistema final se probó en teléfonos reales con registro; las únicas mediciones en teléfonos son las de la PoC.
- La carga con k6, la memoria y CI-1 se midieron solo en local; en producción faltan la carga, la disponibilidad, el tiempo de despliegue y el RTO (D-7).
- La validación con usuarios no se ejecutó (@validacion).

Juicio de ingeniería: en `main` están construidos los 12 RF Must, con 299 pruebas de la API que corren contra una base PostGIS real y 262 de la PWA (medición local del 09-12-2026, commit `691aa32`), y las decisiones de arquitectura que los sostienen se midieron en la PoC. Desde el primer release (09-12-2026) los 12 están en producción. Eso basta para una demostración, no para un piloto con personas reales: antes de abrirlo hacen falta, como mínimo, que la purga corra programada, el respaldo en producción y el texto de la política de privacidad y los términos. Sin la validación con usuarios, el informe no puede afirmar que el producto resuelve el problema; solo que implementa su especificación.
