#import "../e4.typ": *

= Análisis económico e implicancias <economia>

== Presupuesto estimado frente a ejecutado <presupuesto>

#guia(
  criterio: [C8 · 8 % (KPI 2.2). Destacado: «presupuesto estimado versus ejecutado con desglose por ítem y por rol, desviaciones explicadas».],
  exige: [Presupuesto estimado frente a ejecutado (enunciado §6, E4).],
  fuentes: [SRS §9.3 (horas-hombre por rol e infraestructura); horas reales de la bitácora (Anexo H). *Observación abierta de E1* (PRD §16.1, R1-C7; P-7): el valor hora de \$15.000 no tiene fuente; citar una fuente de remuneraciones en `refs.yml`.],
)

El presupuesto estimado es el del SRS §9.3: seis integrantes, cada uno con 16 semanas efectivas de 10 h semanales, es decir 160 h por persona y 960 h-hombre en total. Las horas se valorizan a \$15.000 CLP/h, supuesto equivalente a un sueldo bruto de unos \$2.400.000 mensuales de un ingeniero informático junior dividido por 160 h. Es un *costo valorizado*, no un desembolso del equipo. El SRS pedía respaldar ese valor con una fuente de remuneraciones antes de E2; no se hizo, y la observación C7 de la corrección de E1 sigue abierta (PRD §13.1, P-7; §16.1). Fuente de remuneraciones que respalde o corrija el valor hora: #pend(body: [Por confirmar (equipo: fuente del valor hora, P-7)]).

El equipo no llevó un registro de horas por persona durante el semestre. El único dato ejecutado que existe es el que se declaró en E3: entre E2 y E3 se trabajó una semana de desarrollo, con 2 h diarias de lunes a viernes por integrante, unas 60 h del equipo, frente a las 180 h que el plan asignaba a los sprints 1 y 2 en ese tramo (−120 h, −67 %). La causa fue que el desarrollo empezó una semana antes de E3, y se compensó con la línea de corte del 12-11-2026 (E3, lámina 10; PRD §14.2). Las horas de la fase de diseño (E1, E2 y PoC) y las posteriores a E3 no se registraron (E3, lámina 10).

#tabla([Presupuesto estimado frente a ejecutado, por rol])[
  #data-table(
    columns: (24%, 13%, 13%, 13%, 13%, 24%),
    header: ([Rol], [Horas estimadas], [Horas ejecutadas], [Costo estimado], [Costo ejecutado], [Causa de la desviación]),
    [Jefe de proyecto], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [Líder técnico], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [Líder de calidad], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [Líder de datos y seguridad], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [Líder de operación], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [Líder de arquitectura e integración], [160 h], [#pend(body: [Por confirmar (equipo)])], [\$2.400.000], [#pend(body: [Por confirmar (equipo)])], [Sin registro de horas por persona],
    [*Total*], [*960 h*], [Registradas: 60 h entre E2 y E3. Resto: #pend(body: [Por confirmar (equipo)])], [*\$14.400.000*], [Registrado: unos \$900.000 (60 h). Resto: #pend(body: [Por confirmar (equipo)])], [Desarrollo iniciado una semana antes de E3; 4 de 12 RF Must sin construir al 07-12-2026 (PRD §15, C-17), integrados a `main` recién el 09-12-2026 (PR \#26 y \#28)],
  )
] <tab-presupuesto-rol>

Fuente de lo estimado: SRS §9.3. El SRS incluye un sexto rol, líder de arquitectura e integración, que la plantilla del informe no listaba. La desviación de alcance sí está documentada aunque la de horas no. Al 07-12-2026 había 8 de los 12 RF Must construidos (PRD §14.4). Los otros cuatro se integraron a `main` el 09-12-2026, un día antes de la entrega: RF-9, RF-11 y RF-13 con la especificación 008 (PR \#26) y RF-10, junto con el respaldo (RNF-D-2), con la 009 (PR \#28). En `main` están los 12, construidos y probados en el CI. Los 12 llegaron a producción con el primer release, el 09-12-2026 (PR \#35), con la `0004` aplicada antes en Supabase (spec 006, quickstart, registro; `db/migrations/README.md`); el respaldo horario es lo único que no corre allí.

#tabla([Infraestructura, licencias y servicios: estimado frente a ejecutado])[
  #data-table(
    columns: (26%, 18%, 18%, 38%),
    header: ([Ítem], [Estimado], [Ejecutado], [Comentario]),
    [Hosting de la PWA y funciones de la API], [\$0 (Vercel Hobby)], [\$0 (Vercel Hobby)], [Dos proyectos: `radarofertas-web` y `radarofertas-api` (AGENTS.md, «Producción»)],
    [Base de datos], [\$0 (Neon Free, 1 GB)], [\$0 (Supabase Free)], [Cambio de proveedor por la cuota de cómputo de Neon (ADR-001; PRD §15, C-1)],
    [Almacenamiento de fotos], [\$0 (Cloudflare R2, 10 GB)], [\$0 (Cloudflare R2)], [Bucket público con nombres no adivinables (PRD §13.3, P-9)],
    [Dominio], [\$0 (subdominio de Vercel)], [\$0 (`*.vercel.app`)], [Dominio propio en «Could» (PRD §4.3)],
    [Monitoreo, CI y repositorio], [\$0 (UptimeRobot, GitHub Actions)], [\$0 (GitHub Actions, repositorio privado)], [UptimeRobot configurado: #pend(body: [Por confirmar (equipo)]). Plan de la cuenta de GitHub y minutos reales de Actions sin verificar (spec 006, T021; spec 009, research D6)],
    [Prototipo y diseño], [\$0 (Figma, plan educativo)], [#pend(body: [Por confirmar (equipo)])], [—],
    [Equipos propios (valorizado)], [\$400.000], [\$400.000], [6 notebooks de unos \$600.000, 36 meses de vida útil, 4 meses de uso (SRS §9.3). Es valorización, no gasto],
    [Contingencia de operación], [US\$ 12/mes (Neon Launch)], [No se usó], [Quedó obsoleta con ADR-001; el escenario de pago es Supabase Pro a US\$ 25/mes (PRD §15, nota final)],
    [*Total*], [*\$14.800.000 valorizado* (horas + equipos)], [Infraestructura: \$0], [Facturación en US\$ 0 y sin tarjeta asociada según los paneles: #pend(body: [Por confirmar (equipo: spec 006, quickstart 3.3)])],
  )
] <tab-presupuesto-item>

E3 informó el hosting en US\$ 0 (E3, lámina 10). La comprobación formal en los paneles de facturación de Vercel, Supabase y Cloudflare, que la spec 006 define como paso 3.3 de su `quickstart`, no tiene registro.

== Costo de operación proyectado <costo-operacion>

#guia(
  criterio: [C8 · 8 %: «costo de operación proyectado».],
  exige: [Costo de operación proyectado (enunciado §6, E4), con los límites del nivel gratuito y el umbral en que habría que pagar.],
  fuentes: [PRD §10.1 (letra chica de los niveles gratuitos) y la nota al pie de §15 (escenario de pago: Supabase Pro, US\$ 25/mes); ADR-001, ADR-004 (condición de egress); `docs/poc/datos/egress.csv`; E3, lámina «Costos».],
)

El costo de operación proyectado para el piloto es *US\$ 0 al mes*, mientras el uso se mantenga bajo las cuotas de los niveles gratuitos (SRS §9.3; PRD §3.2; restricción de costo, ADR-002). La carga del piloto es baja: unas 1.500 consultas geográficas al día y 50 publicaciones diarias, según la cadena de dimensionamiento (@dimensionamiento; PRD §2.3), cuyas cifras son hipótesis salvo el egress.

#tabla([Cuotas de los niveles gratuitos frente al uso estimado])[
  #data-table(
    columns: (18%, 27%, 27%, 28%),
    header: ([Servicio], [Límite del nivel gratuito], [Uso estimado o medido], [Umbral y respuesta]),
    [Supabase Free], [5 GB de egress al mes], [0,64 GB/mes (13 %), proyección de la PoC], [Disparador de R-13: más de 3 GB al día 20. Umbral decisivo de ADR-004: 2,5 GB/mes],
    [Supabase Free], [500 MB de base de datos], [Menos de 1 MB en el pico (150 ofertas)], [RNF-R-3 fija 100 MB. Sin purga, la base crece (ver abajo)],
    [Supabase Free], [50.000 MAU], [500 MAU (hipótesis)], [Margen amplio],
    [Supabase Free], [Pausa tras 7 días de baja actividad; sin respaldos], [—], [El workflow `purga-respaldo.yml` toca la base cada 30 min y la respalda cada hora (R-13, R-14; spec 009, PR \#28). La purga corre contra producción desde el release \#35 (09-12-2026); el respaldo no, porque faltan el bucket privado de R2 y sus secretos (spec 009, quickstart §6)],
    [Cloudflare R2], [10 GB; 1 M escrituras y 10 M lecturas al mes; egress gratis], [25 MB/día de fotos; 75 MB vivos en el pico], [Uso bajo 5 % con purga (PRD §10.1)],
    [Vercel Hobby], [Uso personal, no comercial; la función se pausa hasta 30 días si excede una cuota], [Proyecto académico sin ingresos], [Si se monetiza, plan pagado],
    [GitHub Actions], [Repositorio privado: 2.000 min/mes con el plan Free y 3.000 con Pro; cada job se redondea al minuto (spec 009, research D6)], [Un único job cada 30 min (purga, y respaldo una vez por hora): 1.440 min/mes, 1.488 en un mes de 31 días, si cada ejecución dura menos de 60 s; más los minutos del CI], [Con Free quedan unos 500 min para el CI y el margen total es de 12 a 15 % (research D6). Si se agota, se detienen la purga, el respaldo y el CI hasta el mes siguiente. Plan de la cuenta: #pend(body: [Por confirmar (equipo: spec 006, T021)]). Minutos reales por ejecución: #pend(body: [Por confirmar (medición: spec 009, quickstart 4.5)])],
    [Teselas OSM], [Política de uso razonable @osm-tiles], [Peticiones desde el navegador], [Conmutación a CARTO construida (spec 005, FR-010)],
  )
] <tab-cuotas>

Fuente de los límites: PRD §10.1 (Guía E2, preguntas 2 y 6). Fuente de los usos: PRD §2.3 y `docs/poc/resultados.md`.

*Memoria de cálculo del margen.* El egress de la base es la cuota crítica (E2, lámina 3). La PoC lo proyectó en 0,64 GB/mes con 1.500 consultas diarias de 12,7 KB cada una más los respaldos (`docs/poc/resultados.md`, prueba 4). Como crece en proporción al número de consultas, el margen frente al umbral decisivo de 2,5 GB es de 2,5 / 0,64 ≈ 3,9 veces la carga supuesta (PRD P-6), y frente al límite de 5 GB, de unas 7,8 veces. La carga con que se midió esa proyección sigue por confirmar (P-6), y la respuesta medida tenía 117 ofertas en 5 km, más que las ~50 activas que estima el dimensionamiento.

*Memoria de cálculo de la cuota de Actions* (spec 009, research D6). La purga corre a los :17 y :47 de cada hora, y el respaldo solo a los :17, dentro del mismo job: 48 ejecuciones al día × 30 días = 1.440 ejecuciones, que son 1.440 min facturables si cada una dura menos de 60 s, porque GitHub redondea cada job al minuto siguiente (1.488 en un mes de 31 días). Con 2.000 min/mes del plan Free quedan unos 500 para el CI, y el margen total queda entre 12 y 15 % según cuántas veces corra el CI. Se usa un solo job porque dos jobs se redondearían por separado: 1.440 + 720 = 2.160 min/mes, más que la cuota Free. Con el plan Pro (3.000 min) quedarían unos 1.500 para el CI. La duración real de cada ejecución y el plan de la cuenta siguen sin confirmar (spec 009, quickstart 4.5; spec 006, T021). Si la cuota no alcanza, la purga podría pasar a Vercel Schedules y dejar en Actions solo el respaldo (720 min/mes), lo que cambia el stack y exige una decisión del equipo con su ADR (research D6).

*Efecto de la purga en producción* (PRD §15, C-15). La purga corre en producción desde el release \#35 (09-12-2026); la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, quickstart §6). Si dejara de correr, las fotos no se borrarían de R2: con la carga dimensionada de 25 MB diarios, los 10 GB de R2 se llenarían en unos 400 días (10.000 MB / 25 MB/día); la base crecería unos 50 KB al día. A la carga real del cierre, sin piloto en marcha, ninguno de los dos alcanza un límite. Con la purga en marcha, una oferta y su foto se borran entre 24 h y 24 h 30 min después de creadas, más el atraso del cron (research D2), y cada ejecución barre las fotos huérfanas de más de 24 h (research D5). El riesgo de que la purga no corra es legal y ético (@etica), no de costo.

*Escenario de pago.* Si se supera el egress o la pausa de Supabase se vuelve un problema, el escenario es Supabase Pro a US\$ 25/mes, que trae respaldos diarios de 7 días y no pausa el proyecto (PRD §12.1, T2; §15, nota final; Guía E2). Al año son US\$ 300, unos \$300.000 CLP con el tipo de cambio supuesto de \$1.000/USD (PRD §13.1). Reemplaza la contingencia de unos US\$ 12/mes de Neon Launch del SRS §7.4, que quedó obsoleta con ADR-001. El plan B de arquitectura, ALT-4 (monolito Django + HTMX en Oracle Always Free), también tiene costo cero, pero es otra arquitectura (ADR-004; PRD §9.1).

*Costo de mantención.* Después del semestre se supone un mantenedor voluntario con unas 2 h semanales (PRD §2.1; SRS §2.3). Valorizado con el mismo supuesto de \$15.000/h, son unas 104 h y \$1.560.000 al año. No es un desembolso, y el valor hora sigue sin fuente (P-7).

== Análisis costo-beneficio <costo-beneficio>

#guia(
  criterio: [C8 · 8 %. Destacado: compara el costo del proyecto «con el valor aportado a los usuarios del escenario, en términos que estos reconocerían».],
  exige: [Análisis costo-beneficio (enunciado §6, E4). Expresar el valor en términos del usuario (por ejemplo, ahorro por compra), con su fuente.],
  fuentes: [REF-2 (INE: gasto en alimentación), REF-3 (SERNAC: dispersión de precios); resultados de @validacion.],
)

*Costo.* El proyecto tiene un costo valorizado estimado de \$14.800.000 (960 h a \$15.000/h y \$400.000 de equipos; SRS §9.3); el ejecutado no se puede calcular porque no hubo registro de horas (@presupuesto). La operación cuesta US\$ 0 al mes bajo las cuotas gratuitas (@costo-operacion): una vez construido, cada usuario adicional no agrega costo monetario hasta acercarse a esas cuotas.

*Beneficio en términos del usuario.* En las capitales regionales, el 21,2 % del gasto mensual de un hogar, \$307.947 de \$1.451.782, va a alimentos y bebidas no alcohólicas @ine-epf-2023. Si un hogar comprara con rebaja de góndola el 10 % de ese gasto, con un descuento medio de 30 %, ahorraría unos \$9.200 al mes (\$307.947 × 0,10 × 0,30; SRS §7.4). La dispersión de precios que da sentido al servicio está documentada, aunque fuera de Concepción: una canasta de 37 productos varió \$21.699 según el lugar de compra en la Región Metropolitana @sernac-2021.

*Comparación.* Con esas cifras, el costo valorizado equivale al ahorro de unos 1.600 hogares durante un mes (\$14.800.000 / \$9.200 ≈ 1.609). Si los 500 usuarios mensuales que supone el dimensionamiento fueran hogares que logran ese ahorro, el costo se igualaría en unos tres meses de operación. Para el locatario, el beneficio es vender antes del vencimiento productos que de otro modo se pierden (SRS §7.4), y para el entorno, menos desperdicio de perecibles (SRS §7.3).

*Límites del análisis.* Esta comparación es de orden de magnitud y descansa en supuestos que no se validaron: el 10 % de compra con rebaja y el 30 % de descuento son supuestos del equipo (SRS §7.4; PRD §1.4), los 500 usuarios mensuales son una hipótesis (PRD §2.3), que las rebajas no publicadas sean frecuentes en Concepción sigue sin evidencia propia (EV-3, EV-4; P-18), y la validación con usuarios no se ejecutó (@validacion). Además, el costo del proyecto es valorizado: no hubo desembolso, porque las horas son las de la asignatura. Por eso el análisis no concluye que el proyecto se pague; concluye que, con costo de operación cero, basta un uso modesto para que el beneficio supuesto supere el costo, y que la cifra que más falta medir es el ahorro real por hogar.

== Registro final de riesgos <riesgos>

#guia(
  criterio: [Artefacto 6 (@tab-artefactos), exigido para aprobar. Apoya C3 y C10.],
  exige: [Registro final de riesgos (enunciado §6, E4): técnicos, de datos, legales, de disponibilidad de usuarios y de equipo, con probabilidad, impacto, mitigación y condición de activación (§4.1, actividad 6). Indicar cuáles se materializaron. La evolución va en el Anexo C.],
  fuentes: [PRD §12; PRD §15, C-10 (cambios del registro desde E1); E3, lámina «Riesgos».],
)

El registro parte del PRD §12, que consolida E2 (lámina 12), la Guía E2 y el SRS §12. Exposición = probabilidad × impacto, con Baja 1, Media 2 y Alta 3 (E2, lámina 12). Donde el PRD solo da la exposición, sin desglose de probabilidad e impacto, se indica en la columna del riesgo. La columna «Estado final» refleja la evidencia del repositorio al 09-12-2026.

#tabla([Registro final de riesgos])[
  #data-table(
    columns: (7%, 26%, 10%, 9%, 9%, 25%, 14%),
    header: ([ID], [Riesgo], [Categoría], [Prob.], [Impacto], [Mitigación y condición de activación], [Estado final]),
    [R-15], [Demora en la aprobación de ofertas (exposición 9)], [Operación], [Alta], [Alta], [Turnos de aprobación antes de la semana 13; cola por antigüedad. Se activa con una mediana de espera mayor que 15 min en una semana], [Abierto. Cola construida (RF-15); turnos sin definir (P-1) y sin aviso al moderador (P-32). Sin piloto, la espera no se midió],
    [R-3], [Validación sin voluntarios o con el mapa vacío (exposición 6)], [Usuarios], [Media], [Alta], [Muestreo en el campus; sembrar ofertas reales de 15 locales. Se activa con menos de 3 voluntarios en la semana 12 o menos de 10 ofertas a 1 km], [*Materializado*: la validación no se ejecutó (PRD §14.4). Desde el 09-12-2026 hay datos sintéticos de demostración para la base local (`db/seeds/demo.sql`, PR \#31), que no se han usado con usuarios],
    [R-2], [Ofertas falsas o spam (exposición 4)], [Datos], [Media], [Media], [3 reportes ocultan; «agotada» no advierte (RB-7); el moderador filtra. Se activa con más de 10 % de ofertas semanales rechazadas como spam o falsas], [Abierto. La aprobación previa funciona en producción. Los reportes, el límite de 3 publicaciones en 10 min y las advertencias están en `main`, probados en el CI (spec 008, PR \#26; TC-08 en `test_limite.py`) y en producción desde el release \#35, con la `0004` aplicada; sin probar en producción],
    [R-11], [Incumplimiento de la Ley 21.719 (exposición 4)], [Legal], [Media], [Media], [Argon2id, DPA de Supabase, política de privacidad. Se activa con una vulnerabilidad en la autenticación], [Abierto y agravado: la ley rige desde el 01-12-2026, la política y los términos no tienen texto en `main` (el borrador del PR \#25 no está integrado) y el respaldo, que guarda correos y hashes, todavía no corre (@etica). La purga corre en producción desde el 09-12-2026. Argon2id implementado],
    [R-13], [Supabase restringe o pausa el proyecto (exposición 3)], [Técnico y costo], [Baja], [Alta], [Egress al 13 % sin caché de borde (ADR-006); el job horario mantiene actividad. Se activa con más de 3 GB de egress al día 20], [Abierto, sin activación registrada. La purga, que mantiene la actividad, corre contra producción desde el release \#35; su primera ejecución programada: #pend(body: [Por confirmar])],
    [R-4], [Fotos con rostros o patentes (exposición 3, antes 6)], [Legal], [—], [—], [El moderador rechaza la foto antes de publicarla; aviso al capturar. Se activa con una denuncia por privacidad de terceros], [Mitigado en el diseño: aviso en el paso de foto y en la cola (specs 002 y 004). Sin detección automática],
    [R-1], [Denegación de GPS (exposición 4, antes 6)], [Técnico], [—], [—], [Pin manual sobre el mapa centrado en la Plaza de la Independencia. Se activa con más de 35 % de denegación], [Mitigado: pin manual construido (spec 002, FR-009). Tasa de denegación sin medir],
    [R-5], [Sobrecarga académica (exposición 4)], [Equipo], [—], [—], [Tareas de 4 h o menos; reunión semanal. Se activa con un integrante con avance menor que 50 % en el sprint], [*Materializado*: el desarrollo empezó una semana antes de E3 y 4 RF Must no se construyeron a tiempo; se integraron a `main` el 09-12-2026, un día antes de la entrega, y no alcanzaron a desplegarse (E3, lámina 10; PRD §15, C-17; PR \#26 y \#28)],
    [R-14], [Pérdida de datos sin respaldos (exposición 2)], [Datos], [—], [—], [`pg_dump` horario a R2 privado. Se activa si el job falla 2 veces seguidas (propuesta, P-16)], [Abierto. El respaldo horario está en `main` y probado en el CI: la copia trae solo `usuario`, `evento_emisor` y `categoria` y se restaura en una base nueva (spec 009, quickstart §6). No corre contra Supabase: falta el bucket privado de R2 y sus secretos, y desde el PR \#37 el workflow omite el respaldo con un aviso, sin correo de falla. El RTO no se ha medido (spec 009, T026)],
    [R-9], [El registro espanta usuarios], [Usuarios], [—], [—], [Mapa sin cuenta (ADR-003) y 60 consultas/min por IP. Se activa con un rebote en el registro mayor que 40 %], [Mitigado: mapa, lista y ficha sin cuenta. El límite por IP (RNF-S-6) no se construyó],
    [R-6], [Bloqueo de teselas OSM], [Técnico], [Baja], [Media], [Caché local y conmutación a CARTO. Se activa con HTTP 429 desde OSM], [Mitigado: conmutación construida (spec 005, FR-010)],
    [R-7], [Cámara en Safari iOS], [Técnico], [Media], [Media], [Selector de galería si falla la captura. Se activa con fallas de apertura de cámara en iOS], [Mitigado en el diseño (spec 002, FR-001); sin prueba registrada en iPhone del sistema final],
    [R-8], [Cuota de almacenamiento], [Técnico y costo], [Baja], [Media], [Foto de 500 KB o menos y purga a 24 h. Se activa con un uso mayor que 80 % del nivel], [Abierto: el límite de 500 KB se aplica en la API. La purga que borra las fotos corre en producción desde el release \#35 (@costo-operacion)],
    [N-1], [Se agota la cuota de GitHub Actions (nuevo, spec 009)], [Técnico y costo], [—], [—], [Un único job por ejecución; con el plan Free la purga usa 1.440 a 1.488 de 2.000 min/mes y deja un margen total de 12 a 15 %. Se activa con un consumo del mes que amenace la cuota], [Abierto. Si se agota, se detienen la purga, el respaldo y el CI hasta el mes siguiente. Pasar la purga a Vercel Schedules exige decisión del equipo y ADR (research D6)],
    [N-2], [Un `schedule` atrasado deja una oferta más de 25 h (nuevo, spec 009)], [Legal], [—], [—], [Ejecuciones cada 30 min, que toleran unos 30 min de atraso; cron diario de Vercel como respaldo; alerta si una oferta sigue 40 min después de vencer. Se activa si GitHub atrasa o se salta ejecuciones más de ~30 min seguidos], [Abierto. El cron de Vercel acota el peor caso a ~48 h, no a 25 h; la alerta avisa, pero no lo impide (research D6, D7 y D8)],
    [R-10], [Cambio de condiciones de un proveedor], [Costo], [Baja], [Alta], [Docker Compose para migrar en menos de un día. Se activa con un aviso del proveedor o un costo mayor que US\$ 0], [Mitigado en parte: el entorno local arranca desde un volumen vacío (spec 006, registro del 15-11-2026); no se probó en una máquina limpia],
    [R-12], [Neon excede 100 CU-h], [Costo], [—], [—], [Migración a Supabase (ADR-001)], [*Materializado en el diseño* y cerrado (PRD §15, C-1)],
  )
] <tab-riesgos>

Fuente de probabilidad, impacto, mitigación y disparador: PRD §12, salvo N-1 y N-2, que son riesgos nuevos declarados en la revisión del PR \#28 (spec 009, research D6); no tienen ID en el PRD ni probabilidad e impacto estimados, y quedan para que el equipo los decida. Los umbrales nuevos de los disparadores (15 min, 10 %, 10 ofertas a 1 km, 2 fallos del respaldo) siguen como propuesta de la Guía E2 y no se adoptaron formalmente (PRD §13.5, P-16).

Además de los del registro, E3 declaró dos riesgos materializados que no tenían ID (E3, lámina 11). El pooler de Supabase en modo transacción no admite sentencias preparadas, y la API las desactivó en la conexión (commit `f977ae4`, ADR-001). Y no había datos de prueba, así que para la demostración las ofertas se cargaron a mano. Esto cambió el 09-12-2026: `db/seeds/demo.sql` carga 3 cuentas y 23 ofertas sintéticas, solo en la base local y nunca en Supabase ni en el CI (PR \#31).

Al cierre aparece un riesgo que el registro no tenía como tal: sin purga en producción quedan datos más allá de las 25 h comprometidas (PRD §15, C-15). Afecta a R-8 y a R-11. Su mitigación, la especificación 009, está construida en `main` y falta llevarla a producción; aun en marcha, deja abierto N-2.

== Implicancias éticas y legales <etica>

#guia(
  criterio: [C9 · 6 % (KPI 4.1, 4.2, 4.3). Destacado: analiza datos personales, sesgo, exclusión, accesibilidad y dependencia; fundamenta en la normativa o en códigos profesionales; «asume responsabilidad por el impacto de la solución, incluyendo lo que decidió no hacer y por qué».],
  exige: [Implicancias éticas y legales de la solución construida (enunciado §6, E4). Para los datos personales, los siete puntos del enunciado §5.3. La Ley 21.719 rige desde el 01-12-2026, durante el piloto.],
  fuentes: [PRD §11 (privacidad y legal), §8.4 (retención); REF-4 (leyes 19.628 y 21.719); PRD §15, C-8 (aprobación previa por fotos con terceros). *Observaciones abiertas de E1* (PRD §16.1, R1-C6): falta el procedimiento de portabilidad (P-27) y el plazo de eliminación de cuentas inactivas (P-43).],
)

El marco es la Ley 19.628 sobre protección de la vida privada @ley-19628, modificada por la Ley 21.719 @ley-21719, publicada el 13-12-2024 y vigente desde el 01-12-2026, es decir, durante el piloto (PRD §11). La tabla separa lo que se diseñó (PRD §11) de lo que el sistema construido cumple al 09-12-2026.

#tabla([Tratamiento de datos personales (enunciado §5.3)])[
  #data-table(
    columns: (5%, 35%, 60%),
    header: ([\#], [Aspecto], [Situación en el sistema construido]),
    [1], [Datos tratados y finalidad], [Correo y hash de la contraseña, para el acceso, el control de tasa y la moderación. Coordenadas del local, no del domicilio. La posición de quien consulta el mapa viaja en el cuerpo de la solicitud y no se guarda ni se registra (PRD §13.3, P-37; `test_la_posicion_no_queda_en_los_logs`). Las fotos pueden contener datos de terceros por accidente (PRD §11)],
    [2], [Base de licitud y consentimiento], [Diseño: aceptación de términos y política al registrarse, e interés legítimo en prevenir fraude; permiso del navegador para la ubicación, que se puede denegar (PRD §11). Construido: el registro exige marcar la aceptación, pero `Terminos.tsx` y `Privacidad.tsx` dicen «Texto por redactar». Una aceptación de textos que no existen no sostiene un consentimiento informado: la base de licitud no está cumplida. Hay un borrador de la política en el PR \#25, sin integrar y con marcadores que debe completar el equipo: #pend(body: [Por confirmar (equipo: texto final de la política, PR \#25)])],
    [3], [Datos que se decidió no recolectar (minimización)], [No se piden nombre, RUT, teléfono, edad, perfiles sociales ni identificadores publicitarios; no hay rastreo en segundo plano (PRD §11). Verificado: la tabla `usuario` tiene seis columnas (spec 001, quickstart; `test_registro_guarda_solo_correo_y_hash`). Explorar no pide cuenta (ADR-003). La respuesta pública y la cola no muestran datos de quien publicó (`test_la_cola_no_muestra_datos_de_quien_publico`). En Android el GPS ni siquiera llega al navegador, y en todos los casos se borra en el cliente (PoC; RNF-S-4)],
    [4], [Medidas de seguridad: cifrado en tránsito y en reposo, control de acceso por rol, auditoría], [En tránsito: la PWA redirige a HTTPS y la conexión al pooler va cifrada (spec 006, registro); SSL Labs sin medir. En reposo: cifrado del proveedor, sin verificar en su documentación (RNF-S-3). Argon2id y JWT firmados de 7 días. Seguridad por filas activa en las seis tablas de Supabase (spec 006, registro). Roles `usuario` y `moderador`, leídos de la base en cada solicitud (`test_identidad.py`); la matriz de permisos completa no está escrita (PRD §11). Auditoría: `revisado_por` y `revisado_at` registran quién aprobó, pero se borrarán con la oferta (P-42, abierta). MFA en el acceso administrativo a la base: #pend(body: [Por confirmar (equipo)])],
    [5], [Plazo de conservación y procedimiento de eliminación], [Diseño: ofertas y fotos borradas en 25 h o menos; `evento_emisor` 90 días; cuentas hasta la baja; respaldos de 7 días solo de `usuario`, `evento_emisor` y `categoria` (PRD §8.4; ADR-007). Construido en `main` (spec 009, PR \#28): cada 30 min la purga borra toda oferta vencida o con 24 h desde su creación, en cualquier estado, con sus reportes, confirmaciones y foto, y los registros de `evento_emisor` de más de 90 días; el respaldo guarda solo las tres tablas que persisten, por 7 días. Una oferta se borra entre 24 h y 24 h 30 min después de creada, más el atraso del cron (research D2). En producción la purga corre desde el release \#35 (09-12-2026): la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, quickstart §6); la primera programada: #pend(body: [Por confirmar]). El respaldo no corre: falta el bucket privado de R2. Aun con la purga en marcha, si GitHub atrasa el cron más de unos 30 min seguidos, el cron diario de Vercel acota el peor caso a unas 48 h, no a 25 h (research D6). Sin plazo para cuentas inactivas (P-43)],
    [6], [Derechos del titular: acceso, rectificación, supresión, oposición y portabilidad], [Diseño: solicitudes por un correo de contacto con respuesta en 30 días corridos, baja de cuenta y retiro inmediato de una foto (PRD §11). Construido: la supresión por baja voluntaria existe en la API desde el 09-12-2026 (`DELETE /auth/cuenta`, spec 011, PR \#39), con su pantalla `/cuenta` del rediseño de ADR-010 (PR \#42), y las dos en producción desde el segundo release (PR \#45, 09-12-2026); los respaldos conservan la cuenta hasta 7 días (PRD P-46). No hay correo de contacto publicado, el retiro de una sola foto a pedido no está construido y la portabilidad no tiene procedimiento (P-27; observación C6 de E1)],
    [7], [Datos sensibles o de niños, niñas y adolescentes], [No se tratan datos sensibles. El SRS dice que el servicio no está dirigido a menores, pero E2 define la población entre 17 y 30 años; si parte en 17, hacen falta resguardos para adolescentes (P-5, abierta)],
  )
] <tab-datos-personales>

*Transferencia internacional y encargados.* Los datos se guardan fuera de Chile: Supabase en São Paulo (PRD §13.3, P-8); en la PoC, las funciones de Vercel corrieron en la región `gru1` (`docs/poc/resultados.md`) y la región del despliegue final no está registrada. Vercel, Supabase y Cloudflare actúan como encargados del tratamiento. Que sus acuerdos de tratamiento de datos (DPA) cubran la transferencia está por confirmar (P-8).

*Datos de terceros en las fotos.* Una foto de góndola puede captar rostros o patentes de personas que no aceptaron nada. Por eso la oferta nace pendiente y un moderador la revisa antes de publicarla (PRD §15, C-8; trade-off T3). La PWA avisa «No fotografíes rostros ni patentes» al capturar (`PasoFoto.tsx`), y la cola le pide al moderador rechazar esas fotos (`Cola.tsx`; spec 004, FR-009). El precio es la inmediatez, porque la oferta aparece cuando se aprueba y no cuando se publica (R-15). Si una foto así pasa la revisión, en `main` cualquier cuenta puede reportarla como «Contenido inapropiado», lo que la oculta de inmediato y deja la decisión al moderador (RB-5, P-34; spec 008, PR \#26); en producción esa vía no existe todavía. Mientras la purga no corra en producción, las fotos rechazadas siguen accesibles para quien conozca su dirección (spec 004, research D7); con ella, se borran junto con su oferta (spec 009, research D2).

*Sesgo.* El SRS anticipa más ofertas en las zonas comerciales centrales que en los barrios periféricos, donde hay menos usuarios activos (SRS §7.2). El sistema no lo corrige: el mapa muestra lo que la comunidad publica. Hay además un sesgo posible en la moderación. Modera el propio equipo (P-1), un moderador puede aprobar su propia oferta (spec 004, research D5, provisional) y el rechazo no registra motivo (P-33). Con esos tres rasgos, ninguna revisión externa podría detectar un criterio desigual, y el rastro de quién aprobó desaparece con la oferta (P-42). Con la 008, el moderador decide además si un reporte por contenido inapropiado suspende 7 días a quien publicó (P-34; spec 008, research D5, duración por confirmar con el equipo), así que ese sesgo posible alcanza también a las cuentas.

*Exclusión y accesibilidad.* Quedan fuera quienes no tienen teléfono inteligente, tienen poca alfabetización digital o no tienen datos móviles (SRS §7.2). La decisión de explorar sin cuenta (ADR-003) baja la barrera para consultar. La accesibilidad WCAG 2.1 AA @wcag-21 solo se midió en la portada, con accesibilidad 1,00 en Lighthouse (medición del 09-12-2026, @medicion-rnf). Las otras vistas, el lector de pantalla y el tamaño de los controles siguen sin verificar.

*Salud y bienestar.* El SRS §7.1 identifica dos daños posibles: promociones de medicamentos con receta y desplazamientos infructuosos. Lo primero queda en manos del moderador, porque las categorías no lo excluyen de forma automática (RB-10; P-25). Para lo segundo, la ficha advierte «La disponibilidad no está garantizada» (spec 007, quickstart, observado el 09-12-2026).

*Dependencia.* El sistema depende de niveles gratuitos de terceros, cuyas condiciones pueden cambiar (R-10), y Vercel Hobby prohíbe el uso comercial (PRD §10.1). El entorno local con Docker Compose y el plan B de ADR-004 reducen esa dependencia, pero no la eliminan.

*Lo que se decidió no hacer, y por qué.* No se recolectan datos demográficos ni identificadores publicitarios, porque la finalidad no los necesita (minimización). No se guarda un histórico de ofertas ni de fotos, para que la retención sea de un día. No hay notificaciones push por proximidad, que exigirían seguir la posición en segundo plano. No hay detección automática de rostros, porque no hay presupuesto y la revisión humana previa la reemplaza (PRD §12.1). No hay bloqueo por huella de dispositivo, que sería un identificador más (PRD §4.3, Won't).

*Responsabilidad.* El equipo asume dos incumplimientos del sistema tal como está en producción, y un riesgo. La retención de 25 h depende de que la purga siga corriendo: está en producción desde el release \#35, pero su primera ejecución programada no se ha observado (spec 009, quickstart §6). La política de privacidad y los términos no existen aunque la ley ya rige (PR \#25 sin integrar). Los derechos del titular no tienen un canal operativo. Ninguno se puede compensar con otra virtud del diseño. La consecuencia práctica es que el sistema no debe abrirse a personas reales mientras no se observe la purga programada en producción y no existan el texto de la política y de los términos y un correo de contacto con su procedimiento. Si el equipo publica la política y los términos antes de E5: #pend(body: [Por confirmar (equipo)]).

== Licenciamiento de terceros <licencias>

#guia(
  criterio: [C9 · 6 %: «licenciamiento de terceros verificado y declarado»; C10 lo pide también en el traspaso.],
  exige: [Condiciones de licenciamiento (enunciado §6, E4, capítulos 6 y 7) y condiciones de servicio de terceros (restricción legal, §5.1).],
  fuentes: [`apps/web/package.json`, `apps/api/requirements.txt`; REF-5 (OSM: ODbL y política de teselas). Las licencias se pueden listar con `npx license-checker --summary` y `pip-licenses`.],
)

Las licencias de las dependencias directas se leyeron el 09-12-2026 de los metadatos de los paquetes instalados en el entorno de desarrollo: el campo `license` de cada `package.json` en `node_modules` y `License-Expression` o `License` en los metadatos de Python. Coinciden con las que declara el PRD §11 para Leaflet, Leaflet.markercluster, React y FastAPI. Se omiten las herramientas de desarrollo que no se distribuyen (Vite, Vitest, ESLint, TypeScript, Pytest).

#tabla([Licencias de terceros])[
  #data-table(
    columns: (28%, 18%, 54%),
    header: ([Componente o servicio], [Licencia o términos], [Obligación que impone y cómo se cumple]),
    [React y React DOM 18.3.1; React Router DOM 6.30.6; Leaflet.markercluster 1.5.3; Tailwind CSS 4.3.5], [MIT], [Conservar el aviso de copyright y la licencia en las copias. La PWA publicada incluye código de estas bibliotecas],
    [Leaflet 1.9.4], [BSD-2-Clause], [Igual que MIT: conservar el aviso.],
    [React Leaflet 4.2.1], [Hippocratic License 2.1], [Licencia ética, no aprobada por la OSI: condiciona el uso al respeto de estándares de derechos humanos. El uso del proyecto no los contradice, pero la condición se hereda a quien reutilice el código y conviene declararla en el traspaso],
    [lucide-react 1.73.0], [ISC], [Conservar el aviso],
    [Inter (`@fontsource-variable/inter` 5.3.0)], [OFL-1.1], [Permite usarla e incrustarla en la aplicación; no se puede vender la fuente por sí sola],
    [FastAPI, pydantic-settings, argon2-cffi, PyJWT], [MIT], [Conservar el aviso. La API se ofrece como servicio y no se distribuye],
    [psycopg 3.3.9], [LGPL-3.0-only], [Se usa como biblioteca, sin modificar. La LGPL exige entregar el código de la biblioteca si se distribuye modificada; no es el caso],
    [boto3; python-multipart], [Apache-2.0], [Conservar el aviso y el archivo NOTICE si se redistribuyen],
    [email-validator], [Unlicense], [Dominio público; sin obligaciones],
    [PostGIS], [GPL-2.0 (PRD §11)], [Corre como extensión de la base de Supabase y no se distribuye con el proyecto: no impone su copyleft al código propio],
    [Datos de OpenStreetMap], [ODbL 1.0 @osm-odbl], [Atribuir a los colaboradores de OpenStreetMap: ambos proveedores de teselas la muestran con enlace a la página de copyright (`proveedorTeselas.ts`; spec 005, FR-014)],
    [Teselas de OpenStreetMap], [Política de uso de teselas @osm-tiles], [Uso razonable, sin tráfico masivo. El piloto es de baja carga; si OSM responde 429 la PWA cambia a CARTO (R-6)],
    [Teselas de CARTO], [Términos de CARTO], [Términos de uso y límites: #pend(body: [Por confirmar (equipo)])],
    [Google Maps (ruta al local)], [Enlace por URL], [Solo se abre un enlace `google.com/maps/dir/` con las coordenadas; no se usa una API ni una clave (spec 007)],
    [Vercel Hobby, Supabase Free, Cloudflare R2, GitHub], [Términos de servicio de cada proveedor], [Vercel Hobby: solo uso no comercial; el proyecto es académico y sin ingresos (PRD §10.1). Los DPA de los encargados están por confirmar (P-8)],
    [Código del proyecto], [MIT, según el PRD §11], [El repositorio no tiene archivo `LICENSE` ni campo de licencia en `package.json`: la licencia declarada no está aplicada. Agregarla: #pend(body: [Por confirmar (equipo)])],
  )
] <tab-licencias>

Que el paquete publicado de la PWA conserve los avisos de licencia de las bibliotecas MIT, BSD e ISC no se verificó: #pend(body: [Por confirmar (equipo)]).
