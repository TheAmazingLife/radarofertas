#import "../e4.typ": *

= Verificación y validación <vyv>

#guia(exige: [Integridad académica (enunciado §9.2): la fabricación de datos de validación o de resultados de medición es falta, no un nivel bajo de desempeño. Todo valor de este capítulo sale de una ejecución con registro adjunto; si no existe, se deja la marca de pendiente y se declara en @limitaciones.])

Este capítulo separa tres tipos de evidencia que no se deben confundir: las pruebas automatizadas que corren en la integración continua sobre el código de `main`; las mediciones de la prueba de concepto (PoC) de octubre de 2026, que se hicieron sobre prototipos y teléfonos reales antes de construir el sistema; y los recorridos manuales registrados en los `quickstart.md` de cada especificación. La validación con usuarios no se ejecutó (@validacion). Ningún valor de este capítulo proviene de una ejecución sin registro; lo que no se ha medido queda marcado como pendiente.

== Estrategia de pruebas <estrategia-pruebas>

#guia(
  criterio: [C7 · 12 % (KPI 6.1, 6.2, 6.3): «estrategia de pruebas ejecutada con cobertura reportada».],
  exige: [Estrategia y ejecución de pruebas con cobertura reportada (enunciado §6, E4).],
  fuentes: [`apps/api/tests/` (Pytest, con integración contra PostGIS); `apps/web/src/**/*.test.ts` (Vitest); `.github/workflows/ci.yml`; `specs/*/tasks.md`.],
)

La estrategia parte del plan de verificación del SRS (§10, casos TC-01 a TC-19) y de la regla de calidad de la constitución del proyecto: cero errores de lint y pruebas en verde en la integración continua antes de integrar, con una meta de 75 % de cobertura en la lógica de negocio y los cálculos (constitución, «Calidad»; RNF-M-1). Se organiza en cinco niveles:

+ *Pruebas unitarias.* En la API (Pytest) cubren las funciones que no necesitan base de datos: hash Argon2id y tokens JWT (`test_seguridad.py`, aplicación CI-2 de las ciencias de la ingeniería), reconocimiento del tipo de foto por su contenido y backends de almacenamiento local y R2 (`test_fotos.py`), y la protección del endpoint de purga (`test_purga.py`). En la PWA (Vitest, entorno Node) cubren los módulos puros: cálculo de tamaño y ciclo de calidad de la compresión, detector de GPS en EXIF (TC-01), estado del paso de ubicación, validación del formulario y del área de servicio, Haversine con su comparación contra la geodésica de PostGIS (aplicación CI-1) y el formato de distancias y tiempos.
+ *Pruebas de integración.* Las pruebas de la API que tocan datos corren contra un PostGIS real con las migraciones `0001` a `0004` aplicadas: el de `docker compose` en local y un contenedor de servicio en el CI. Incluyen pruebas de concurrencia con solicitudes en paralelo: la ráfaga de 20 publicaciones de TC-08, reportes simultáneos sobre una oferta y advertencias simultáneas de un mismo autor. Desde la 009, el CI agrega un paso que respalda una base con `respaldar.sh` y la restaura en otra con `restaurar.sh` (`.github/workflows/ci.yml`, paso «Respaldo y restauración»). En local se omiten si la base no responde; en el CI fallan (`apps/api/tests/conftest.py`). Un resguardo impide correrlas contra una base que no sea la local o la del CI, porque vacían la tabla `usuario`.
+ *Recorridos manuales por especificación.* Cada `quickstart.md` de `specs/001` a `specs/009` define escenarios con su resultado esperado y el requisito que verifican. Tres tienen registro de ejecución: la 006 (despliegue, 15 y 17-11-2026), la 007 (ficha y ruta, 09-12-2026) y la 009 (§6: pruebas en el CI, scripts de respaldo contra PostgreSQL 17 local y el paso de purga contra un servidor falso, 09-12-2026; sin ejecución en producción). El recorrido manual de la 008 en un navegador no se hizo (spec 008, T018). Los demás son guías sin registro.
+ *Mediciones de rendimiento y de la PoC.* Compresión, borrado de EXIF, fluidez del mapa, arranque en frío y egress se midieron en la PoC (`docs/poc/resultados.md`). Las mediciones del sistema final (k6, Lighthouse, tiempo de despliegue) están pendientes (@medicion-rnf).
+ *Validación con usuarios.* Diseñada en el SRS (Anexo B) y en E3 (lámina 9); no ejecutada (@validacion).

Dos decisiones de plan acotan la estrategia y se declaran como límite. Primera: no hay pruebas de componentes de interfaz, porque exigen un DOM de pruebas (jsdom y Testing Library) que no se agregó; los componentes se validan a mano con el `quickstart` (spec 002, research D8). Segunda: Vitest corre sin canvas, así que la recodificación de la foto no se ejecuta en la prueba automática; se prueba el detector de GPS, que además revisa cada foto procesada antes de entregarla, y que el canvas de cada navegador no copie metadatos se comprueba en dispositivos (spec 002, research D4). La automatización en navegadores reales con Playwright, que el PRD asigna a RNF-C-1, no se incorporó al CI; el recorrido de la 007 usó un script de Playwright que no forma parte del repositorio (spec 007, quickstart).

#tabla([Inventario de pruebas automatizadas por módulo (conteo en el repositorio al 09-12-2026, commit `7798140`)])[
  #data-table(
    columns: (30%, 12%, 58%),
    header: ([Archivo de pruebas], [Casos], [Qué verifica]),
    [`apps/api/tests/test_auth.py`], [17], [Registro, inicio de sesión y cuenta propia (RF-14); solo correo y hash; logs sin correo, contraseña ni token],
    [`apps/api/tests/test_identidad.py`], [9], [Estado y rol leídos de la base en cada solicitud: suspensión y cambio de rol rigen con el mismo token],
    [`apps/api/tests/test_seguridad.py`], [15], [Argon2id, JWT de 7 días, tokens vencidos, adulterados o firmados con otra clave (CI-2)],
    [`apps/api/tests/test_ofertas.py`], [45], [Publicación (RF-3): estado `pendiente`, foto y evento; 413, 415 y 422; área de servicio; reintento sin duplicar; cuenta suspendida 403],
    [`apps/api/tests/test_fotos.py`], [20], [Tipo de foto por los bytes iniciales; almacenamiento local y R2; 503 sin credenciales],
    [`apps/api/tests/test_consultas.py`], [28], [Ofertas cercanas (RF-4, RF-5): solo aprobadas y vigentes, radio, orden, GeoJSON, posición fuera de la URL y de los logs; detalle (RF-7)],
    [`apps/api/tests/test_moderacion.py`], [22], [Cola de aprobación (RF-15): acceso por rol, orden por antigüedad, revisión única con concurrencia, ofertas vencidas],
    [`apps/api/tests/test_health.py`], [2], [`/health` y registro sin la cadena de consulta],
    [`apps/api/tests/test_reportes.py`], [21], [Reportes (RF-9, TC-07): 201; tres cuentas ocultan y la oferta sale del mapa y de la ficha; duplicado 409; propia 403; no aprobada o vencida 404; motivo inválido 422; contenido inapropiado oculta de inmediato; reportes concurrentes],
    [`apps/api/tests/test_limite.py`], [11], [Límite por cuenta (RF-11, RNF-S-2, TC-08): cuarta publicación 429 con `Retry-After`; ventana vencida; 20 concurrentes → 3 y 17; reintento sin consumir cupo; suspendida 403],
    [`apps/api/tests/test_advertencias.py`], [18], [Advertencias y suspensión (RF-13, TC-10): «agotada» no advierte; tercera advertencia en 24 h suspende; la suspensión de hace 8 días ya no rige; `/auth/yo`; rechazo sin advertencia; revisión del moderador; advertencias concurrentes],
    [`apps/api/tests/test_purga.py`], [27], [Purga (RF-10, TC-05): token; vencidas en cualquier estado con foto, reportes y confirmaciones; bordes de 24 h y de 90 días; idempotencia y lotes; huérfanas; reintento con R2 caído; alerta a 40 min; log solo con conteos],
    [*API, total (Pytest)*], [*235*], [12 archivos; 173 casos usan la base PostGIS (integración) y 62 no],
    [`apps/web/src/captura/` (4 archivos)], [31], [Compresión, dimensiones, detector de GPS en EXIF (TC-01) y estado de la ubicación (RF-1, RF-2)],
    [`apps/web/src/publicar/` (5 archivos)], [35], [Validación del formulario, área de servicio, borrador, cliente de la API (RF-3) y aviso de advertencias y suspensión (RF-13)],
    [`apps/web/src/mapa/` (4 archivos)], [45], [Haversine frente a PostGIS (CI-1), formato de distancia y tiempo, proveedor de teselas alternativo y cliente de la API (RF-4, RF-5)],
    [`apps/web/src/ficha/` (4 archivos)], [18], [Estado de la ficha, enlace de ruta, cliente de la API (RF-7) y cliente de reportes (RF-9)],
    [`apps/web/src/moderacion/` (3 archivos)], [13], [Tiempo de espera, cliente de la cola (RF-15) y de las revisiones por contenido inapropiado (RF-9, RF-13)],
    [`apps/web/src/sesion/` (2 archivos)], [12], [Almacén del token y cliente de la API (RF-14)],
    [`apps/web/src/pwa/` (3 archivos)], [12], [Manifiesto con íconos 192, 512 y maskable, precaché solo del shell y sin `runtimeCaching`, rutas donde se puede recargar y reglas de `vercel.json` (PR \#30)],
    [`apps/web/src/lib/config.test.ts`], [2], [Configuración del cliente],
    [*PWA, total (Vitest)*], [*168*], [26 archivos],
  )
] <tab-inventario-pruebas>

Los casos se contaron el 09-12-2026 sobre el commit `7798140` con `pytest --collect-only` y `vitest list`, que enumeran las pruebas sin ejecutarlas; cada parametrización cuenta como un caso. Los dos totales coinciden con las pruebas aprobadas en la corrida del CI de ese commit (@tab-cobertura). La separación entre casos con y sin base sale de correr la suite de la API sin base de datos, en la que se omiten las 173 de integración. Son más que los de E3 (56 de la API sin base local y 120 de la PWA, corrida local del 17-11-2026; E3, lámina 7) porque desde entonces se integraron las especificaciones 007, 008 y 009 y el PR \#30, y las pruebas de integración se cuentan completas. La versión anterior de este inventario, en el commit `25835fd` y antes de la 008 y la 009, sumaba 158 casos en la API y 142 en la PWA. Después del conteo, la 010 (RF-8), la 011 (baja de cuenta) y la 012 (Mis publicaciones) agregaron `test_confirmaciones.py`, `test_baja_cuenta.py`, `test_mis_ofertas.py` y `ficha/confirmaciones.test.ts` (PR \#38 a \#40); no están en la tabla. La corrida del CI de `main` tras integrarlas (48250079898, commit `a9285db`) pasó 299 pruebas de la API, con 96 % de cobertura, y 177 de la PWA en 27 archivos.

La integración continua (`.github/workflows/ci.yml`) corre en cada push a `main` y en cada pull request dos trabajos: la API (Flake8, Pytest con `--cov=app` contra un PostGIS 17 con las migraciones aplicadas, y el paso de respaldo y restauración) y la PWA (ESLint, verificación de tipos con TypeScript `strict`, Vitest y compilación). La configuración no fija un umbral de cobertura que haga fallar el trabajo, y la PWA no mide cobertura en el CI. La protección de `main`, que haría obligatorios los dos trabajos antes de integrar, no está configurada (AGENTS.md; spec 006, research, revisión del 15-11-2026: con un repositorio privado depende del plan de la cuenta dueña). La prueba negativa del 15-11-2026 confirmó que el CI marca como fallido un cambio con una prueba rota, aunque sin bloquear la integración (spec 006, quickstart, registro).

Las especificaciones 008 (RF-9, RF-11, RF-13) y 009 (RF-10, RNF-D-2) se integraron a `main` el 09-12-2026 con sus pruebas (PR \#26 y PR \#28): TC-07 (reportes) en `test_reportes.py`, TC-08 (ráfaga de 20 publicaciones → 3 aceptadas y 17 con HTTP 429) en `test_limite.py`, TC-10 (advertencias y suspensión) en `test_advertencias.py` y TC-05 (purga) en `test_purga.py`. Todas pasan contra PostGIS en el CI de `main` (corrida 48233026954), con 0 pruebas omitidas: la prueba de la purga de ofertas `oculta`, que se omitía mientras la `0004` no estaba en `main`, ya corre (PR \#28). Las dos están en producción desde el primer release (PR \#35), pero en producción solo se observó la purga: la 008 no se ha recorrido en un navegador (@despliegue).

== Ejecución y cobertura <cobertura>

#guia(
  exige: [Resultados de la suite y cobertura por aplicación, con la fecha y el commit medidos.],
  fuentes: [Log del CI: la cobertura real de la API con integración sale en `gh run view --log` (en local la integración se omite si no hay base de datos). Para la PWA: `npm test -- --coverage`.],
)

#tabla([Resultados de las pruebas automatizadas])[
  #data-table(
    columns: (18%, 16%, 14%, 14%, 14%, 24%),
    header: ([Aplicación], [Pruebas], [Aprobadas], [Cobertura], [Umbral], [Ejecución (fecha, commit)]),
    [API (Pytest)], [235 (0 omitidas)], [235], [96 % con base de datos (869 sentencias, 35 sin cubrir)], [75 % (RNF-M-1)], [CI de `main`, corrida 48233026954, 09-12-2026, commit `7798140`, con la 008 y la 009 integradas],
    [API, referencia anterior], [158], [158], [97 % con base de datos (559 sentencias, 17 sin cubrir). Sin base, en local: 66 %], [75 % (RNF-M-1)], [CI de `main`, corrida 48228892269, 09-12-2026, commit `25835fd`, antes de la 008 y la 009. La cifra sin base es de la medición local del 09-12-2026],
    [PWA (Vitest)], [168], [168], [#pend(body: [Por confirmar (medición): cobertura de la PWA en el commit `7798140`])], [75 % (RNF-M-1)], [Pruebas: CI, corrida 48233026954, commit `7798140`],
    [PWA, referencia anterior], [142], [142], [22,34 % global, con los componentes `.tsx` sin pruebas; módulos de lógica entre 96 y 100 %], [75 % (RNF-M-1)], [Medición local del 09-12-2026, antes de la 008 y del PR \#30, 142 de 142 aprobadas],
  )
] <tab-cobertura>

Las pruebas, las aprobadas y la cobertura de la API salen del registro de las corridas del CI indicadas, con los dos trabajos en verde. La corrida vigente es la 48233026954, sobre el commit `7798140`, el último de `main` con la 008, la 009 y el PR \#30 integrados. La 48228892269 se conserva como referencia anterior a la 008 y la 009. La cobertura de la PWA y la de la API sin base salen de la medición del 09-12-2026, hecha en un computador del equipo (macOS, Python 3.14, Node 26) con `pytest --cov=app` y `vitest run --coverage`, porque el CI no mide la cobertura de la PWA; esa medición es anterior a la 008 y al PR \#30:

- *API: cumple.* En el CI de `main`, con PostGIS y las 235 pruebas, la cobertura total es 96 % (869 sentencias, 35 sin cubrir; corrida 48233026954). Los módulos nuevos tienen su cobertura en las corridas de sus pull requests: `app/control_cuenta.py` 100 % y `app/routers/reportes.py` 91 % en la del PR \#26 (corrida 48230138799, 204 pruebas; spec 008, tasks), y `app/purga.py` 98 % y `app/routers/purga.py` 100 % en la del PR \#28 (spec 009, quickstart §6). La cobertura por módulo de la corrida de `main` no se extrajo: #pend(body: [Por confirmar (medición): cobertura por módulo de la corrida 48233026954]). En la referencia anterior (corrida 48228892269, 158 pruebas, 97 %), `app/identidad.py`, `app/fotos.py`, `app/config.py` y `app/db.py` tenían 100 %; `app/seguridad.py` y `app/routers/auth.py`, 97 %; `app/routers/ofertas.py`, 99 %; `app/routers/consultas.py`, 93 %, y `app/routers/moderacion.py`, 90 %. Esa corrida cerró la cobertura pendiente de `seguridad.py` e `identidad.py` de la 001 (T032). En la medición local del 09-12-2026, sin Docker, las 99 pruebas de integración de entonces se omitieron y el total bajó a 66 %: esa cifra mide solo las pruebas que no necesitan base y no representa la del CI.
- *PWA: cumple en la lógica, en la medición anterior a la 008.* Las 168 pruebas pasaban en el CI de `main` en el commit `7798140`; con el rediseño de ADR-010 son 258, todas aprobadas según el PR \#42. La cobertura se midió el 09-12-2026 con las 142 pruebas de entonces: los cuatro módulos de la captura superan 75 % (`dimensiones.ts`, `comprimir.ts` y `estadoUbicacion.ts` con 100 %; `exif.ts` con 90,54 %), y los demás módulos de lógica quedan entre 96 y 100 %. El total global de 22,34 % incluye los componentes `.tsx`, que no tienen pruebas (@estrategia-pruebas). RNF-M-1 pide la meta para la lógica de negocio y los cálculos, no para el total; qué archivos cuentan como lógica no está fijado y la medición no filtró ninguno. Los módulos que agregaron la 008 y el PR \#30 (`ficha/reportes.ts`, `moderacion/apiRevisiones.ts`, `publicar/aviso.ts` y `pwa/`) no tienen cobertura medida.

La referencia de E3 era 67 % en la API sin las pruebas de integración y 65 % en los módulos de lógica de la PWA (22 % contando los componentes), corrida local del 17-11-2026 (E3, láminas 7 y 8). La compilación de la PWA (`npm run build`) terminó sin errores el 09-12-2026 en la medición local, antes del PR \#30, con un JavaScript principal de 414,30 kB (126,60 kB comprimido), y también en el CI de `7798140`; el PRD no fija una meta de tamaño.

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
    [RNF-R-1], [p95 ≤ 400 ms, radio 5 km, 10 usuarios concurrentes], [k6: 10 VU por 10 min y estrés con 50 VU sobre 150 ofertas sintéticas (TC-13)], [#pend(body: [Por confirmar (medición)])], [Sin medir], [No existen las 150 ofertas sintéticas de la prueba: el único conjunto sintético, `db/seeds/demo.sql` (PR \#31), tiene 23 ofertas, es solo para la base local y no se usó para medir. Diez solicitudes secuenciales a `/ofertas/categorias` (mediana 0,478 s, medición del 09-12-2026) no sustituyen la prueba de carga],
    [RNF-R-2], [Foto ≤ 500 KB], [PoC: peso de la salida por teléfono. Sistema: la API rechaza con 413 lo que supera 500 KB], [PoC: máx. 354 KB (iPhone 13); 298 KB en el iPhone 13 Pro tras ajustar la calidad; 29–80 KB en Android], [Cumple (PoC); control en el servidor], [`docs/poc/resultados.md`, prueba 1; `test_una_foto_de_mas_de_500_kb_responde_413`. Falta la auditoría de 30 cargas en DevTools],
    [RNF-R-3], [BD ≤ 100 MB], [`pg_database_size()` diario], [PoC: tablas de 72 KB como cota], [Sin medir (sistema)], [`docs/poc/resultados.md`, prueba 5. La purga que acota el tamaño corre en producción desde el release \#35 (@limitaciones)],
    [RNF-R-4], [Primera respuesta tras 30 min sin tráfico ≤ 3 s], [Primeras solicitudes tras 30 min sin tráfico (SRS pide 20)], [PoC: p95 2,36 s, p50 1,83 s (n = 10). Sistema: la primera solicitud de una serie a `/health` tardó 2,0 s (n = 1)], [Cumple (PoC); sistema no concluyente], [`docs/poc/datos/arranque_frio.csv`; E2, lámina 7. Medición del 09-12-2026: sin 30 min de inactividad controlada ni 20 muestras],
    [RNF-D-1], [≥ 99 % entre 08:00 y 22:00], [UptimeRobot cada 5 min contra `/health`], [#pend(body: [Por confirmar (medición)])], [Sin medir], [`/health` respondió 200 en producción el 17-11-2026 (spec 006, quickstart, registro)],
    [RNF-D-2], [RPO ≤ 60 min, RTO ≤ 30 min], [`pg_dump` horario a R2 y restauración cronometrada (spec 009, SC-004)], [CI: la copia trae solo `usuario`, `evento_emisor` y `categoria`; restaurada en una base nueva quedan 1, 1 y 7 filas y `oferta` 0. RTO en producción: #pend(body: [Por confirmar (medición): RTO cronometrado con una copia real, spec 009, quickstart §4.4])], [Parcial: construido y probado en el CI; no corre en producción], [Spec 009, quickstart §6; PR \#28 y \#37; ADR-007. El 1 s del CI, sobre una base casi vacía, no es el RTO. Faltan el bucket privado de R2 y sus secretos (T025), y el workflow omite el respaldo con un aviso; luego, la validación en producción (T026)],
    [RNF-S-1], [Solo correo y hash; tokens firmados], [Pruebas de integración sobre el esquema y los logs; revisión de la tabla `usuario` (spec 001, quickstart)], [Seis columnas, hash `$argon2id$`, logs sin correo ni contraseña], [Cumple (sistema)], [`test_registro_guarda_solo_correo_y_hash`; `test_los_logs_no_contienen_correo_password_ni_token`],
    [RNF-S-2], [Máx. 3 publicaciones en 10 min], [20 POST concurrentes → 3 aceptados y 17 HTTP 429 (TC-08)], [3 respuestas 201 y 17 con HTTP 429, contra PostGIS en el CI], [Cumple (CI); desplegado el 09-12-2026, sin probar en producción], [`test_limite.py` (spec 008, SC-003; T008); CI de `main`, corrida 48233026954. La 008 está en producción desde el release \#35],
    [RNF-S-3], [TLS ≥ 1.2 y HSTS; cifrado en reposo], [SSL Labs; documentación de cifrado de Supabase y R2], [#pend(body: [Por confirmar (medición)])], [Sin medir], [La PWA por HTTP redirige a HTTPS (308) y la conexión al pooler va cifrada (spec 006, quickstart, registro)],
    [RNF-S-4], [0 % de fotos con GPS en EXIF], [PoC: exiftool y exifr sobre la salida. Sistema: detector `tieneGpsExif` en cada foto procesada], [PoC: 0 fotos con GPS. Producción: la foto revisada el 17-11-2026 no trae GPS], [Cumple], [`docs/poc/resultados.md`; `exif.test.ts` (TC-01); spec 006, quickstart, registro 1.4],
    [RNF-S-5], [Consultas parametrizadas; campos validados; 0 hallazgos altos], [Semgrep o Snyk en cada PR; OWASP ZAP baseline], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Validación por esquema y texto guardado sin interpretar (`test_el_html_se_guarda_como_texto`); los escáneres no se corrieron],
    [RNF-S-6], [60 consultas/min por IP en el mapa sin cuenta], [—], [—], [No construido], [Adoptado en ADR-003; ninguna especificación lo cubre (spec 008, supuestos)],
    [RNF-U-1], [WCAG 2.1 AA en las 4 vistas principales], [Lighthouse CI ≥ 90 y TalkBack en la tarea principal], [Accesibilidad 1,00 en la portada (Lighthouse 13.7.0, móvil)], [Parcial], [Medición del 09-12-2026. Faltan las otras tres vistas y TalkBack],
    [RNF-U-2], [≥ 80 % publica sin ayuda; mediana ≤ 30 s], [Validación de uso cronometrada (SRS Anexo B.2)], [—], [Sin medir], [Validación no ejecutada (@validacion)],
    [RNF-U-3], [Controles ≥ 48 × 48 px], [Lighthouse «tap targets» y revisión en un teléfono de 6"], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Validación 18 del `quickstart` de la 002, sin registro],
    [RNF-U-4], [SUS ≥ 75], [Cuestionario SUS (SRS Anexo B.3)], [—], [Sin medir], [Validación no ejecutada (@validacion)],
    [RNF-C-1], [Chrome Android y Safari iOS (2 últimas), Firefox Android], [Playwright en tres motores y teléfonos reales], [PoC: compresión y mapa en 6 Android y 2 iPhone. Sistema: solo Chromium (007)], [Parcial], [`docs/poc/resultados.md`; spec 007, quickstart. Sin prueba en teléfonos del sistema final],
    [RNF-C-2], [API REST con GeoJSON], [OpenAPI 3.0 validado contra RFC 7946], [Contratos OpenAPI por especificación; respuesta GeoJSON probada], [Parcial], [`specs/*/contracts/`; `test_responde_geojson_sin_datos_de_la_cuenta`. Sin validación formal contra RFC 7946],
    [RNF-M-1], [Cobertura ≥ 75 %], [Pytest y Vitest con cobertura], [API: 96 % en el CI con base (235 pruebas). PWA: lógica entre 90,54 y 100 % en la medición anterior a la 008], [Cumple], [CI, corrida 48233026954; medición del 09-12-2026 (@tab-cobertura). Cobertura de la PWA tras la 008 y el PR \#30 por medir],
    [RNF-M-2], [0 errores de lint], [Flake8 y ESLint en el CI], [0 errores], [Cumple], [CI de `main`, corrida 48233026954, 09-12-2026, commit `7798140`],
    [RNF-M-3], [Una línea JSON por solicitud con id, ruta, código y latencia; sin datos sensibles], [Pruebas sobre la salida del registro], [Sin correo, token, descripción ni coordenadas en los logs], [Cumple en lo probado], [`app/registro.py`; pruebas de logs de `test_auth.py`, `test_ofertas.py`, `test_consultas.py` y `test_health.py`. No se valida cada línea contra un esquema],
    [RNF-P-1], [Entorno local con Docker Compose en ≤ 15 min], [Arranque en una máquina limpia siguiendo el README], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Probado desde un volumen vacío el 15-11-2026, sin máquina limpia ni tiempo (spec 006, quickstart, registro)],
    [RNF-P-2], [Backend ≤ 512 MB de RAM], [`docker stats` durante la prueba de estrés], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Depende de RNF-R-1],
    [RNF-P-3], [≤ 5 min desde merge hasta producción], [Tres mediciones de merge a despliegue (spec 006, quickstart 2.3–2.5)], [#pend(body: [Por confirmar (medición)])], [Sin medir], [Falta comprobar que Vercel despliega solo al integrar (spec 006, T032)],
  )
] <tab-medicion-rnf>

Resultados de la PoC que respaldan las decisiones de diseño (E2, lámina 7; `docs/poc/resultados.md`), medidos el 19, 22 y 26-10-2026 en siete teléfonos:

- *Compresión y borrado de EXIF*: umbral p95 < 2 s. En el Motorola G20 de gama baja el p95 fue de 860 ms (n = 10); el máximo absoluto, 944 ms, se registró en un Samsung Galaxy A55 (p95 de 776 ms, n = 50); en el iPhone 13 Pro, p95 de 168 ms tras ajustar la calidad. Ninguna salida conservó GPS. Hallazgo para el diseño: Android entrega la foto a Chrome con la ubicación ya borrada, así que la ubicación de la oferta sale de la Geolocation API y no del EXIF (PRD §5.1, RF-2).
- *200 marcadores agrupados en Leaflet*: umbral ≥ 30 FPS. Peor segundo de 52 FPS en un Samsung A55 con animación y de 81 FPS en el Motorola G20 (pantalla de 90 Hz).
- *Arranque en frío* (Vercel y Supabase, n = 10): p95 de 2,36 s frente a 3 s.
- *Egress de Supabase*: 0,64 GB/mes, 13 % de la cuota de 5 GB y bajo el umbral decisivo de 2,5 GB de ADR-004. Es una proyección desde el tamaño medio de 5 respuestas por 1.500 consultas diarias, no tráfico medido durante horas (PRD P-6).

Las cuatro pruebas cumplieron y confirmaron la alternativa ALT-1 con 4,35 puntos. Las desviaciones declaradas son 10 muestras de arranque en frío en vez de 20, el egress proyectado y el respaldo `pg_dump` postergado. Además, la comprobación del 13-11-2026 en un computador (spec 002, research D7) mostró que la compresión ya implementada entrega fotos sin GPS y bajo 500 KB con imágenes sintéticas (el peor caso, 473.648 bytes en 672 ms). No reemplaza la medición en teléfonos, que sigue sin registro para el sistema final.

La medición del 09-12-2026 incluyó dos corridas de Lighthouse 13.7.0 en modo móvil sobre la portada publicada, con valores distintos entre corridas: rendimiento de 0,78 y 0,90, LCP de 4,8 s y 3,4 s, TBT de 0 ms en ambas y CLS de 0,005. El PRD no fija una meta de LCP; las metas de rendimiento del §6.1 son de la API. Lighthouse 13 ya no evalúa la categoría PWA, así que la instalabilidad no tiene puntuación; la inspección de esa misma medición encontró que la PWA publicada no era instalable, un defecto corregido después en `main` (@limitaciones).

La aplicación CI-1 tiene su propia verificación automatizada: la distancia de Haversine que muestra la lista se compara contra `ST_Distance` de PostGIS 3.3.7 a 300 m, 1,2 km y 4,8 km, con tolerancia de 0,5 % (`haversine.test.ts`). E3 informó un error máximo de 0,20 % (E3, lámina 6). La comparación de tiempos de consulta con y sin índice GiST a 10², 10³ y 10⁴ ofertas queda #pend(body: [Por confirmar (medición)]).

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

No se ejecutó ninguna de las dos instancias. La validación del concepto de la semana 10, la encuesta y la observación de locales no tienen resultados en los documentos del proyecto (PRD §1.3, EV-3 y EV-4; P-18). La validación de uso se planificó para la semana 13 y luego se trasladó a un compromiso posterior a E3 (PRD §14.2; plan de desarrollo, recorte 3); al 09-12-2026 no se había ejecutado (PRD §14.4).

Las causas registradas son de calendario: el desarrollo empezó una semana antes de E3 (E3, lámina 10), la validación dependía del despliegue público (plan de desarrollo §1) y el tiempo posterior a E3 no alcanzó para completar el alcance comprometido (PRD §15, C-17). Además falta una condición previa que el riesgo R-3 anticipaba: sin ofertas sembradas, el mapa que vería un participante estaría vacío (PRD §12, R-3). El conjunto de demostración del PR \#31 (`db/seeds/demo.sql`: 3 cuentas, 20 ofertas aprobadas y 3 pendientes, con 7 fotos WebP generadas con IA, sin personas ni marcas) resuelve eso solo en la base local, verificado el 09-12-2026 en PostgreSQL 18.7 con PostGIS 3.7.0; por diseño nunca se carga en Supabase, así que en producción el mapa seguiría dependiendo de ofertas reales.

Si la validación de uso se ejecuta antes de E5 y con qué fecha: #pend(body: [Por confirmar (equipo)]).

=== Resultados y análisis

No hay resultados que analizar. Lo que sí se puede concluir es qué queda sin respaldo por no haber validado:

- *RNF-U-2 y RNF-U-4* quedan sin verificar: no se sabe si una persona del perfil publica sin ayuda en 30 s ni cómo califica la usabilidad.
- *La evidencia primaria del problema* sigue como hipótesis (EV-3, EV-4). La única cifra sobre precios es del SERNAC y se midió en la Región Metropolitana @sernac-2021. La observación C1 de la corrección de E1 sigue abierta por esta razón (PRD §16.1).
- *La cadena de dimensionamiento* (2 % de adopción, DAU/MAU = 0,2, la mitad de los DAU publica) no se contrastó; todas sus cifras salvo el egress son hipótesis (PRD §2.3, §13.1).
- *El riesgo R-3* (validación sin voluntarios o con el mapa vacío) se materializó (@riesgos).

Las mediciones de la PoC y las pruebas automatizadas verifican que el sistema hace lo que su especificación dice; no reemplazan la validación, que pregunta si eso es lo que las personas necesitan. Esa pregunta queda abierta en este informe.

== Matriz de trazabilidad <trazabilidad>

#guia(
  criterio: [C7 · 12 %: «matriz de trazabilidad requisito ↔ prueba ↔ componente ↔ estado completa».],
  exige: [Matriz de trazabilidad (enunciado §6, E4). Una fila por RF y por RNF; el estado debe coincidir con lo demostrado en E5.],
  fuentes: [@tab-rf, @tab-rnf, @tab-componentes; nombres de las pruebas en `apps/*/tests` y `*.test.ts`.],
)

La matriz cruza cada requisito con su prueba o medición, el componente que lo implementa (@tab-componentes) y el estado al 09-12-2026. Los casos TC-n son los del plan de verificación del SRS (§10). «Construido» significa que el código está en `main` y sus pruebas automatizadas pasan en el CI; «desplegado», que llegó a producción con el despliegue del 17-11-2026 o con los releases del 09-12-2026 (PR \#35 y \#45) (@despliegue). Las validaciones manuales o en teléfonos que faltan se indican en la columna «Resultado».

#tabla([Matriz de trazabilidad])[
  #data-table(
    columns: (12%, 30%, 25%, 18%, 15%),
    header: ([Requisito], [Prueba o medición], [Componente], [Resultado], [Estado]),
    [RF-1], [TC-01: `comprimir.test.ts`, `dimensiones.test.ts`, `exif.test.ts`; `test_fotos.py`; 413 y 415 en `test_ofertas.py`; PoC, prueba 1], [PWA `src/captura/`; API `app/fotos.py`], [CI en verde; PoC cumple. Validaciones 12 a 18 en teléfonos sin registro (spec 002)], [Construido],
    [RF-2], [TC-03: `estadoUbicacion.test.ts`; validaciones 6 a 10 y 17 de la spec 002], [PWA `src/captura/`], [CI en verde; recorridos manuales sin registro], [Construido],
    [RF-3], [TC-02: `test_ofertas.py`; `validar.test.ts`, `areaServicio.test.ts`, `borrador.test.ts`, `publicar/api.test.ts`; registro 1.3 de la spec 006], [API `app/routers/ofertas.py`; PWA `src/publicar/`], [CI en verde; dos ofertas publicadas en producción el 17-11-2026. «Visible ≤ 5 s» sin método (P-23)], [Construido],
    [RF-4], [TC-04: `test_consultas.py`; `mapa/api.test.ts`, `proveedorTeselas.test.ts`; PoC, prueba 2], [API `app/routers/consultas.py`; PWA `src/mapa/`], [CI en verde; PoC ≥ 30 FPS. Clúster de 8 (spec 005, escenario 3) sin registro], [Construido],
    [RF-5], [TC-04 y CI-1: `haversine.test.ts` contra PostGIS; orden en `test_consultas.py`], [API `app/routers/consultas.py`; PWA `src/mapa/`], [CI en verde; error ≤ 0,5 % (máx. 0,20 %, E3 L6)], [Construido],
    [RF-6], [TC-04 (filtros): `mapa/filtros.test.ts`; el hook `useOfertasCercanas`, que lleva el radio a la API, sin prueba (no hay jsdom)], [PWA `src/mapa/filtros.ts`, `useFiltros.ts`, `BarraFiltros.tsx` (ADR-010, PR \#42)], [Vitest 258 de 258 en el PR \#42; recorrido en local a 375 px; en producción, `POST /ofertas/cercanas` con `radio_km` 3 responde 200], [Desplegado (PR \#45)],
    [RF-7], [TC-11: detalle en `test_consultas.py`; `ficha/*.test.ts`; recorrido en navegador (spec 007, quickstart)], [API `app/routers/consultas.py`; PWA `src/ficha/`], [CI en verde; 9 de 10 escenarios observados el 09-12-2026; «Ir al local» sin probar en teléfonos], [Construido; desplegado],
    [RF-8], [TC-06 (spec 010, SC-002): `test_confirmaciones.py` (23 en el CI del PR \#38); `ficha/confirmaciones.test.ts`], [API `app/routers/confirmaciones.py`; PWA `src/ficha/Confirmar.tsx`], [CI en verde (corrida 48248817474). Recorrido en local con la interfaz rediseñada (PR \#42); T008 sin marcar. En producción responde 404 y 401 sin sesión], [Desplegado (PR \#45)],
    [RF-9], [TC-07 (spec 008, SC-001, SC-002): `test_reportes.py` (21); revisión del moderador en `test_advertencias.py`; `ficha/reportes.test.ts`, `moderacion/apiRevisiones.test.ts`], [API `app/routers/reportes.py`; PWA `src/ficha/Reportar.tsx`, `src/moderacion/Revisiones.tsx`; migración `0004`], [CI en verde (corrida 48233026954). Recorrido en navegador sin hacer (T018). La `0004` está aplicada en Supabase], [Construido; desplegado],
    [RF-10], [TC-05 (spec 009, SC-001, SC-002): `test_purga.py` (27); exclusión de vencidas en `test_consultas.py` y `test_moderacion.py`; paso de purga del workflow probado contra un servidor falso], [API `app/purga.py`, `app/routers/purga.py`, `app/fotos.py`; `.github/workflows/purga-respaldo.yml`; cron de `apps/api/vercel.json`], [CI en verde, 0 omitidas. En producción, la primera purga (a mano) borró 7 ofertas vencidas y sus 7 fotos (ejecución 48236956631); falta la validación (T026)], [Construido; desplegado],
    [RF-11], [TC-08 (spec 008, SC-003): `test_limite.py` (11)], [API `app/control_cuenta.py`, `app/routers/ofertas.py`], [CI en verde: 20 concurrentes → 3 aceptadas y 17 con 429], [Construido; desplegado],
    [RF-12], [TC-12: `mapa/filtros.test.ts` (texto, tildes y combinación con la categoría)], [PWA `src/mapa/filtros.ts` (ADR-010, PR \#42)], [Vitest 258 de 258 en el PR \#42], [Desplegado (PR \#45)],
    [RF-13], [TC-10 (spec 008, SC-004, SC-005, SC-007): `test_advertencias.py` (18); 403 a la cuenta suspendida en `test_ofertas.py` y `test_limite.py`; `publicar/aviso.test.ts`], [API `app/control_cuenta.py`, `app/identidad.py`, `app/routers/auth.py`, `app/routers/reportes.py`; PWA `src/publicar/AvisoCuenta.tsx`], [CI en verde. Recorrido en navegador sin hacer (T018); duración de la suspensión del moderador por confirmar (spec 008, D5)], [Construido; desplegado],
    [RF-14], [TC-09: `test_auth.py`, `test_identidad.py`, `test_seguridad.py`; `sesion/*.test.ts`], [API `app/routers/auth.py`, `app/seguridad.py`, `app/identidad.py`; PWA `src/sesion/`], [CI en verde; `/auth/yo` sin sesión responde 401 en producción (spec 006, registro)], [Construido],
    [RF-15], [`test_moderacion.py`; `moderacion/*.test.ts`], [API `app/routers/moderacion.py`; PWA `src/moderacion/`], [CI en verde; recorrido de la spec 004 sin registro], [Construido],
    [RNF-R-1], [TC-13 (k6)], [API, BD], [Sin medir], [Pendiente],
    [RNF-R-2], [PoC, prueba 1; 413 en `test_ofertas.py`], [PWA `src/captura/`; API], [Cumple (PoC)], [Verificado (PoC)],
    [RNF-R-3], [`pg_database_size()`], [BD], [Sin medir], [Pendiente],
    [RNF-R-4], [TC-13; PoC, prueba 3], [API, BD], [Cumple (PoC); sistema no concluyente (n = 1)], [Verificado (PoC)],
    [RNF-D-1], [TC-15 (UptimeRobot)], [API `/health`], [Sin medir], [Pendiente],
    [RNF-D-2], [TC-15 (restauración); spec 009, SC-003, SC-004: paso «Respaldo y restauración» del CI], [`db/respaldo/respaldar.sh`, `restaurar.sh`; `.github/workflows/purga-respaldo.yml`], [Copia y restauración correctas en el CI; RPO y RTO sin medir en producción], [Parcial],
    [RNF-S-1], [TC-09; `test_auth.py`], [API, BD], [Cumple], [Verificado],
    [RNF-S-2], [TC-08: `test_limite.py`], [API `app/control_cuenta.py`, `app/routers/ofertas.py`], [Cumple en el CI; desplegado el 09-12-2026], [Verificado (CI)],
    [RNF-S-3], [TC-16 (SSL Labs)], [Vercel, Supabase, R2], [Sin medir], [Pendiente],
    [RNF-S-4], [TC-01; PoC; registro 1.4 de la spec 006], [PWA `src/captura/`], [Cumple], [Verificado],
    [RNF-S-5], [TC-16 (Semgrep, ZAP)], [API], [Sin medir], [Pendiente],
    [RNF-S-6], [—], [—], [—], [No construido],
    [RNF-U-1], [TC-14 (Lighthouse)], [PWA], [Accesibilidad 1,00 solo en la portada], [Parcial],
    [RNF-U-2], [TC-19 (validación de uso)], [PWA], [No ejecutada], [Pendiente],
    [RNF-U-3], [TC-14], [PWA], [Sin medir], [Pendiente],
    [RNF-U-4], [TC-19 (SUS)], [PWA], [No ejecutada], [Pendiente],
    [RNF-C-1], [TC-17 (Playwright)], [PWA], [Parcial: PoC en teléfonos; sistema solo en Chromium], [Parcial],
    [RNF-C-2], [TC-17 (OpenAPI, GeoJSON)], [API], [Parcial: contratos y respuesta GeoJSON probada], [Parcial],
    [RNF-M-1], [TC-18 (cobertura)], [API, PWA], [API 96 % en el CI; PWA cumple en la lógica (medición anterior a la 008)], [Verificado],
    [RNF-M-2], [TC-18 (lint en el CI)], [API, PWA], [0 errores], [Verificado],
    [RNF-M-3], [TC-18; pruebas de logs], [API `app/registro.py`], [Cumple en lo probado], [Verificado],
    [RNF-P-1], [TC-18 (máquina limpia)], [`docker-compose.yml`], [Sin medir], [Pendiente],
    [RNF-P-2], [TC-18 (`docker stats`)], [API], [Sin medir], [Pendiente],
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

El repositorio no tiene issues abiertos (consulta del 09-12-2026); los defectos y limitaciones están registrados en el PRD y en las especificaciones. Se ordenan por gravedad.

*Incumplimientos de restricciones del proyecto*

+ *La purga en producción depende de ejecuciones que no se han observado* (PRD §15, C-15). Corre en producción desde el release \#35: la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, `quickstart.md` §6). Primera ejecución programada: #pend(body: [Por confirmar]). Si no corre, se incumple el límite de 25 h de la constitución (principio IV) y de la restricción de sustentabilidad. Además, la purga depende de GitHub Actions: si la cuota de minutos se agota o GitHub salta ejecuciones más de unos 30 min seguidos, una oferta puede pasar de las 25 h, con el cron diario de Vercel como cota de unas 48 h (spec 009, research D6; @despliegue).
+ *No hay respaldo de la base en producción* (RNF-D-2; R-14). Supabase Free no respalda (ADR-001). El `pg_dump` horario de la 009 está construido y su copia y restauración pasan en el CI, pero falta el bucket privado de R2 y sus secretos: el workflow omite el respaldo con un aviso desde el PR \#37, no se ha hecho ninguna copia real y el RTO no se ha medido (spec 009, quickstart §4 y §6).
+ *La política de privacidad y los términos no tienen texto.* `Privacidad.tsx` y `Terminos.tsx` muestran «Texto por redactar», aunque el registro exige aceptarlos (`test_registro_sin_aceptar_los_terminos_responde_422`) y la Ley 21.719 rige desde el 01-12-2026 (PRD §14.4). La propuesta de texto del PR \#25 no está integrada. Su efecto legal se analiza en @etica.

*Funcionalidad Must sin cerrar*

4. RF-9, RF-11 y RF-13 (spec 008) están en producción desde el release \#35, con la `0004` aplicada, pero el recorrido manual de la 008 en un navegador no se hizo (T018) y su funcionamiento en producción no se ha observado.
+ RNF-S-6 (60 consultas/min por IP) está adoptado en ADR-003, pero ninguna especificación lo cubre.
+ La baja de cuenta que promete el SRS §5.3 existe solo en la API (`DELETE /auth/cuenta`, spec 011, PR \#39, integrada el 09-12-2026): la pantalla para pedirla (`/cuenta`) llegó a `main` con el rediseño de ADR-010 (PR \#42), y las dos están en producción desde el segundo release (PR \#45, 09-12-2026), sin recorrido con sesión. El recorrido en local del PR \#42 no probó el 503 cuando falla R2. Quedan por confirmar la baja de la última cuenta moderadora, el re-registro tras una suspensión y la retención de la cuenta en los respaldos de 7 días (PRD P-44 a P-46). No hay verificación de correo ni recuperación de contraseña (P-31, abierta).
+ No hay borrador sin conexión (RF-3 EX-3): el borrador vive en memoria y se pierde al recargar (PRD §13.3, decisión D10 de la 003). Con la PWA instalable se suma un caso: si sale una versión nueva mientras hay un borrador a medias y la persona pasa a una pantalla de consulta, la recarga lo borra (PR \#30, riesgo conocido).

*Defectos y riesgos abiertos del código*

8. Con `R2_ENDPOINT_URL` mal escrita, publicar responde 500 y no el 503 de los demás fallos de almacenamiento (spec 003, tasks T026; plan de desarrollo). Si está corregido: #pend(body: [Por confirmar (equipo)]).
+ Las fotos de ofertas pendientes y rechazadas siguen accesibles por su dirección pública para quien conozca la clave aleatoria de 128 bits (spec 004, research D7; P-9, provisional). La purga de la 009 las borra a más tardar a las 24 h 30 min, más el atraso del cron; corre en producción desde el release \#35 (09-12-2026).
+ Un moderador puede aprobar una oferta que publicó él mismo; queda en `revisado_por`, pero la decisión es provisional (spec 004, research D5).
+ El área de servicio es un rectángulo Tomé–Lota con límites aproximados, no comprobados sobre OpenStreetMap (spec 003, T025; P-24).
+ El moderador no recibe aviso de ofertas pendientes y los turnos no están definidos (P-1, P-32): la meta de una mediana de espera de 15 min (R-15) depende de que alguien abra la cola.
+ *Restaurar no revierte la advertencia* (spec 008, research D5). Cuando el moderador restaura una oferta ocultada por contenido inapropiado, ese reporte deja de contar para el umbral de 3 y para RB-7. Pero si fue el tercer reporte, la advertencia que se registró al ocultarla queda: `evento_emisor` no guarda a qué oferta corresponde (PRD §8), así que no hay cómo identificarla. Una cuenta puede acercarse a una suspensión por un reporte que el moderador desestimó.
+ La duración de la suspensión que decide el moderador quedó en 7 días, igual que P-13, sin decisión del equipo (spec 008, research D5). El PRD §5.1 (RF-9, FA-1) contradice a RB-5 y P-34 (§13.5) sobre quién suspende; la 008 siguió el §13.5 y el §5.1 sigue sin corregir.

*Defectos encontrados y corregidos durante la verificación*

- *Interbloqueo entre reportes concurrentes de la 008* (spec 008, research D3; PR \#26). Síntoma: en la revisión independiente del pull request, el CI falló en 2 de 4 corridas con `DeadlockDetected` en `test_advertencias_concurrentes_no_se_saltan_la_suspension`. Causa: el reporte actualizaba la oferta con dos `UPDATE`, y el segundo volvía a revisar la clave foránea `oferta.user_id` (PostgreSQL no omite esa revisión cuando la fila ya la modificó la misma transacción), con lo que tomaba `for key share` sobre la fila `usuario` del autor. Dos reportes concurrentes de ofertas del mismo autor quedaban cada uno con ese bloqueo sobre la cuenta y esperando el `for update` que el otro le impedía tomar. Corrección: un solo `UPDATE … RETURNING` de la oferta, que no cambia la clave foránea y no la revisa, y el bloqueo de la cuenta con `for no key update`, que no choca con `for key share`; según el revisor, cada cambio basta por sí solo. La publicación (RF-11) usa el mismo bloqueo. Verificación: una prueba de regresión con 5 ofertas del mismo autor reportadas en paralelo, y después 3 corridas seguidas del CI en verde con 208 pruebas. Lo detectaron las pruebas de concurrencia contra una base real; una prueba sin base no lo habría mostrado.
- *La PWA publicada no era instalable.* La inspección de la medición del 09-12-2026, hecha sobre producción, encontró que el manifiesto tenía `"icons": []`, que el código no registraba un service worker y que `/sw.js` devolvía el HTML de la aplicación (@medicion-rnf). El PR \#30 lo corrigió en `main`: íconos de 192 y 512 px, uno maskable y el `apple-touch-icon`; manifiesto y service worker con vite-plugin-pwa 2.0.0, que precachea solo el shell (13 entradas) y no intercepta la API, las fotos ni las teselas, así que no guarda datos personales ni la posición; y un `vercel.json` cuyo rewrite ya no tapa `sw.js` ni el manifiesto. Se verificó en local con Chrome 158 sin interfaz contra `vite preview`: `getInstallabilityErrors` devolvió una lista vacía y el service worker quedó activo (PR \#30). Se desplegó con el primer release (PR \#35, 09-12-2026): producción sirve `sw.js` como JavaScript y el manifiesto con 3 íconos y `display: standalone` (spec 006, `quickstart.md`, registro). Falta probar la instalación en teléfonos Android y iPhone, que es lo que el PRD promete (§1.1).

*Límites de la verificación*

15. La validación con usuarios no se ejecutó (@validacion). Los datos sintéticos de demostración (PR \#31) existen desde el 09-12-2026 y se verificaron en una base local, pero no se usaron para ninguna medición de RNF ni para validar con usuarios, y los comandos `docker compose` que los cargan no se ejecutaron.
+ Ninguna funcionalidad del sistema final se probó en teléfonos reales con registro: las validaciones 12 a 18 de la 002, T017 de la 004, el escenario 7 de la 007 y la instalación de la PWA siguen pendientes (`specs/README.md`; PR \#30). Las únicas mediciones en teléfonos son las de la PoC.
+ No hay pruebas de componentes ni extremo a extremo en el CI; el recorrido de la 007 usó un script fuera del repositorio, y el de la 008 no se hizo.
+ Las mediciones del sistema final que faltan (k6, Lighthouse en las cuatro vistas, disponibilidad, TLS, escáneres de seguridad, tiempo de despliegue, entorno local en máquina limpia, RTO del respaldo, minutos reales de la purga) están pendientes (@tab-medicion-rnf). El entorno local con Docker Compose no se pudo medir el 09-12-2026 porque la máquina no tenía Docker. La cobertura de la PWA no se ha medido después de la 008 y del PR \#30.
+ `main` no está protegida y falta comprobar que Vercel despliega solo al integrar cuando integra alguien que no es dueño de la cuenta (spec 006, T032).

Juicio de ingeniería: en `main` están construidos los 12 RF Must, con 235 pruebas de la API que corren contra una base PostGIS real y 168 de la PWA (258 desde el rediseño, PR \#42), y las decisiones de arquitectura que los sostienen se midieron en la PoC. Desde el primer release (09-12-2026) los 12 están en producción y la purga corre allí. Eso basta para una demostración, no para un piloto con personas reales. Antes de abrirlo hacen falta, como mínimo, el respaldo en producción (bucket privado de R2 y sus secretos), la validación en producción de la purga y del respaldo, y el texto de la política de privacidad y los términos. Sin la validación con usuarios, el informe no puede afirmar que el producto resuelve el problema; solo que implementa su especificación.
