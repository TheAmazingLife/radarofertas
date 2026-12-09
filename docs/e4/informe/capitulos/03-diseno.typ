#import "../e4.typ": *
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge


= Requisitos, restricciones y diseño <diseno>

== Requisitos funcionales finales <rf-finales>

#guia(
  criterio: [C2 · 8 % (KPI 2.1): «RF y RNF finales, verificables». En desarrollo si «los requisitos finales no coinciden con lo construido».],
  exige: [Requisitos finales con priorización (enunciado §6, E4; §4.1, actividad 2: atómicos, priorizados y verificables).],
  fuentes: [PRD §5 y §5.1 (flujos alternos), §4.2 (Must). *Observación abierta de E1* (PRD §16.1, R1-C3): RF-13 y RF-14 son Must y no tienen detalle; falta también el de RF-15 (aprobación). El estado de cada RF se cruza con @trazabilidad.],
)

La especificación final tiene 15 requisitos funcionales: 12 _Must_ (los 11 del SRS de E1 más RF-15, que agregó la E2) y 3 _Should_. La @tab-rf los enuncia con el criterio de aceptación vigente del PRD (PRD §5), que es el que usan las especificaciones de `specs/`, y con su estado en `main` al 09-12-2026 (PRD §14.4; para lo integrado ese día, las especificaciones 008 y 009 y los PR \#26 y \#28). El cruce con las pruebas está en @trazabilidad.

Al cierre, los 12 _Must_ están construidos en `main` y probados en el CI. RF-9, RF-11 y RF-13 (especificación 008, PR \#26) y RF-10 (especificación 009, PR \#28) eran backlog documentado al 07-12-2026 (PRD §14.4, C-17) y se integraron el 09-12-2026; con ellos, el CI de `main` pasa 235 pruebas de la API (corrida del commit `7798140`). Los 12 _Must_ están en producción desde el primer release (PR \#35, 09-12-2026), salvo el respaldo horario, que no corre por falta del bucket de R2 (@alcance). El recorrido manual de la 008 en un navegador: #pend(body: [Por confirmar (T018 de la 008: no se ha recorrido en un navegador)]). De los _Should_ (especificación 010), RF-8 se integró a `main` el mismo 09-12-2026 (PR \#38), y RF-6 y RF-12 el mismo día, construidos en el cliente con el rediseño de ADR-010 (PR \#42; PRD §14.4, C-20, C-23). Los tres están en producción desde el segundo release (PR \#45, 09-12-2026).

#tabla([Requisitos funcionales finales])[
  #data-table(
    columns: (7%, 19%, 7%, 49%, 18%),
    header: ([ID], [Requisito], [MoSCoW], [Criterio de aceptación (PRD §5)], [Estado en `main`]),
    [RF-1], [Captura y compresión de la foto en el cliente], [M], [Dada una foto de 4,5 MB, al cargarla se procesa en el cliente: lado mayor ≤ 1280 px, WebP en Android o JPEG en iPhone, ≤ 500 KB y sin etiquetas EXIF de GPS], [Construido (002)],
    [RF-2], [Geolocalización y ajuste manual del pin], [M], [Con GPS activo, en ≤ 5 s el pin queda en la posición del dispositivo y se muestra el radio de precisión; si es peor que 50 m se avisa para ajustar el pin], [Construido (002)],
    [RF-3], [Publicación estructurada], [M], [Con foto y pin válidos y sesión activa, la API responde 201 y la oferta queda `pendiente`; una vez aprobada aparece en el mapa de otro cliente en ≤ 5 s, contados desde la recarga (P-36). `expires_at` = `created_at` + 24 h], [Construido (003)],
    [RF-4], [Mapa con agrupación de marcadores, sin cuenta], [M], [Con 8 ofertas aprobadas a < 50 m entre sí, en zoom 14 se ve un clúster con el número 8; al tocarlo se ven los 8 pines. Solo se muestran ofertas `aprobada`], [Construido (005)],
    [RF-5], [Lista ordenada por cercanía, sin cuenta], [M], [Con ofertas a 300 m, 1,2 km y 4,8 km, la lista aparece en ese orden y la distancia difiere ≤ 0,5 % de la geodésica de referencia], [Construido (005)],
    [RF-6], [Filtros por categoría y radio], [S], [Con radio de 1 km se excluyen todas las ofertas más lejanas. Radios de 1, 3, 5 y 10 km; también por categoría], [Construido en el cliente (ADR-010, PR \#42); desplegado con el segundo release (PR \#45, 09-12-2026)],
    [RF-7], [Ficha de detalle y ruta al local], [M], [Oferta publicada hace 3 h: la ficha muestra «hace 3 h» y «quedan 21 h»; «Ir al local» abre la aplicación de navegación con las coordenadas], [Construido (007); desplegado el 09-12-2026],
    [RF-8], [Confirmación «Sigue disponible»], [S], [El contador sube en 1; un segundo voto de la misma cuenta se rechaza], [Construido (010), en `main` desde el 09-12-2026, con interfaz rediseñada (PR \#42); desplegado con el segundo release (PR \#45, 09-12-2026)],
    [RF-9], [Reporte y ocultamiento], [M], [Con 2 reportes, un tercer usuario distinto reporta y la oferta deja de aparecer en cualquier consulta (estado `oculta`). Motivos: agotada, precio falso, spam, contenido inapropiado], [Construido (008); desplegado el 09-12-2026],
    [RF-10], [Caducidad automática (24 h) y purga], [M], [Una oferta con 24 h y 1 s no aparece en ninguna respuesta; 1 h después su foto y sus registros ya no existen. Pendientes y rechazadas se purgan igual], [Construido: filtro en las consultas y purga cada 30 min (009); en producción desde el 09-12-2026],
    [RF-11], [Límite de publicaciones por cuenta], [M], [Con 3 publicaciones en los últimos 10 min, la cuarta recibe HTTP 429 con el tiempo restante; pasada la ventana desde la primera, se acepta. Cuenta suspendida: HTTP 403], [Construido: 403 (001) y 429 con `Retry-After` (008); el 429, desplegado el 09-12-2026],
    [RF-12], [Búsqueda por texto], [S], [Buscando «leche» solo se listan las ofertas con «leche» en la descripción, ordenadas por distancia; combinable con RF-6], [Construido en el cliente (ADR-010, PR \#42); desplegado con el segundo release (PR \#45, 09-12-2026)],
    [RF-13], [Advertencias y suspensión], [M], [Con 2 ofertas propias ocultadas por reportes en las últimas 24 h, al ocultarse una tercera se suspende la capacidad de publicar por 7 días. Los reportes «agotada» no suman advertencia (RB-7). Detalle en la @tab-rf-detalle], [Construido (008); desplegado el 09-12-2026],
    [RF-14], [Registro e inicio de sesión], [M], [Con correo y contraseña válidos se crea la cuenta y se abre una sesión autenticada. Detalle en la @tab-rf-detalle], [Construido (001)],
    [RF-15], [Aprobación previa por un moderador], [M], [La oferta nace `pendiente`; el moderador ve la cola por antigüedad y aprueba o rechaza; se registra quién y cuándo. El mapa y la lista solo devuelven `aprobada`. Detalle en la @tab-rf-detalle], [Construido (004)],
    [—], [Mapa sin conexión, modo oscuro, búsqueda por dirección, distinción de ofertas muy confirmadas, dominio propio], [C], [Sin criterio de aceptación: quedan fuera del alcance y solo entraban con holgura entre las semanas 14 y 16 (PRD §4.3; SRS §9.1)], [No construido],
  )
] <tab-rf>

Quedan fuera del proyecto (_Won't_, PRD §4.3): bloqueo por huella de dispositivo, pagos, reserva de stock, notificaciones por proximidad, apps nativas en tiendas, panel para comerciantes, comparación de precios de comercio electrónico, histórico indefinido de precios y federación de identidad.

*Flujos alternos y excepciones.* Los RF _Must_ incluyen los flujos alternos del SRS §3.2, recogidos en el PRD §5.1. Los que cambian el comportamiento visible son: elegir la foto desde la galería y rechazar archivos corruptos o HEIC sin decodificador (RF-1); con el permiso de ubicación denegado o sin posición a los 5 s, centrar el mapa en la Plaza de la Independencia y exigir el pin manual (RF-2); coordenadas fuera del rectángulo Tomé–Lota → HTTP 422, campo faltante → error en español, y reintento sin duplicar con el mismo `id` (RF-3; PRD §13.3, decisiones D7 y D9 de la 003); sin ofertas cerca → «No hay ofertas cerca» (RF-4); sin GPS, distancias desde el centro predefinido (RF-5); oferta vencida u oculta con la ficha abierta → «Esta oferta ya no está disponible» (RF-7); reporte duplicado rechazado y contador atómico ante reportes simultáneos (RF-9); y reintento del borrado de una foto con alerta al tercer fallo (RF-10; la 009 avisa cuando una oferta sigue en la base 40 min después de vencer, lo que puede ocurrir ya en el segundo fallo: spec 009, `research.md` D8). El borrador sin conexión (RF-3 EX-3) quedó fuera: el borrador vive en memoria mientras la página esté abierta (PRD §13.3, D10).

*Detalle de RF-13, RF-14 y RF-15.* La corrección de E1 observó que RF-13 y RF-14 eran _Must_ sin bloque de detalle (PRD §16.1, R1-C3); RF-15 tampoco lo tenía porque nació en E2. La @tab-rf-detalle lo completa con las decisiones posteriores del PRD (§7, §13.3 y §13.5) y las especificaciones 001, 004 y 008, que lo implementan. El PRD §5.1 (RF-9, FA-1) todavía dice que un segundo reporte que ratifica suspende a quien publicó; la 008 siguió RB-5 y P-34 (§13.5), que rigen sobre el resto, y la suspensión por contenido inapropiado la decide un moderador (spec 008, `research.md` D5). Esa suspensión dura 7 días, como P-13: #pend(body: [Por confirmar (equipo): duración de la suspensión que decide el moderador; spec 008, `research.md` D5]).

#tabla([Detalle de los requisitos RF-14, RF-15 y RF-13])[
  #data-table(
    columns: (13%, 29%, 29%, 29%),
    size: 8pt,
    header: ([Elemento], [RF-14 · Registro e inicio de sesión], [RF-15 · Aprobación previa], [RF-13 · Advertencias y suspensión]),
    [Actores], [Quien publica, confirma, reporta o modera. El explorador no necesita cuenta (ADR-003)], [Moderador: cuenta con rol `moderador`, asignado en la base de datos; en el piloto, integrantes del equipo por turnos (P-1)], [Sistema; la cuenta que publicó (afectada); moderador cuando el reporte es por contenido inapropiado (P-34)],
    [Precondición], [Correo no registrado, sin distinguir mayúsculas], [Sesión con rol `moderador` y estado `activo`; ofertas `pendiente` no vencidas], [Una oferta propia pasa a `oculta` por reportes (RF-9)],
    [Flujo principal], [1\. Ingresa correo y contraseña (≥ 8 caracteres) y acepta los términos y la política de privacidad. 2. La API guarda solo correo, hash Argon2id, rol `usuario`, estado `activo` y fecha. 3. Queda con sesión abierta (JWT de 7 días, P-10). Inicio y cierre de sesión con el mismo correo y contraseña], [1\. Abre la cola (`GET /moderacion/cola`): pendientes vigentes, de la más antigua a la más nueva, con foto, descripción, categoría, ubicación y antigüedad, sin datos de quien publicó. 2. Revisa con los criterios de rechazo: rostros o patentes (R-4), spam (R-2), medicamentos con receta (RB-10). 3. Aprueba o rechaza (`POST …/aprobar` o `…/rechazar`); se registran `revisado_por` y `revisado_at`], [1\. Si algún reporte de la oferta ocultada no es «agotada», suma una advertencia en `evento_emisor`. 2. Con 2 advertencias en una ventana deslizante de 24 h (P-12), aviso en la aplicación (P-33). 3. Con la tercera, la cuenta no puede publicar durante 7 días (P-13). 4. Al cumplirse el plazo, la suspensión se levanta sola],
    [Alternos y excepciones], [Correo ya registrado: no se crea otra cuenta y se sugiere iniciar sesión. Sin aceptar términos, o correo o contraseña inválidos: no se crea e indica el campo. Credenciales incorrectas: mensaje genérico, sin revelar si el correo existe. Token vencido o adulterado: rechazo. Cuenta suspendida con sesión vigente: 403 al publicar, porque el estado se lee en cada solicitud], [Cola vacía: mensaje que lo indica. Dos moderadores a la vez: gana el primero y el segundo recibe 409 (D3). Oferta ya revisada o vencida: no se revisa. Sin rol `moderador`: rechazo y sin acceso visible a la cola. El rechazo no registra motivo, no se informa y no suma advertencia (P-33)], [Ocultada solo por reportes «agotada»: sin advertencia (RB-7). Reporte por contenido inapropiado: oculta de inmediato, pero la suspensión espera la revisión de un moderador (RB-5 modificada, P-34). Reportes simultáneos: contador atómico. Cuenta suspendida que intenta publicar: HTTP 403],
    [Postcondición], [La cuenta tiene solo cinco datos (RNF-S-1)], [Solo las ofertas `aprobada` aparecen en mapa, lista y ficha (RB-9)], [Eventos de advertencia y suspensión en `evento_emisor`, retenidos 90 días (P-14)],
    [Criterios verificables], [100 % de las cuentas con solo los cinco datos y sin contraseña en claro; 100 % de publicaciones de cuentas suspendidas rechazadas; 100 % de tokens vencidos o adulterados rechazados (001, SC-001, SC-003, SC-004)], [100 % de las ofertas del mapa aprobadas por un moderador; 100 % de revisiones sin rol rechazadas; 100 % de revisiones con quién y cuándo (004, SC-001, SC-003, SC-004)], [Tres ofertas ocultadas por reportes que no son «agotada» → suspensión y 403; ocultadas solo por «agotada» → 0 advertencias; levantamiento a los 7 días sin intervención (008, SC-004, SC-005, SC-007)],
    [Fuera de alcance], [Verificación del correo y recuperación de contraseña (P-31); plazo para cuentas inactivas (P-43). La baja voluntaria se construyó después, en la 011 (`DELETE /auth/cuenta`, PR \#39), con su pantalla `/cuenta` en el rediseño de ADR-010 (PR \#42)], [Aviso al moderador de ofertas pendientes (P-32); registro de auditoría permanente (P-42)], [Motivo de rechazo (P-33). La vista de las propias publicaciones se reabrió el 09-12-2026: API en la 012 (`GET /cuenta/ofertas`, PR \#40) y pantalla en el rediseño de ADR-010 (PR \#42) (PRD §13.5, C-22)],
  )
] <tab-rf-detalle>

== Requisitos no funcionales finales <rnf-finales>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Cada RNF con métrica, valor objetivo y justificación del valor.],
  exige: [RNF finales verificables (enunciado §6, E4). Su medición va en @medicion-rnf, no aquí.],
  fuentes: [PRD §6.1 a §6.7. *Observación abierta de E1* (PRD §16.1, R1-C4; P-42): justificar los umbrales con referencia o con el calendario de demostraciones.],
)

La @tab-rnf reúne los 24 RNF finales. La justificación de cada valor viene del SRS de E1 (§4.1 a §4.7), salvo los que cambiaron después, que citan el ADR o la decisión que los cambió. La corrección de E1 pidió justificar los umbrales con una referencia o con el calendario de demostraciones (PRD §16.1, R1-C4). Donde la justificación del SRS explica para qué sirve el requisito pero no de dónde sale el número, el valor queda marcado como pendiente de referencia (P-42). El método de verificación y el valor obtenido están en @medicion-rnf.

#tabla([Requisitos no funcionales finales])[
  #data-table(
    columns: (10%, 33%, 20%, 37%),
    size: 8pt,
    header: ([ID], [Requisito y métrica], [Valor objetivo], [Justificación del valor]),
    [RNF-R-1], [Latencia p95 de la consulta del mapa (radio 5 km, servidor activo)], [≤ 400 ms con 10 usuarios concurrentes], [10 usuarios es la concurrencia de diseño por la ley de Little (PRD §2.3). 400 ms deja margen para que, con la latencia de 4G, la vista se actualice en ≤ 1 s, umbral de respuesta percibida como inmediata (SRS §4.1). Referencia del umbral de 1 s: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-R-2], [Tamaño de la foto transferida], [≤ 500 KB], [Acota el tiempo de subida (≈ 0,4 s en 4G con 10 Mbps de subida supuestos) y los datos de quien mira (0,7 % de 30,8 GB/mes). Ninguna cuota lo impone: R2 no cobra egress y las fotos no pasan por Supabase. Safari en iPhone no genera WebP (ADR-005)],
    [RNF-R-3], [Tamaño de la base de datos (`pg_database_size()`)], [≤ 100 MB], [20 % del límite de 500 MB de Supabase Free (ADR-001, consecuencia 5); en el pico hay < 1 MB (PRD §2.3), y el margen absorbe índices y crecimiento. En E1 era el 10 % de 1 GB de Neon],
    [RNF-R-4], [Primera respuesta tras 30 min sin tráfico], [≤ 3 s], [Una espera mayor haría abandonar a quien consulta en la calle (SRS §4.1). Con Supabase la BD no escala a cero: el arranque en frío es solo el de Vercel (ADR-001). Referencia de los 3 s: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-D-1], [Disponibilidad mensual entre 08:00 y 22:00], [≥ 99 % (~4,2 h de caída al mes)], [La franja es la apertura del comercio. 99 % es alcanzable con niveles gratuitos sin SLA; 99,5 % exigiría un plan pagado, contra la restricción de costo (SRS §4.2)],
    [RNF-D-2], [Pérdida máxima y tiempo de recuperación], [RPO ≤ 60 min · RTO ≤ 30 min], [Las ofertas viven 24 h y no se respaldan (ADR-007): perder estados intermedios tiene bajo impacto (SRS §4.2). El RPO coincide con el `pg_dump` horario a R2 (ADR-001), construido en la 009. Justificación del RTO de 30 min: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-S-1], [Datos de la cuenta y sesión], [Solo correo y hash (Argon2id); sin datos sensibles; tokens firmados], [Minimización y seguridad de la Ley 21.719 @ley-21719 (SRS §4.3; PRD §11). Argon2id por recomendación vigente de OWASP y sin el límite de 72 bytes de bcrypt (PRD §13.3)],
    [RNF-S-2], [Publicaciones por cuenta, ventana deslizante], [Máx. 3 en 10 min; HTTP 429], [Evita saturar el mapa con publicaciones falsas o automatizadas (SRS §4.3). La ventana única de 10 min se fijó el 07-12-2026 (PRD §13.4). Derivación del valor 3: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-S-3], [Cifrado en tránsito y en reposo], [TLS ≥ 1.2 y HSTS en el 100 % del tráfico; AES-256 del proveedor], [Se usa desde Wi-Fi públicas, donde el tráfico en claro puede interceptarse (SRS §4.3)],
    [RNF-S-4], [Etiquetas EXIF de GPS en las fotos publicadas], [0 %], [Una foto tomada en la casa o el trabajo revelaría la ubicación personal de quien publica (SRS §4.3)],
    [RNF-S-5], [Consultas parametrizadas, validación por esquema, hallazgos de análisis estático], [100 % · 100 % · 0 de severidad alta], [Descripción y precio son el único texto libre que llega a la BD y se muestra a otros (riesgo de XSS e inyección SQL) (SRS §4.3)],
    [RNF-S-6 (provisional)], [Consultas anónimas por IP], [Máx. 60 por min; HTTP 429 con `Retry-After`], [Muy superior al uso humano del piloto (~1 consulta cada 34 s) y suficiente para frenar el _scraping_ (ADR-003). Se construye después de E3 (P-15)],
    [RNF-U-1], [Accesibilidad de las 4 vistas principales], [WCAG 2.1 AA (contraste 4,5:1)], [Estándar del catálogo del curso (enunciado §5.2) @wcag-21; el contraste 4,5:1 además permite leer bajo luz solar y a personas con baja visión (SRS §4.4)],
    [RNF-U-2], [Publicación sin ayuda y su duración], [≥ 80 % sin asistencia; mediana ≤ 30 s], [80 % es el criterio del catálogo del curso (enunciado §5.2). 30 s es el tiempo que se supone que el contribuyente acepta detenerse frente a la góndola; es hipótesis por contrastar en la validación (SRS §4.4; PRD §1.4)],
    [RNF-U-3], [Tamaño de los controles e idioma], [≥ 48 × 48 px CSS; español de Chile], [48 px es la recomendación de Material Design para una mano en movimiento y supera los 44 px del catálogo del curso (SRS §4.4)],
    [RNF-U-4], [Satisfacción de uso (SUS)], [Promedio ≥ 75], [68 es el promedio de referencia de SUS @sauro-lewis-2016; 75 exige un margen que compense la falta de tutorial (SRS §4.4)],
    [RNF-C-1], [Navegadores soportados], [Chrome Android y Safari iOS: 2 últimas versiones mayores; Firefox Android: la última], [Son los navegadores por omisión de los perfiles y se actualizan solos; dos versiones cubren a quien no ha actualizado (SRS §4.5)],
    [RNF-C-2], [Interfaz de la API], [REST con GeoJSON (RFC 7946), descrita en OpenAPI 3.0], [Desacopla el mapa del cliente de la implementación del backend (SRS §4.5)],
    [RNF-M-1], [Cobertura de pruebas en lógica de negocio y cálculos], [≥ 75 %], [Da estabilidad a la expiración, las distancias y la moderación (SRS §4.6). Origen del 75 %: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-M-2], [Errores de lint en la CI], [0], [Seis personas editan el mismo código; el estilo uniforme abarata la revisión y el traspaso (SRS §4.6)],
    [RNF-M-3], [Solicitudes registradas en JSON (id, ruta, código, latencia)], [100 %; 0 datos sensibles], [Es la fuente para medir RNF-R-1 en producción (SRS §4.6)],
    [RNF-P-1], [Entorno local con Docker Compose, sin cuentas en la nube], [Levantable en ≤ 15 min], [Permite que un integrante o un mantenedor posterior levante el sistema, y es la base de la migración de contingencia (R-10) (SRS §4.7). Origen de los 15 min: #pend(body: [Por confirmar (referencia del valor, P-42)])],
    [RNF-P-2], [Memoria del backend por proceso], [≤ 512 MB], [Mantiene abierta la salida a la instancia gratuita de Render, de 512 MB (R-10) @render-free (SRS §4.7)],
    [RNF-P-3], [Tiempo desde la integración hasta producción], [≤ 5 min], [Permite corregir defectos durante las sesiones de evaluación y demostración (SRS §4.7). C-19 propone contarlo desde el merge a `production` (ADR-009, propuesta). En el primer release (PR \#35), la API servía el código nuevo unos 56 s después del merge, cota superior de una sola muestra (spec 006, `quickstart.md`, registro). Estado de ADR-009: #pend(body: [Por confirmar])],
  )
] <tab-rnf>

== Evolución de la especificación respecto de E1 <evolucion>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Destacado: «justifica cada cambio respecto de E1 con su causa […] la evolución de la especificación se puede reconstruir».],
  exige: [Requisitos finales y su evolución justificada (enunciado §6, E4).],
  fuentes: [PRD §15 (C-1 a C-15, con disparador y efecto verificado) y la nota de cifras al pie de esa tabla. Agregar los cambios posteriores al 18-11-2026.],
)

Cada cambio respecto del SRS v1.0.0 de E1 está registrado en el PRD §15 con su disparador. La @tab-evolucion los resume; los que además tienen ADR están en el Anexo B (@anexo-adr), y los que cuentan como iteración de diseño, en @iteraciones. C-19 viene de ADR-009, que está en `main` (PR \#24) en estado «Propuesta» y ya se aplicó en el primer release (PR \#35, 09-12-2026).

#tabla([Cambios de la especificación respecto del SRS de E1])[
  #data-table(
    columns: (6%, 13%, 20%, 24%, 24%, 13%),
    size: 7.5pt,
    header: ([\#], [Cambio], [E1 decía], [Versión final], [Causa (evidencia)], [Fuente]),
    [C-1], [Base de datos], [Neon PostgreSQL Free (1 GB)], [Supabase PostgreSQL + PostGIS, región São Paulo], [Estimación de \~111 CU-h/mes frente a 100 gratuitas: la BD nunca escala a cero (R-12). Efecto: PoC, egress 0,64 GB/mes y arranque en frío p95 2,36 s], [ADR-001; E2 L3, L7],
    [C-2], [Respaldos], [Restauración instantánea de 6 h de Neon], [`pg_dump` horario a R2 privado, solo `usuario`, `evento_emisor` y `categoria`], [Consecuencia de C-1 (Supabase Free no respalda). Un respaldo completo de 7 días incumplía la purga ≤ 25 h (P-38)], [ADR-001; ADR-007],
    [C-3], [Pausa del proveedor], [—], [Supabase pausa tras 7 días de baja actividad; el job horario mantiene actividad (R-13)], [Consecuencia de C-1], [Guía E2, pregunta 2],
    [C-4], [Restricción de costo], [«Exactamente US\$ 0»; excluía alternativas], [El costo se puntúa (25 %, equivalente mensual a 12 meses)], [Excluir por costo dejaba fuera a ALT-2 sin compararla], [ADR-002; E2 L5],
    [C-5], [Mapa sin cuenta], [Explorador «registrado / lector»], [Mapa, lista y ficha sin cuenta; cuenta para publicar, confirmar y reportar], [R-9 (fricción del registro) contradecía la tabla de perfiles del SRS], [ADR-003],
    [C-6], [ALT-4], [Monolito en VPS de US\$ 6–12/mes], [Evaluada en Oracle Always Free; plan B (4,15)], [Compararla con un VPS pagado no era justo], [ADR-004; E2 L4],
    [C-7], [Foto], [WebP < 250 KB; máx. 1280 × 720], [≤ 500 KB; WebP en Android, JPEG en iPhone; lado mayor ≤ 1280 px], [Safari no genera WebP: JPEG de 611 KB en un iPhone 13 Pro. Efecto: PoC, 298 KB tras ajustar la calidad], [ADR-005; E2 L7],
    [C-8], [Aprobación previa], [La oferta queda activa al publicarse], [Nace `pendiente`; un moderador la aprueba; el mapa solo muestra `aprobada` (RF-15)], [Datos de terceros en fotos (rostros, patentes) y spam; restricción legal (T3)], [E2 L2, L11],
    [C-9], [RB-7], [Toda oferta ocultada suma advertencia], [Los reportes «agotada» ocultan pero no advierten], [Agotarse es mala suerte de horario, no spam], [E2 L12; Guía E2 C6],
    [C-10], [Registro de riesgos], [R-1 a R-12], [R-12 cerrado; nuevos R-13, R-14 y R-15; R-3 sube a 6; R-2 baja a 4; R-4 a 3; R-1 a 4], [C-1, C-8 y la PoC], [E2 L12],
    [C-11], [Moderador], [«Moderador Comunitario Pasivo» que confirma y reporta], [Además aprueba o rechaza; es un usuario con rol], [Consecuencia de C-8], [Guía E2 C2],
    [C-12], [Modelo de datos], [Tabla relacional; `Reporte` y `Confirmacion` con `id` propio], [MER de Chen; `rol`; `estado` de la oferta; relación `aprueba`; PK compuesta en votos; `EVENTO_EMISOR` débil], [C-8 y revisión de E2], [E2 L2],
    [C-13], [Población], [Estudiantes y transeúntes del centro y del campus, \~25.000], [Jóvenes de 17 a 30 años del Gran Concepción, \~25.000], [Sin disparador documentado; P-5 sigue abierta], [Guía E2 C1],
    [C-14], [Caché de borde], [Caché de 30–60 s en la consulta geográfica], [Las respuestas con ofertas no usan caché; el mapa se recarga al volver y con un botón], [Rompía los ≤ 5 s de RF-3 y el ocultamiento inmediato de RF-9 (P-36); el egress ya estaba medido sin caché], [ADR-006],
    [C-15], [Purga y respaldo fuera de E3], [RF-10 Must en el MVP de la semana 13; respaldo en el sprint 1], [Purga y `pg_dump` comprometidos para después de E3; las consultas excluyen lo vencido, pero nada borra. _Al cierre de este informe:_ purga en producción desde el release \#35 (09-12-2026); el respaldo, construido, no corre por falta del bucket de R2], [Sin código al 12-11-2026 y 5 días para E3 (PRD §14.1)], [PRD §14.2; nota: spec 009, PR \#28],
    [C-16], [Ventana de RF-11], [«Últimos 5 min» en RF-11 y «10 min» en RB-6 y RNF-S-2], [Ventana deslizante única de 10 min], [Contradicción interna; la 003 y TC-08 ya usaban 10 min], [PRD §13.4],
    [C-17], [Alcance final del MVP], [12 RF Must desplegados y validados antes de E3], [8 RF Must construidos; RF-9, 10, 11 y 13 y RNF-D-2 como backlog (008 y 009). _Al cierre de este informe:_ 12 de 12 construidos y desplegados con el release \#35 (09-12-2026); ninguno validado con usuarios], [Línea de corte de E3 y tiempo posterior insuficiente (C-15)], [PRD §14.2, §14.4; nota: specs 008 y 009, PR \#26 y \#28],
    [C-18], [Control comunitario y retención], [Sin estado de oferta ocultada, ventana ni duración de suspensión, ni retención de eventos; RB-5 suspendía con dos reportes], [Estado `oculta`; ventana de 24 h; suspensión de 7 días; `evento_emisor` 90 días; pendientes y rechazadas purgadas a las 24 h; purga cada 30 min; suspensión por contenido inapropiado decidida por un moderador; aviso en la app], [Preguntas abiertas que bloqueaban la 008 y la 009; la Ley 21.719 exige retención acotada], [PRD §13.5],
    [C-19], [Publicación a producción], [— (RNF-P-3: ≤ 5 min desde el merge a `main`)], [Producción se publica desde la rama `production` con releases manuales; RNF-P-3 se cuenta desde ese merge], [Vercel Hobby bloqueó el despliegue del pull request \#18 (17-11-2026) porque su autor no era el dueño de la cuenta], [ADR-009 (propuesta); primer release, PR \#35],
  )
] <tab-evolucion>

Además cambiaron cifras que no son de diseño: la contingencia de \~US\$ 12/mes (Neon Launch) del SRS §7.4 y §9.3 quedó obsoleta, y el escenario pagado pasa a ser Supabase Pro a US\$ 25/mes (PRD §15, nota al pie; Guía E2, pregunta 1). C-15 y C-17 se registraron el 07-12-2026, cuando la 008 y la 009 eran backlog; la nota «Al cierre de este informe» de la @tab-evolucion agrega su estado final, que el PRD §15 también recoge: ambas se integraron en `main` y se desplegaron el 09-12-2026 (PR \#26, \#28 y \#35). De C-17 queda pendiente la validación con usuarios, y de C-15, el respaldo en producción. El SRS no se actualizó a una versión 1.1: este capítulo y el PRD son la especificación vigente.

== Registro final de restricciones <restricciones>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Destacado: «registro de restricciones completo, con métrica y con la alternativa descartada por cada una».],
  exige: [Registro final de restricciones (enunciado §6, E4). Al menos seis, obligatorias _cost_, _schedule_ y _legal considerations_ (§5.1). Incluir los estándares adoptados (WCAG 2.1, OpenAPI, C4, ISO 8601): ABET pide «engineering standards and multiple constraints» (Anexo A).],
  fuentes: [PRD §10 y §10.1 (letra chica de los niveles gratuitos); SRS §2.6; ADR-002 (_cost_ se minimiza). La evolución E1 → E4 del registro va en el Anexo C.],
)

El proyecto declara ocho restricciones (@tab-restricciones): las tres obligatorias del enunciado (§5.1) y cinco del catálogo (§5.2). La evolución del registro desde E1 está en el Anexo C (@anexo-registros); el cambio de fondo es C-4: el costo dejó de ser un filtro y pasó a puntuarse en la matriz (ADR-002).

#tabla([Registro final de restricciones])[
  #data-table(
    columns: (15%, 27%, 12%, 22%, 24%),
    size: 8pt,
    header: ([Restricción (catálogo ABET)], [Enunciado en este proyecto], [Origen], [Métrica de verificación], [Alternativa descartada por su causa]),
    [_Cost_ (costo)], [Objetivo US\$ 0/mes en el total a 12 meses, solo con niveles gratuitos (Vercel Hobby, Supabase Free, Cloudflare R2, GitHub Actions). Todo costo mayor debe mejorar otro criterio y quedar en un ADR], [Enunciado §5.1; SRS §2.6; ADR-002], [Facturación de US\$ 0 en los paneles de Vercel, Supabase y Cloudflare; uso de cada cuota (egress de Supabase: 13 % medido en la PoC)], [Google Maps Platform (exige tarjeta); bases de datos pagadas (AWS RDS); Neon Launch, \~US\$ 12/mes (ADR-001); Vercel Pro para el equipo (ADR-009)],
    [_Schedule_ (calendario)], [MVP con los RF _Must_ desplegado antes de E3; 10 h/semana por integrante; E4 y E5 el 10-12-2026], [Enunciado §5.1; SRS §2.6], [Hitos con desvío ≤ 3 días hábiles], [Dos clientes nativos (Swift y Kotlin); app en tiendas (ALT-2), por los plazos de revisión],
    [_Legal considerations_ (consideraciones legales)], [Leyes 19.628 y 21.719 @ley-19628 @ley-21719: de la cuenta solo correo y hash; posición del explorador sin persistir; EXIF borrado en el cliente; purga ≤ 25 h; licencias compatibles; condiciones de los proveedores (Vercel Hobby no comercial)], [Enunciado §5.1; SRS §2.6; PRD §11], [Revisión del esquema (la tabla `usuario` tiene solo correo, hash, rol, estado y fecha; migración `0001`); inventario de licencias (@licencias)], [Perfiles extensos y datos demográficos; integración con plataformas publicitarias; bot de Telegram que exige el número de teléfono (ALT-3)],
    [_Usability_ y ergonomía], [Publicar con una mano en < 30 s, en la vía pública y con luz solar], [Catálogo §5.2; SRS §2.6], [Mediana ≤ 30 s y ≥ 80 % sin ayuda (RNF-U-2); controles ≥ 48 × 48 px (RNF-U-3)], [Formulario extenso de inventario],
    [_Interoperability_ (interoperabilidad)], [La ruta al local se delega a las apps de navegación por URI; el mapa base viene de OpenStreetMap con CARTO como alternativa], [Catálogo §5.2; SRS §2.6], [Esquemas `geo:`, Google Maps y Waze funcionan en iOS y Android], [Motor de ruteo propio (OSRM)],
    [_Sustainability_ (sustentabilidad)], [Purga sin intervención humana; operación posterior por un mantenedor voluntario con \~2 h/semana (supuesto)], [Catálogo §5.2; SRS §2.3, §2.6], [100 % de lo vencido invisible a las 24 h y borrado en ≤ 25 h], [Histórico indefinido de fotos en alta resolución],
    [_Constructability_ (constructibilidad)], [Toda tecnología crítica dominada por un integrante o aprendible en ≤ 2 semanas], [SRS §2.6], [Inventario de competencias (React, Leaflet, FastAPI, PostGIS): #pend(body: [Por confirmar (inventario, P-26)])], [Motor propio de agrupación y teselas vectoriales],
    [_Engineering standards_ (estándares técnicos)], [WCAG 2.1 AA en las vistas (RNF-U-1) @wcag-21; contratos de la API en OpenAPI 3.0.3 (`specs/*/contracts/`); GeoJSON RFC 7946 y WGS 84 (EPSG:4326) para coordenadas; fechas `date-time` de OpenAPI (RFC 3339, perfil de ISO 8601); arquitectura en notación C4; modelo conceptual en notación de Chen], [Catálogo §5.2; SRS §4.4, §4.5], [Lighthouse y lector de pantalla (RNF-U-1); validación de los contratos OpenAPI; revisión de los diagramas de @arquitectura], [No se registró una alternativa descartada: #pend(body: [Por confirmar (equipo)])],
  )
] <tab-restricciones>

Los niveles gratuitos imponen condiciones que el diseño atiende de forma explícita (PRD §10.1): Supabase Free pausa el proyecto tras 7 días de baja actividad y no respalda la base (de ahí el job horario y el `pg_dump` de C-2); Vercel Hobby limita el cron a uno diario y es solo para uso no comercial (de ahí la purga en GitHub Actions, con el cron diario de Vercel solo como red de seguridad; spec 009, `research.md` D7); R2 incluye 10 GB y egress sin costo (de ahí que las fotos no vayan a Supabase).

Estado de verificación al cierre: la facturación en US\$ 0 #pend(body: [Por confirmar (medición)]); el calendario se desvió: los 12 RF _Must_, comprometidos para la semana 13, quedaron construidos y desplegados recién el 09-12-2026, sin validar con usuarios (C-17; PR \#26, \#28 y \#35); y en lo legal, la política de privacidad sigue sin texto definitivo (la página muestra «Texto por redactar») aunque la Ley 21.719 rige desde el 01-12-2026 (PRD §14.4): #pend(body: [Por confirmar (equipo): completar los marcadores del borrador del PR \#25 e integrarlo]).

== Espacio de soluciones <alternativas>

#guia(
  criterio: [C3 · 12 % (KPI 2.1, 6.3). Destacado: «tres o más alternativas genuinamente distintas al mismo nivel de detalle».],
  exige: [Espacio de soluciones (enunciado §6, E4; §4.2.1: alternativas que difieran en arquitectura, tecnología o modelo de operación, incluida la de integrar o adquirir).],
  fuentes: [Informe E2, capítulo «Espacio de soluciones» (ALT-1 a ALT-4); ADR-004 (ALT-3 y ALT-4 con hosting gratuito; ALT-4 queda como plan B).],
)

En E2 se compararon cuatro alternativas (E2, lámina 4; @tab-alternativas). Difieren en el modelo de operación (cliente pesado frente a servidor que renderiza), en el canal (web, tienda de aplicaciones, mensajería) y en construir frente a integrar: ALT-3 es la opción de integrar plataformas existentes y construir solo la capa faltante, la caducidad y la moderación, que pide el enunciado (§4.2.1).

#tabla([Espacio de soluciones evaluado en E2])[
  #data-table(
    columns: (13%, 21.75%, 21.75%, 21.75%, 21.75%),
    size: 8pt,
    header: ([Dimensión], [ALT-1 · PWA con API propia], [ALT-2 · App móvil con BaaS], [ALT-3 · Telegram + uMap], [ALT-4 · Monolito web]),
    [Tipo], [Construir], [Construir], [Integrar], [Construir],
    [Arquitectura y tecnología], [React + Leaflet en el cliente; FastAPI serverless en Vercel; PostGIS en Supabase; fotos en R2], [Flutter o React Native con Supabase como backend completo (Postgres, Auth, Storage)], [Bot de Telegram (python-telegram-bot por webhook en Vercel), estado en Supabase y mapa en uMap; caducidad con cron de GitHub Actions], [Django + HTMX y PostGIS en una VM de Oracle Cloud Always Free (Ampere A1, región Santiago)],
    [Modelo de operación], [Sin instalación; despliegue continuo gratuito; el cliente dibuja y agrupa el mapa], [Distribución por Google Play; el usuario instala la app], [El usuario ya usa Telegram; uMap es un mapa de terceros], [El servidor renderiza las vistas; VM administrada por el equipo],
    [Costo (equivalente mensual a 12 meses)], [US\$ 0; egress medido: 13 % de la cuota], [US\$ 25 único de Google Play (≈ US\$ 2,1/mes)], [US\$ 0], [US\$ 0 en Oracle; plan B: VPS de US\$ 6–12/mes],
    [Incertidumbre principal], [Respaldo propio de la BD; mapa y arranque en frío ya medidos en la PoC], [Plazos de revisión de la tienda frente al calendario], [Exige número de teléfono; uMap no tiene API oficial de escritura; `deleteMessage` solo borra mensajes de < 48 h], [Oracle recupera VM con bajo uso (p95 < 20 % en 7 días); pide tarjeta; administrar el servidor],
  )
] <tab-alternativas>

Las alternativas no son de relleno. ALT-4 se reevaluó en su mejor versión gratuita porque compararla con un VPS pagado era una comparación sesgada, y con eso pasó a ser la rival más cercana (ADR-004). ALT-3 se costeó con su diseño tal como lo definía el SRS; una versión reescrita sobre Cloudflare Workers habría sido otra alternativa y no cambiaba la ganadora (ADR-004, opción D). La investigación de proveedores de ADR-004 descartó además otros niveles gratuitos para ALT-4: AWS (6 meses como máximo), Google e2-micro (solo regiones de EE. UU.), Azure for Students (vence a los 12 meses) y Fly.io y Render (sin nivel gratuito útil).

== Matriz de decisión y análisis de sensibilidad <matriz>

#guia(
  criterio: [C3 · 12 % (KPI 2.1, 6.3). Destacado: criterios derivados de requisitos y restricciones, pesos justificados, sensibilidad y razón del descarte de cada alternativa; «un tercero podría reconstruir la decisión».],
  exige: [Matriz de decisión con análisis de sensibilidad (enunciado §6, E4; §4.1, actividad 5).],
  fuentes: [Informe E2, «Evaluación y decisión» (criterios y pesos, matriz, sensibilidad, descarte); ADR-002 (reponderación y escala de costo); `docs/poc/resultados.md`, «Efecto en la matriz de decisión». Indicar si la decisión cambió después de E2.],
)

*Criterios y pesos.* Cada criterio sale de una restricción o de un grupo de RNF (@tab-pesos). Los pesos se fijaron por argumento y no por AHP: el líder técnico prefirió no hacer las 15 comparaciones por pares (ADR-002). Costo y fricción pesan más porque son las dos prioridades declaradas del equipo: operar sin presupuesto después del semestre y llegar sin barreras a usuarios con teléfonos de gama baja y pocos datos.

#tabla([Criterios de la matriz, origen y justificación del peso])[
  #data-table(
    columns: (22%, 25%, 8%, 45%),
    header: ([Criterio], [Derivado de], [Peso], [Justificación del peso (ADR-002)]),
    [Costo de operación (12 meses)], [Restricción _cost_], [25 %], [Prioridad declarada; no hay presupuesto para operar después del semestre],
    [Fricción y accesibilidad de entrada], [RNF-U-2, RNF-U-4, RNF-R-2; _usability_], [25 %], [Prioridad declarada; es la propuesta de valor: publicar en ≤ 30 s sin instalar nada],
    [Factibilidad en el calendario], [_Schedule_ y _constructability_], [15 %], [Obligatoria, pero ninguna alternativa es imposible en el plazo],
    [Minimización de datos personales], [Ley 21.719; RNF-S-1], [15 %], [Legal; las alternativas que cumplen lo hacen por igual],
    [Rendimiento del mapa y la consulta], [RNF-R-1, RNF-R-4, RF-4], [10 %], [Con 10² ofertas casi cualquier alternativa cumple; lo acota la PoC],
    [Moderación y caducidad], [RF-9, RF-10, RF-11], [10 %], [Discrimina poco],
  )
] <tab-pesos>

La escala de costo se fijó antes de puntuar, en equivalente mensual del total a 12 meses: 5 = US\$ 0 con uso ≤ 50 % de cada cuota gratuita; 4 = US\$ 0 con > 50 % de alguna cuota o con riesgo material de perder el recurso; 3 = hasta US\$ 3; 2 = hasta US\$ 10; 1 = más de US\$ 10 al mes (ADR-002; ADR-004). Los demás criterios van de 1 a 5.

#tabla([Matriz de decisión ponderada (E2, lámina 5)])[
  #data-table(
    columns: (34%, 10%, 14%, 14%, 14%, 14%),
    header: ([Criterio], [Peso], [ALT-1], [ALT-2], [ALT-3], [ALT-4]),
    [Costo de operación], [25 %], [5 †], [3], [4], [4],
    [Factibilidad (calendario)], [15 %], [3], [2], [4], [4],
    [Fricción y accesibilidad], [25 %], [4], [2], [2], [4],
    [Minimización de datos], [15 %], [5], [4], [1], [5],
    [Rendimiento del mapa], [10 %], [4 †], [4], [2], [3],
    [Moderación y caducidad], [10 %], [5], [4], [3], [5],
    [*Puntaje ponderado*], [100 %], [*4,35*], [2,95], [2,75], [4,15],
  )
] <tab-matriz>

Los puntajes con † los confirmó la prueba de concepto de octubre de 2026 (E2, lámina 7; `docs/poc/resultados.md`): el costo 5 de ALT-1, con un egress de la BD de 0,64 GB/mes (13 % de los 5 GB gratuitos); y el rendimiento 4, con un peor segundo de 52 FPS con 200 marcadores agrupados y una primera respuesta en frío de p95 2,36 s.

*Cómo llegó la matriz a su forma final.* La matriz cambió tres veces antes de E2, y cada cambio está en un ADR (@tab-matriz-evolucion). ADR-001 subió el costo de ALT-1 de 4 a 5 al cambiar Neon por Supabase. ADR-002 reponderó los criterios (de 20/20/20/15/15/10 a 25/25/15/15/10/10) y fijó la escala de costo. ADR-004 evaluó ALT-3 y ALT-4 con su hosting gratuito verificado: ALT-4 subió de 3,65 a 4,15 y la decisión dejó de ser holgada.

#tabla([Totales de la matriz tras cada decisión de E2])[
  #data-table(
    columns: (28%, 18%, 18%, 18%, 18%),
    header: ([Versión], [ALT-1], [ALT-2], [ALT-3], [ALT-4]),
    [ADR-002 (pesos nuevos; ALT-4 con VPS pagado)], [4,35], [2,95], [3,15], [3,65],
    [ADR-004 (ALT-4 en Oracle; ALT-3 con riesgos de plataforma); final de E2], [4,35], [2,95], [2,75], [4,15],
  )
] <tab-matriz-evolucion>

*Sensibilidad.* Cada peso se movió ±10 puntos porcentuales (12 casos): ALT-1 gana en los 12, con un margen mínimo de 0,06 frente a ALT-4, que se da con el calendario a +10 (E2, lámina 6; ADR-004). Rendimiento, minimización de datos, fricción y moderación no cambian la ganadora en todo el rango. ALT-4 solo ganaría si el calendario pesara 29,2 % o más, o si el costo pesara 6,3 % o menos. En cambio, mover en ±1 el puntaje de costo o de fricción de ALT-1 o de ALT-4 sí cambia la ganadora; por eso esos puntajes se respaldaron con la PoC. La ventaja de ALT-1 sobre ALT-4 viene casi entera del costo: si el costo no las distinguiera, ALT-4 ganaría por 0,05 (ADR-002, consecuencias). La decisión depende de que el bajo costo siga siendo prioridad, y así se declaró ante la comisión.

La decisión tenía una condición explícita de reapertura (ADR-004, precisada por ADR-006): si el egress de la BD, medido sin caché de borde, supera 2,5 GB/mes, el costo de ALT-1 baja a 4, ALT-4 pasa a ganar (4,15 frente a 4,10) y se reabre la decisión en un ADR nuevo. La PoC midió 0,64 GB/mes y la condición no se cumplió. El egress real durante el uso en producción: #pend(body: [Por confirmar (medición)]).

*Por qué se descartó cada alternativa* (E2, lámina 6; Guía E2, C4):

- *ALT-4, monolito (4,15).* Pierde por costo y operación: es gratuita solo en Oracle, donde la VM puede ser recuperada por bajo uso, y obliga al equipo a administrar un servidor. El rendimiento del mapa es un argumento secundario (pesa 10 %). Queda como plan B.
- *ALT-2, app móvil (2,95).* Exige instalar una app desde la tienda (fricción) y cuesta US\$ 25; la revisión de la tienda pone en riesgo el calendario.
- *ALT-3, Telegram (2,75).* Obliga a entregar el número de teléfono a un tercero, contra la minimización de la Ley 21.719; exige Telegram, y uMap no tiene API de escritura, lo que quita el control de la interfaz.

*¿Cambió la decisión después de E2?* No. Se construyó ALT-1 (React + Leaflet en `apps/web`, FastAPI en `apps/api`, Supabase y R2). Las decisiones posteriores (ADR-006 a ADR-008, y ADR-009 en propuesta) declaran que no cambian la alternativa elegida ni los puntajes, y la condición de reapertura no se disparó.

== Iteraciones del diseño <iteraciones>

#guia(
  criterio: [C4 · 10 % (KPI 2.1, 6.3). Destacado: tres o más iteraciones, cada una con disparador, alternativas del momento, decisión, trade-off y «efecto verificado con evidencia». En desarrollo si se presentan «como avances de desarrollo».],
  exige: [Las tres iteraciones documentadas con sus cuatro elementos (enunciado §4.2.2): desencadenante, alternativas consideradas, decisión y criterio, efecto verificado después del cambio.],
  fuentes: [ADR-001 a ADR-008 (Anexo B); PRD §15 (columnas «Disparador» y «Efecto verificado»); E3, lámina «Iteraciones». Elegir las que tengan efecto verificado medido: por ejemplo C-1 y C-7 tienen medición de la PoC; C-5 y C-8 aún no.],
)

Se presentan las tres iteraciones cuyo efecto se volvió a medir después del cambio (@tab-iteraciones). Las dos primeras se presentaron en E3 (E3, lámina «Iteraciones»); la tercera es la que convirtió a ALT-4 en rival real. En las tres el efecto se acreditó con la PoC del 19, 22 y 26-10-2026 (`docs/poc/resultados.md`, datos crudos en `docs/poc/datos/`).

#tabla([Iteraciones del diseño])[
  #data-table(
    columns: (6%, 19%, 19%, 19%, 25%, 12%),
    size: 8pt,
    header: ([\#], [Desencadenante (evidencia)], [Alternativas del momento], [Decisión y criterio], [Efecto verificado (medición o prueba)], [ADR]),
    [I-1], [El dimensionamiento estimaba \~111 CU-h/mes en Neon Free frente a 100 gratuitas: con una consulta cada \~34 s la BD nunca escala a cero y el servicio se cae a fin de mes (R-12). Es una estimación que ya superaba la cuota, no un riesgo materializado], [A. Neon Free con mitigaciones (purgar solo en horario comercial, caché, operar días hábiles). B. Neon Launch, \~US\$ 12/mes. C. Supabase Free solo como PostgreSQL. D. Postgres en VPS, US\$ 6–12/mes], [C. Supabase Free en São Paulo, solo como motor de BD; autenticación, moderación y límite de tasa siguen en la API propia. Criterio: elimina R-12 sin costo; A deja el riesgo, B y D cuestan sin mejorar otro criterio], [PoC: egress de la BD 0,64 GB/mes (13 % de 5 GB; cumple ≤ 2,5). Arranque en frío p95 2,36 s, p50 1,83 s, n = 10 (cumple ≤ 3 s); la BD aporta ≈ 0,45 s, no tuvo que despertar. Respaldo (009, PR \#28), probado en el CI: con una oferta en la base, la copia trae solo `usuario`, `evento_emisor` y `categoria`, y restaurada en una base nueva quedan 1, 1 y 7 filas y `oferta` 0 (spec 009, `quickstart.md` §6). RTO con una copia real: #pend(body: [Por confirmar (medición): el 1 s del CI es sobre una base casi vacía y no es el RTO])], [ADR-001; C-1, C-2, C-3],
    [I-2], [PoC, prueba 1 (19-10-2026): Safari no genera WebP y entrega JPEG de 354 KB (iPhone 13) y 611 KB (iPhone 13 Pro), sobre el límite de 250 KB de RNF-R-2. Una medición que no alcanzó el objetivo], [A′. Mantener 250 KB con otra justificación. B. Subir a 500 KB. C. 250 KB y una miniatura para el mapa. D. Bajar a 150 KB], [B. ≤ 500 KB, WebP donde el navegador lo genere y JPEG en iOS, lado mayor ≤ 1280 px y ajuste automático de calidad. Criterio: datos de red 4G/5G y de cuotas; R2 no cobra egress; C duplica objetos y D arriesga que no se lea el precio], [PoC (26-10-2026) con la página ajustada: iPhone 13 Pro, 298 KB, p95 168 ms, n = 30, sin GPS. Android: 29–80 KB en WebP. Peor caso del tiempo de compresión: 860 ms (Motorola G20). Pendiente: una foto > 500 KB que active el ajuste], [ADR-005; C-7],
    [I-3], [Investigación con fuentes oficiales de los proveedores (19-10-2026): ALT-4 se había costeado con un VPS pagado sin revisar VM gratuitas, y ALT-3 declaraba cómputo gratuito y una API de uMap sin verificar. Evidencia nueva sobre supuestos de la matriz], [A. ALT-4 en su mejor versión (Oracle Always Free, costo 4). B. Mantener el VPS y mostrar Oracle solo en la sensibilidad. C. ALT-3 con su diseño del SRS (costo 4, calendario 4). D. ALT-3 reescrita en Cloudflare Workers], [A y C. Criterio: no comparar contra una versión innecesariamente cara de la rival. ALT-1 sigue elegida (4,35 frente a 4,15), con una condición medible de reapertura: egress > 2,5 GB/mes], [PoC, prueba 4: egress 0,64 GB/mes, bajo el umbral de reapertura. La decisión no se reabrió: ALT-1 mantiene costo 5 y total 4,35; ALT-4 queda como plan B], [ADR-004; C-6],
  )
] <tab-iteraciones>

*Intercambio de cada iteración.* En I-1 se aceptó perder los respaldos administrados y quedar con una BD de 500 MB en vez de 1 GB, con un `pg_dump` propio como condición (ADR-001, consecuencias negativas 1 y 5). En I-2 se duplica el peso máximo de la foto y quien tenga mala señal dentro del local tarda más en subirla; no está medido (ADR-005). En I-3 la decisión dejó de ser robusta: el margen mínimo bajó de 0,39 a 0,06 y un punto de costo o fricción cambia la ganadora (ADR-004).

*Otros cambios de diseño que no se cuentan como iteración verificada.* ADR-002 (el costo se puntúa) nació de una revisión interna, sin medición. La aprobación previa (C-8), explorar sin cuenta (ADR-003), las consultas sin caché de borde (ADR-006) y el respaldo parcial (ADR-007) tienen su efecto verificado pendiente en el propio ADR: la validación con usuarios no se ha ejecutado, la visibilidad en ≤ 5 s no se ha medido, y la restauración solo se probó en el CI sobre una base casi vacía, sin cronometrar el RTO real (spec 009, `quickstart.md` §6). ADR-008 (Tailwind) no cuenta como iteración por decisión del equipo del 02-12-2026: su disparador fue la llegada de los mockups. ADR-009 está en propuesta y declara «por confirmar» si cuenta como iteración.

== Intercambios asumidos <intercambios>

#guia(
  criterio: [C4 · 10 %: «trade-offs enunciados en la forma exigida y ligados a restricciones concretas». Artefacto 7 (@tab-artefactos).],
  exige: [Al menos tres intercambios con la forma «se sacrificó X para obtener Y, en razón de la restricción Z» (enunciado §4.1, actividad 7). Cada uno con su costo real.],
  fuentes: [PRD §12.1 (trade-offs declarados, E2 lámina 11); informe E2, «Trade-offs»; ADR-006 (sin caché de borde) y ADR-007 (respaldo parcial).],
)

Los tres primeros intercambios se declararon en E2 (lámina 11; PRD §12.1); T-4 y T-5 salieron del desarrollo (ADR-007 y ADR-006). Cada uno deja un riesgo que está en el registro (@riesgos).

#tabla([Intercambios asumidos])[
  #data-table(
    columns: (5%, 22%, 22%, 16%, 23%, 12%),
    size: 8pt,
    header: ([\#], [Se sacrificó (X)], [Para obtener (Y)], [En razón de (Z)], [Costo real y riesgo que deja], [Fuente]),
    [T-1], [La app nativa: notificaciones _push_ y presencia en tiendas], [Una sola base de código y cero instalación], [_Schedule_: MVP en la semana 13 con 10 h/semana por persona], [Sin avisos de ofertas cercanas; la cámara depende del navegador (R-7, selector de galería como respaldo)], [E2 L11; PRD §12.1],
    [T-2], [Respaldos administrados y SLA; primera respuesta de hasta 3 s], [Operación a US\$ 0 en niveles gratuitos], [_Cost_], [Arranque en frío p95 2,36 s (PoC). Pausa de Supabase (R-13) y pérdida de datos (R-14): la purga corre en producción desde el release \#35 (primera ejecución, a mano, el 09-12-2026), pero el respaldo propio no, porque faltan el bucket privado de R2 y sus secretos: R-14 sigue sin mitigar allí, y el efecto de la purga sobre R-13 depende de las ejecuciones programadas: #pend(body: [Por confirmar (primera ejecución programada del workflow)]). Con el plan Free de Actions, la purga gastaría unos 1.440 a 1.488 de sus 2.000 min/mes (`research.md` D6; el plan de la cuenta también está por confirmar); minutos reales: #pend(body: [Por confirmar (medición): minutos facturables por ejecución, T026 de la 009])], [E2 L11; ADR-001],
    [T-3], [Inmediatez: la oferta aparece al aprobarse, no al publicarse], [Que no lleguen al mapa spam ni fotos con rostros o patentes], [_Legal considerations_: datos de terceros (Leyes 19.628 y 21.719)], [Demora en la aprobación (R-15, exposición 9); el calendario de turnos de moderación sigue pendiente (P-1)], [E2 L11; C-8],
    [T-4], [Restaurar las ofertas, votos y reportes desde un respaldo], [Que ninguna copia conserve ofertas más de 25 h], [_Legal considerations_: minimización y retención acotada], [Tras una restauración el mapa queda vacío hasta que se publique de nuevo; solo se recuperan cuentas, eventos y categorías], [ADR-007; C-2],
    [T-5], [La caché de borde que protegía la cuota de egress y frenaba lecturas masivas], [Que una oferta aprobada se vea en ≤ 5 s desde la recarga y que una ocultada deje de verse de inmediato], [_Cost_: el margen de egress medido sin caché (13 %) permite renunciar a ella sin salir de US\$ 0], [R-13 pierde una mitigación; sin el límite por IP (RNF-S-6, no construido), las lecturas anónimas no tienen protección contra el abuso], [ADR-006; C-14],
  )
] <tab-intercambios>

Si la restricción cambia, cambia el intercambio (PRD §12.1): con más plazo, notificaciones _push_ web antes que app nativa (T-1); con US\$ 25/mes (Supabase Pro), respaldos diarios administrados y sin pausa (T-2); con presupuesto para detección automática de rostros y patentes, el moderador revisaría solo lo dudoso (T-3; es una opción evaluable, no un plan).

== Arquitectura final <arquitectura>

#guia(
  criterio: [C6 · 10 % (KPI 1.3). Destacado: «diagramas formales consistentes (C4, modelo de datos, UML pertinente) y decisiones justificadas». En desarrollo si «la arquitectura documentada no corresponde a lo construido» o hay errores de notación.],
  exige: [Arquitectura final (enunciado §6, E4). Diagramas: C4 nivel 1 (contexto) y nivel 2 (contenedores), modelo de datos y secuencia del flujo principal (publicar → aprobar → ver en el mapa).],
  fuentes: [PRD §8 (modelo de datos), §9.2 (C4 nivel 2), §9.3 (secuencia), §9.4 (arquitectura frente a los RNF críticos); informe E2, «Arquitectura seleccionada»; `db/migrations/` (esquema real). `docs/arquitectura/` está vacía: dejar ahí la fuente de cada diagrama. Contrastar con el código al cierre.],
)

La arquitectura final es la de ALT-1 presentada en E2 (láminas 8 a 10), contrastada con el código de `main`. Los diagramas de E2 se hicieron en Structurizr DSL y PlantUML (Guía E2, C5), pero esas fuentes no están en el repositorio (P-20) y `docs/arquitectura/` está vacía; los diagramas de esta sección se redibujaron en Typst desde el PRD (§8, §9.2 y §9.3), la Guía E2 (C5) y el código. Lo que todavía no existe en `main` va con borde punteado.

=== Contexto (C4 nivel 1)

// Diagramas: interlineado propio, porque la plantilla usa leading 0.
#let dg(..args) = { set par(leading: 0.45em); diagram(..args) }
#let caja(titulo, tipo, texto) = align(center, text(size: 7.5pt)[*#titulo* \ #text(size: 6.5pt, fill: c-muted)[\[#tipo\]] \ #text(size: 6.5pt)[#texto]])
#let persona = (fill: c-head, stroke: 0.6pt + c-accent, corner-radius: 6pt, width: 30mm)
#let sistema = (fill: c-accent, stroke: 0.6pt + c-accent, corner-radius: 3pt)
#let externo = (fill: c-zebra, stroke: 0.6pt + c-border, corner-radius: 3pt, width: 32mm)
#let rel(t) = text(size: 6.5pt, t)

#figure(
  dg(
    spacing: (8mm, 16mm),
    node((0, 0), caja([Contribuyente], [Persona], [Fotografía y publica rebajas]), name: <p-con>, ..persona),
    node((1, 0), caja([Explorador], [Persona, sin cuenta], [Busca ofertas cercanas y va al local]), name: <p-exp>, ..persona),
    node((2, 0), caja([Validador], [Persona], [Confirma o reporta ofertas]), name: <p-val>, ..persona),
    node((3, 0), caja([Moderador], [Persona, rol `moderador`], [Aprueba o rechaza ofertas]), name: <p-mod>, ..persona),
    node((1.5, 1), align(center, text(size: 8pt, fill: white)[*RadarOfertas* \ #text(size: 6.5pt)[\[Sistema de software\]] \ #text(size: 6.5pt)[PWA, API y base de datos: publicar, aprobar, ver, reportar y purgar ofertas de 24 h]]), name: <sis>, width: 70mm, ..sistema),
    node((0, 2), caja([Servidor de teselas], [Sistema externo], [OpenStreetMap; CARTO como alternativa]), name: <e-tes>, ..externo),
    node((1, 2), caja([Cloudflare R2], [Sistema externo], [Fotos de las ofertas y respaldos]), name: <e-r2>, ..externo),
    node((2, 2), caja([Apps de navegación], [Sistema externo], [Google Maps, Waze, Apple Maps]), name: <e-nav>, ..externo),
    node((3, 2), caja([Locatario], [Persona afectada], [No usa el sistema; recibe compradores]), name: <p-loc>, fill: white, stroke: (paint: c-border, thickness: 0.6pt, dash: "dashed"), corner-radius: 6pt, width: 30mm),
    edge(<p-con>, <sis>, "-|>", rel[Publica \[HTTPS\]], label-side: center),
    edge(<p-exp>, <sis>, "-|>", rel[Consulta mapa y lista], label-side: center),
    edge(<p-val>, <sis>, "-|>", rel[Confirma y reporta], label-side: center),
    edge(<p-mod>, <sis>, "-|>", rel[Revisa la cola], label-side: center),
    edge(<sis>, <e-tes>, "-|>", rel[Mapa base \[HTTPS, PNG\]], label-side: center, label-pos: 0.6),
    edge(<sis>, <e-r2>, "-|>", rel[Fotos \[S3 API\]], label-side: center, label-pos: 0.6),
    edge(<sis>, <e-nav>, "-|>", rel[Ruta \[URI\]], label-side: center, label-pos: 0.6),
    edge(<e-nav>, <p-loc>, "--|>"),
  ),
  caption: [Diagrama de contexto (C4 nivel 1). Fuente: Guía E2, C5; PRD §2.2 y §9.2. El validador es un usuario con cuenta; confirmar (RF-8) y reportar (RF-9) no estaban construidos al 07-12-2026; ambos están en `main` desde el 09-12-2026.],
) <fig-c4-1>

=== Contenedores (C4 nivel 2)

#figure(
  dg(
    spacing: (8mm, 11mm),
    node((1, 0), caja([Personas], [Contribuyente, explorador, validador, moderador], [Desde el navegador del teléfono]), name: <c-per>, ..persona, width: 52mm),
    node((1, 1), caja([PWA móvil], [Contenedor: React + Leaflet, TypeScript, Tailwind], [Mapa y lista; captura, borrado de EXIF y compresión de la foto; cola del moderador]), name: <c-pwa>, fill: c-head, stroke: 0.6pt + c-accent, width: 48mm),
    node((1, 2), caja([API REST], [Contenedor: FastAPI serverless en Vercel, sin estado], [Sesión JWT, publicación, aprobación, consultas geoespaciales; endpoint de purga con token]), name: <c-api>, fill: c-head, stroke: 0.6pt + c-accent, width: 48mm),
    node((0, 3), caja([Base de datos], [Contenedor: PostgreSQL + PostGIS en Supabase (São Paulo)], [`geography` con GiST; solo correo y hash; RLS sin políticas]), name: <c-bd>, fill: c-head, stroke: 0.6pt + c-accent, width: 44mm),
    node((1, 4), caja([Purga y respaldo], [Contenedor: GitHub Actions], [Purga cada 30 min; `pg_dump` horario a R2 privado]), name: <c-pur>, fill: white, stroke: (paint: c-accent, thickness: 0.6pt, dash: "dashed"), width: 44mm),
    node(enclose: (<c-pwa>, <c-api>, <c-bd>, <c-pur>), stroke: (paint: c-border, thickness: 0.6pt, dash: "dashed"), inset: 8pt, corner-radius: 4pt, align(top + left, text(size: 7pt, fill: c-muted)[*RadarOfertas* \[Sistema de software\]])),
    node((-1.1, 1), caja([Servidor de teselas], [Sistema externo], [OSM, CARTO]), name: <c-tes>, ..externo, width: 26mm),
    node((2.9, 1), caja([Apps de navegación], [Sistema externo], [Google Maps, Waze]), name: <c-nav>, ..externo, width: 26mm),
    node((2.9, 3), caja([Cloudflare R2], [Sistema externo], [Fotos (bucket público, clave aleatoria) y respaldos (bucket privado)]), name: <c-r2>, ..externo, width: 30mm),
    edge(<c-per>, <c-pwa>, "-|>", rel[Usa \[HTTPS\]], label-side: center),
    edge(<c-pwa>, <c-api>, "-|>", rel[JSON + JWT \[HTTPS\]], label-side: center),
    edge(<c-api>, <c-bd>, "-|>", rel[Lee y escribe \[SQL/TLS, pooler\]], label-side: center),
    edge(<c-api>, <c-r2>, "-|>", rel[Sube y borra fotos \[S3 API\]], label-side: center),
    edge(<c-pwa>, <c-tes>, "-|>", rel[Teselas \[HTTPS, PNG\]], label-side: center),
    edge(<c-pwa>, <c-nav>, "-|>", rel[Abre la ruta \[URI\]], label-side: center),
    edge(<c-pwa>, <c-r2>, "-|>", rel[Lee fotos \[HTTPS\]], label-side: center, bend: 25deg),
    edge(<c-pur>, <c-api>, "--|>", rel[Invoca la purga \[HTTPS + token\]], label-side: center, bend: -40deg),
    edge(<c-pur>, <c-bd>, "--|>", rel[`pg_dump` \[SQL/TLS\]], label-side: center),
    edge(<c-pur>, <c-r2>, "--|>", rel[Sube el respaldo \[S3 API\]], label-side: center),
  ),
  caption: [Diagrama de contenedores (C4 nivel 2). Fuente: PRD §9.2; Guía E2, C5; código de `apps/` y `db/migrations/`. Borde y flechas punteadas: contenedor de la especificación 009, integrado en `main` el 09-12-2026; en producción corre la purga, no el respaldo.],
) <fig-c4-2>

El diagrama difiere de E2 en cuatro puntos, todos registrados. (1) La lectura de fotos desde R2 no estaba en ningún diagrama de E2 (P-9): la PWA las lee por una dirección pública con una clave aleatoria de 128 bits (PRD §13.3, decisión D5 de la 003). (2) La foto llega a la API en la misma solicitud `POST /ofertas` (`multipart/form-data`) y es la API la que la sube a R2 (D1 de la 003). (3) La API usa el pooler de Supabase y la API de datos de Supabase quedó cerrada con seguridad por filas sin políticas (migración `0002`; ADR-001, consecuencia 6). (4) La purga corre cada 30 min y no cada hora (P-39, C-18). El contenedor de purga y respaldo es el de la especificación 009 (PR \#28): `.github/workflows/purga-respaldo.yml` corre en un único job a los minutos :17 (purga y respaldo) y :47 (solo purga), y un cron diario de Vercel llama a la misma ruta como red de seguridad (`research.md` D6 y D7). Está en producción desde el release \#35: la primera purga, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, `quickstart.md` §6). El paso de respaldo se omite con un aviso mientras falten el bucket privado de R2 y sus secretos (PR \#37).

Rutas de la API en `main` (`apps/api/app/routers/`): `POST /auth/registro`, `POST /auth/sesion`, `GET /auth/yo`; `POST /ofertas`, `GET /ofertas/categorias`; `POST /ofertas/cercanas` (la posición va en el cuerpo y nunca en la URL, P-37) y `GET /ofertas/{id}`; `GET /moderacion/cola`, `POST /moderacion/ofertas/{id}/aprobar` y `…/rechazar`; y `GET /health`. La 008 agrega `POST /ofertas/{id}/reportes`, `GET /moderacion/revisiones` y `POST /moderacion/revisiones/{id}/suspender` y `…/restaurar`; la 009, `POST /purga` (y `GET` para el cron de Vercel), protegida con un token; la 010, `POST` y `GET /ofertas/{id}/confirmaciones` (RF-8); la 011, `DELETE /auth/cuenta` (baja voluntaria), y la 012, `GET /cuenta/ofertas` (Mis publicaciones). Sus contratos OpenAPI 3.0.3 están en `specs/*/contracts/` y en el Anexo G (@anexo-api). Las de la 008 y la 009 están en producción desde el release \#35 (09-12-2026); las de la 010 a la 012, integradas a `main` después (PR \#38 a \#40), todavía no (@alcance).

=== Modelo de datos

El modelo conceptual es el MER de E2 en notación de Chen (E2, lámina 2; C-12). La @fig-mer lo redibuja con los atributos dentro de cada entidad para que quepa en una página; las relaciones son rombos, la línea doble marca participación total y el doble borde, la entidad débil y su relación identificadora.

#let ent(nombre, atributos) = align(center, stack(dir: ttb, spacing: 4pt, text(size: 7.5pt, weight: "bold", nombre), line(length: 100%, stroke: 0.4pt + c-border), text(size: 6.5pt, atributos)))
#let rombo(t) = text(size: 7pt, t)
#let card(t) = text(size: 7pt, fill: c-accent, weight: "bold", t)

#figure(
  dg(
    spacing: (9mm, 7mm),
    node-stroke: 0.6pt + c-accent,
    node((0, 2), ent([USUARIO], [`id` · `email` (único) \ `password_hash` · `rol` \ `estado` · `created_at`]), name: <u>, fill: c-head, width: 30mm),
    node((4, 2), ent([OFERTA], [`id` · `descripcion` · `precio_ref` \ `ubicacion` geography(Point, 4326) \ `imagen_key` · `estado` · `created_at` \ `expires_at`]), name: <o>, fill: c-head, width: 40mm),
    node((7, 2), ent([CATEGORIA], [`id` · `nombre` \ `icono_slug` · `orden_ui`]), name: <c>, fill: c-head, width: 26mm),
    node((0, 5), ent([EVENTO_EMISOR], [`created_at` (clave parcial) \ `tipo`]), name: <ev>, fill: c-head, width: 30mm, extrude: (0, 2.5)),
    node((2, 0), rombo[publica], name: <r-pub>, shape: fletcher.shapes.diamond, fill: white),
    node((2, 1.35), rombo[aprueba \ #text(size: 6pt)[`revisado_at`]], name: <r-apr>, shape: fletcher.shapes.diamond, fill: white),
    node((2, 2.85), rombo[reporta \ #text(size: 6pt)[`motivo`, `created_at`]], name: <r-rep>, shape: fletcher.shapes.diamond, fill: white),
    node((2, 4.2), rombo[confirma \ #text(size: 6pt)[`created_at`]], name: <r-con>, shape: fletcher.shapes.diamond, fill: white),
    node((5.6, 2), rombo[clasifica], name: <r-cla>, shape: fletcher.shapes.diamond, fill: white),
    node((0, 3.6), rombo[registra], name: <r-reg>, shape: fletcher.shapes.diamond, fill: white, extrude: (0, 2.5)),
    edge(<u>, <r-pub>, "-", card[1], label-pos: 0.2),
    edge(<r-pub>, <o>, "=", card[N], label-pos: 0.8),
    edge(<u>, <r-apr>, "-", card[1], label-pos: 0.2),
    edge(<r-apr>, <o>, "-", card[N], label-pos: 0.8),
    edge(<u>, <r-rep>, "-", card[N], label-pos: 0.2),
    edge(<r-rep>, <o>, "-", card[M], label-pos: 0.8),
    edge(<u>, <r-con>, "-", card[N], label-pos: 0.2),
    edge(<r-con>, <o>, "-", card[M], label-pos: 0.8),
    edge(<c>, <r-cla>, "-", card[1], label-pos: 0.3),
    edge(<r-cla>, <o>, "=", card[N], label-pos: 0.7),
    edge(<u>, <r-reg>, "-", card[1], label-pos: 0.3),
    edge(<r-reg>, <ev>, "=", card[N], label-pos: 0.7),
  ),
  caption: [Modelo entidad-relación (Chen, atributos dentro de la entidad). Fuente: PRD §8.1 y §8.2; E2, lámina 2; `db/migrations/0001_esquema_inicial.sql`. Persisten USUARIO y EVENTO_EMISOR (90 días); OFERTA y sus votos se purgan a las 24 h; CATEGORIA es un catálogo fijo de 7 filas.],
) <fig-mer>

El esquema de `db/migrations/` implementa este modelo en seis tablas: `usuario`, `categoria`, `oferta`, `reporte`, `confirmacion` y `evento_emisor`. Las relaciones N:M `reporta` y `confirma` son tablas con PK compuesta (`user_id`, `oferta_id`), que garantiza un voto por cuenta (RB-2, RF-8); `aprueba` queda como `revisado_por` y `revisado_at` en `oferta`; `evento_emisor` tiene PK (`user_id`, `created_at`). La migración `0001` crea el índice GiST sobre `oferta.ubicacion` y un B-tree sobre `expires_at`; la `0002` activa la seguridad por filas en las seis tablas, y la `0003` carga las 7 categorías provisionales (P-25). La `0004` (008) amplía el _check_ de `oferta.estado` con `oculta` (P-4, C-18) y agrega a `oferta` `n_reportes`, `revision_pendiente` e `inapropiado_desestimado`, sin tablas nuevas (spec 008, `research.md`; PR \#26). Se aplicó en Supabase el 09-12-2026, antes del primer release (`db/migrations/README.md`). Queda una diferencia con el modelo final: un comentario de la `0001` todavía da P-2 por abierta, aunque se cerró el 12-11-2026 (PRD §13.3).

=== Flujo principal

La @fig-secuencia muestra el flujo principal: publicar, aprobar y ver en el mapa. Actualiza la secuencia de E2 (Guía E2, C5) con las rutas implementadas, que reemplazaron a `GET /ofertas?estado=pendiente` y a los `PATCH` del diagrama original (PRD §9.3; decisión D1 de la 004).

#let msg(de, a, y, t, ..args) = edge((de, y), (a, y), "-|>", text(size: 6.5pt, t), label-side: if de < a { left } else { right }, label-sep: 1pt, ..args)
#let ret(de, a, y, t) = edge((de, y), (a, y), "--|>", text(size: 6.5pt, t), label-side: if de < a { left } else { right }, label-sep: 1pt)
#let nota(x, y, t) = node((x, y), text(size: 6.5pt, t), fill: c-warn-bg, stroke: 0.4pt + c-warn, inset: 3pt)

#figure(
  dg(
    spacing: (12mm, 4.6mm),
    // Participantes
    ..(
      ([Contribuyente], 0), ([Moderador], 1), ([Explorador], 2),
      ([PWA], 3.2), ([API REST], 4.8), ([BD (PostGIS)], 6.2), ([R2], 7.2),
    ).map(((t, x)) => node((x, 0), text(size: 7pt, weight: "bold", t), fill: c-head, stroke: 0.6pt + c-accent, inset: 4pt, shape: rect)),
    ..(0, 1, 2, 3.2, 4.8, 6.2, 7.2).map(x => edge((x, 0), (x, 24), stroke: (paint: c-border, thickness: 0.5pt, dash: "dashed"))),
    // Publicar
    msg(0, 3.2, 1, [Foto, texto, categoría y pin]),
    nota(3.2, 2, [Borra EXIF; comprime a ≤ 500 KB]),
    msg(3.2, 4.8, 3, [`POST /ofertas` (multipart, JWT)]),
    msg(4.8, 6.2, 4, [Estado de la cuenta]),
    ret(4.8, 3.2, 5, [403 si está suspendida · 429 (008)]),
    msg(4.8, 7.2, 6, [`PutObject` (foto, clave aleatoria)]),
    msg(4.8, 6.2, 7, [`INSERT` oferta `pendiente` + `evento_emisor`]),
    ret(4.8, 3.2, 8, [201 `pendiente`]),
    ret(3.2, 0, 9, [«Tu oferta está en revisión»]),
    // Aprobar
    msg(1, 3.2, 11, [Abre la cola]),
    msg(3.2, 4.8, 12, [`GET /moderacion/cola`]),
    msg(4.8, 6.2, 13, [Pendientes vigentes por `created_at`]),
    ret(4.8, 3.2, 14, [Cola por antigüedad]),
    msg(1, 3.2, 15, [Aprueba]),
    msg(3.2, 4.8, 16, [`POST …/{id}/aprobar`]),
    msg(4.8, 6.2, 17, [`aprobada`, `revisado_por`, `revisado_at`]),
    // Ver en el mapa
    msg(2, 3.2, 19, [Abre o recarga el mapa]),
    msg(3.2, 4.8, 20, [`POST /ofertas/cercanas` \{lat, lon, radio\}]),
    msg(4.8, 6.2, 21, [`ST_DWithin`: aprobadas y vigentes]),
    ret(4.8, 3.2, 22, [GeoJSON (≤ 5 s desde la recarga)]),
    msg(3.2, 7.2, 23, [GET foto por dirección pública], bend: 0deg),
  ),
  caption: [Diagrama de secuencia UML del flujo principal. Fuente: PRD §9.3; Guía E2, C5; `apps/api/app/routers/`. La respuesta 429 corresponde a RF-11, de la especificación 008.],
) <fig-secuencia>

=== Relación entre la arquitectura y los RNF críticos

La @tab-arq-rnf explica cómo cada decisión de arquitectura atiende un RNF crítico (E2, lámina 10; PRD §9.4) y en qué estado quedó en lo construido. Los valores medidos van en @medicion-rnf.

#tabla([Arquitectura frente a los RNF críticos])[
  #data-table(
    columns: (17%, 32%, 12%, 11%, 28%),
    size: 8pt,
    header: ([RNF], [Decisión de arquitectura y por qué la atiende], [Contenedor], [Prueba], [Estado en lo construido]),
    [RNF-R-1: p95 ≤ 400 ms con 10 usuarios], [Consulta con `ST_DWithin` sobre `geography` con índice GiST, O(log n + k) frente a O(n) (CI-1); API sin estado que escala por función], [API, BD], [TC-13 (k6)], [Consulta e índice en `main` (migración `0001`). Medición: #pend(body: [Por confirmar (medición)])],
    [RNF-R-4: ≤ 3 s en frío], [Supabase no escala a cero: el único arranque en frío es la función de Vercel, en `gru1` junto a la BD en São Paulo (ADR-001)], [BD, API], [TC-13], [PoC: p95 2,36 s. En producción: #pend(body: [Por confirmar (medición)])],
    [RNF-S-4: 0 % de EXIF con GPS], [Borrado y compresión en el navegador antes de subir; el servidor nunca recibe la foto original], [PWA], [TC-01], [Construido (002). PoC: 0 fotos con GPS; una foto publicada en producción el 17-11-2026 se leyó sin GPS ni EXIF de cámara (006, `quickstart.md`, registro del 17-11-2026)],
    [RNF-S-1: solo correo y hash], [Tabla `usuario` con cinco columnas; hash Argon2id; la API de datos de Supabase cerrada con RLS], [BD, API], [Revisión del esquema], [Construido (001; migraciones `0001` y `0002`)],
    [RNF-S-2: máx. 3 en 10 min], [Ventana deslizante sobre `evento_emisor`, que ya registra cada publicación; HTTP 429], [API], [TC-08], [Construido (008, PR \#26): TC-08 (20 publicaciones concurrentes, 3 aceptadas y 17 con 429) pasa en el CI (`test_limite.py`). Desplegado el 09-12-2026],
    [RF-10 y RNF-R-3: purga ≤ 25 h; BD ≤ 100 MB], [Filtro por `expires_at` en toda consulta pública; purga cada 30 min desde GitHub Actions; cron diario de Vercel como respaldo], [Purga, BD], [TC-05, TC-18], [Filtro y purga construidos (009, PR \#28), con cobertura de 98 % en `app/purga.py`. Margen normal: entre 24 h y 24 h 30 min más el atraso del cron; si GitHub salta ejecuciones, peor caso de unas 48 h (`research.md` D2 y D6). En producción desde el 09-12-2026: la primera purga, a mano, borró 7 ofertas y 7 fotos],
    [RNF-D-2: RPO ≤ 60 min], [`pg_dump` horario a un bucket privado de R2, solo de lo que persiste (ADR-007)], [Purga], [Restauración cronometrada], [Construido (009): respaldo y restauración probados en el CI con una base casi vacía. No corre en producción: falta el bucket privado de R2 y el workflow lo omite con un aviso (PR \#37); RPO y RTO reales: #pend(body: [Por confirmar (medición): respaldo real contra Supabase y R2, T026 de la 009])],
    [RF-3: visible ≤ 5 s desde la recarga], [El mapa solo devuelve `aprobada`; sin caché de borde en las respuestas con ofertas (ADR-006)], [API, BD], [Por definir (P-23)], [Construido (004, 005). Medición: #pend(body: [Por confirmar (medición)])],
  )
] <tab-arq-rnf>

La arquitectura es consistente con el modelo de datos: `expires_at` y la purga viven en el contenedor de purga; la ubicación `geography` en PostGIS; el `estado` de la oferta implementa la aprobación previa; y la PK compuesta de `reporte` y `confirmacion` hace que la base garantice un voto por cuenta (Guía E2, C5).
