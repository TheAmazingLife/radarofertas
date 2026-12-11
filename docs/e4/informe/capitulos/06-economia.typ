#import "../e4.typ": *

= Análisis económico e implicancias <economia>

== Presupuesto estimado frente a ejecutado <presupuesto>

#guia(
  criterio: [C8 · 8 % (KPI 2.2). Destacado: «presupuesto estimado versus ejecutado con desglose por ítem y por rol, desviaciones explicadas».],
  exige: [Presupuesto estimado frente a ejecutado (enunciado §6, E4).],
  fuentes: [SRS §9.3 (horas-hombre por rol e infraestructura); horas reales de la bitácora (Anexo H). *Observación abierta de E1* (PRD §16.1, R1-C7; P-7): el valor hora de \$15.000 no tiene fuente; citar una fuente de remuneraciones en `refs.yml`.],
)

El presupuesto estimado es el del SRS: seis integrantes, cada uno con 16 semanas efectivas de 10 h semanales, es decir 160 h por persona y 960 h-hombre en total. Las horas se valorizan a \$9.230 CLP/h: el ingreso bruto mensual promedio al primer año de titulación de Ingeniería Civil en Computación e Informática, \$1.679.751 en pesos de septiembre de 2026 @mifuturo-carrera, dividido por las 182 h mensuales de la jornada legal de 42 h semanales (42 × 52 / 12) @ley-21561. Se toma el primer año porque el equipo son estudiantes. Es un *costo valorizado*, no un desembolso; el SRS usaba \$15.000/h sin fuente, y con esta se cierra la observación C7 de E1.

El equipo no llevó un registro de horas por persona, así que el costo ejecutado no se puede comparar con el estimado. El único dato ejecutado es el declarado en E3: entre E2 y E3 hubo una semana de desarrollo, con 2 h diarias de lunes a viernes por integrante, unas 60 h del equipo frente a las 180 h que el plan asignaba a ese tramo (−120 h, −67 %), compensadas con la línea de corte del 12-11-2026.

#tabla([Presupuesto estimado frente a ejecutado, por rol])[
  #data-table(
    columns: (24%, 13%, 13%, 13%, 13%, 24%),
    header: ([Rol], [Horas estimadas], [Horas ejecutadas], [Costo estimado], [Costo ejecutado], [Causa de la desviación]),
    [Cada uno de los seis roles: jefe de proyecto, líder técnico, de calidad, de datos y seguridad, de operación y de arquitectura e integración], [160 h c/u], [Sin registro], [\$1.476.800 c/u], [Sin registro], [Sin registro de horas por persona],
    [*Total*], [*960 h*], [Registradas: 60 h entre E2 y E3. Resto: sin registro], [*\$8.860.800*], [Registrado: unos \$554.000 (60 h). Resto: sin registro], [Desarrollo iniciado una semana antes de E3; 4 de 12 RF Must sin construir al 07-12-2026 (C-17), integrados a `main` recién el 09-12-2026 (PR \#26 y \#28)],
  )
] <tab-presupuesto-rol>

Fuente de lo estimado: SRS.

#tabla([Infraestructura, licencias y servicios: estimado frente a ejecutado])[
  #data-table(
    columns: (26%, 18%, 18%, 38%),
    header: ([Ítem], [Estimado], [Ejecutado], [Comentario]),
    [Hosting de la PWA y funciones de la API], [\$0 (Vercel Hobby)], [\$0 (Vercel Hobby)], [Dos proyectos: `radarofertas-web` y `radarofertas-api` (AGENTS.md, «Producción»)],
    [Base de datos], [\$0 (Neon Free, 1 GB)], [\$0 (Supabase Free)], [Cambio de proveedor por la cuota de cómputo de Neon (ADR-001, C-1)],
    [Almacenamiento de fotos], [\$0 (Cloudflare R2, 10 GB)], [\$0 (Cloudflare R2)], [Bucket público con nombres no adivinables],
    [Dominio], [\$0 (subdominio de Vercel)], [\$0 (`*.vercel.app`)], [Dominio propio en «Could»],
    [Monitoreo, CI y repositorio], [\$0 (UptimeRobot, GitHub Actions)], [\$0 (GitHub Actions, repositorio privado)], [UptimeRobot no configurado. La cuenta dueña del repositorio tiene el plan Pro de GitHub Education (@costo-operacion)],
    [Prototipo y diseño], [\$0 (Figma, plan educativo)], [\$0 (no se usó Figma)], [—],
    [Equipos propios (valorizado)], [\$400.000], [\$400.000], [6 notebooks de unos \$600.000, 36 meses de vida útil, 4 meses de uso. Es valorización, no gasto],
    [Contingencia de operación], [US\$ 12/mes (Neon Launch)], [No se usó], [Quedó obsoleta con ADR-001; el escenario de pago es Supabase Pro a US\$ 25/mes],
    [*Total*], [*\$9.260.800 valorizado* (horas + equipos)], [Infraestructura: \$0], [Facturación en US\$ 0 y sin tarjeta asociada en Vercel, Supabase y Cloudflare, según sus paneles (10-12-2026)],
  )
] <tab-presupuesto-item>


== Costo de operación proyectado <costo-operacion>

#guia(
  criterio: [C8 · 8 %: «costo de operación proyectado».],
  exige: [Costo de operación proyectado (enunciado §6, E4), con los límites del nivel gratuito y el umbral en que habría que pagar.],
  fuentes: [PRD §10.1 (letra chica de los niveles gratuitos) y la nota al pie de §15 (escenario de pago: Supabase Pro, US\$ 25/mes); ADR-001, ADR-004 (condición de egress); `docs/poc/datos/egress.csv`; panel de uso de Supabase (10-12-2026, `docs/e4/mediciones/egress-supabase/`); E3, lámina «Costos».],
)

El costo de operación proyectado para el piloto es *US\$ 0 al mes*, mientras el uso se mantenga bajo las cuotas de los niveles gratuitos (restricción de costo, ADR-002). La carga del piloto es baja: unas 1.500 consultas geográficas al día y 50 publicaciones diarias, según la cadena de dimensionamiento (@dimensionamiento), cuyas cifras son hipótesis salvo el egress.

#tabla([Cuotas de los niveles gratuitos frente al uso estimado])[
  #data-table(
    columns: (18%, 27%, 27%, 28%),
    header: ([Servicio], [Límite del nivel gratuito], [Uso estimado o medido], [Umbral y respuesta]),
    [Supabase Free], [5 GB de egress al mes], [0,64 GB/mes (13 %), proyección de la PoC. Observado: 0,005 GB en el ciclo, al 10-12-2026, con uso de prueba], [Disparador de R-13: más de 3 GB al día 20. Umbral decisivo de ADR-004: 2,5 GB/mes],
    [Supabase Free], [500 MB de base de datos], [Menos de 1 MB en el pico (150 ofertas)], [RNF-R-3 fija 100 MB. Sin purga, la base crece (ver abajo)],
    [Supabase Free], [50.000 MAU], [500 MAU (hipótesis)], [Margen amplio],
    [Supabase Free], [Pausa tras 7 días de baja actividad; sin respaldos], [—], [La purga toca la base cada 30 min y el respaldo propio la copia cada hora, si GitHub los ejecuta a tiempo (R-13, R-14; @tab-alcance)],
    [Cloudflare R2], [10 GB; 1 M escrituras y 10 M lecturas al mes; egress gratis], [25 MB/día de fotos; 75 MB vivos en el pico], [Uso bajo 5 % con purga],
    [Vercel Hobby], [Uso personal, no comercial; la función se pausa hasta 30 días si excede una cuota], [Proyecto académico sin ingresos], [Si se monetiza, plan pagado],
    [GitHub Actions], [Repositorio privado: 2.000 min/mes con el plan Free y 3.000 con Pro; cada job se redondea al minuto], [Un único job cada 30 min (purga, y respaldo una vez por hora): 1.440 min/mes, 1.488 en un mes de 31 días, si cada ejecución dura menos de 60 s; más los minutos del CI], [Con el plan Pro de la cuenta dueña del repositorio, la mitad de la cuota; con Free, un margen de 12 a 15 %. Si se agota, se detienen la purga, el respaldo y el CI hasta el mes siguiente (cálculo abajo)],
    [Teselas OSM], [Política de uso razonable @osm-tiles], [Peticiones desde el navegador], [Conmutación a CARTO construida],
  )
] <tab-cuotas>

Fuente de los límites: condiciones de cada proveedor, revisadas en el PRD. Fuente de los usos: @dimensionamiento y la PoC.

*Memoria de cálculo del margen.* El egress de la base es la cuota crítica. La PoC lo proyectó en 0,64 GB/mes con 1.500 consultas diarias de 12,7 KB cada una más los respaldos. Como crece en proporción al número de consultas, el margen frente al umbral decisivo de 2,5 GB es de 2,5 / 0,64 ≈ 3,9 veces la carga supuesta, y frente al límite de 5 GB, de unas 7,8 veces. La carga con que se midió esa proyección sigue por confirmar, y la respuesta medida tenía 117 ofertas en 5 km, más que las ~50 activas que estima el dimensionamiento.

*Memoria de cálculo de la cuota de Actions*. La purga corre a los :17 y :47 y el respaldo solo a los :17, en el mismo job: 48 ejecuciones al día × 30 días = 1.440 min facturables si cada una dura menos de 60 s, porque GitHub redondea cada job al minuto (1.488 en un mes de 31 días). Dos jobs se redondearían por separado: 1.440 + 720 = 2.160 min/mes, más que los 2.000 del plan Free. Con un solo job quedan unos 500 min para el CI, y el margen libre tras descontar el CI queda entre 12 y 15 % según cuántas veces corra; con el plan Pro de GitHub Education de la cuenta dueña (J. San Martín, 3.000 min/mes), unos 1.500. Las nueve ejecuciones registradas (cinco manuales y cuatro programadas) duraron entre 8 y 37 s. Si la cuota no alcanza, la purga podría pasar a Vercel Schedules, lo que exige un ADR.

*Escenario de pago.* Si se supera el egress o la pausa de Supabase se vuelve un problema, el escenario es Supabase Pro a US\$ 25/mes, con respaldos diarios de 7 días y sin pausa (T-2): US\$ 300 al año, unos \$300.000 CLP a \$1.000/USD (supuesto). Reemplaza la contingencia de Neon Launch del SRS. El plan B, ALT-4 en Oracle Always Free, cuesta cero pero es otra arquitectura (ADR-004).

*Costo de mantención.* Después del semestre se supone un mantenedor voluntario con unas 2 h semanales. Valorizado con el mismo valor hora, son unas 104 h y unos \$960.000 al año. No es un desembolso.

== Análisis costo-beneficio <costo-beneficio>

#guia(
  criterio: [C8 · 8 %. Destacado: compara el costo del proyecto «con el valor aportado a los usuarios del escenario, en términos que estos reconocerían».],
  exige: [Análisis costo-beneficio (enunciado §6, E4). Expresar el valor en términos del usuario (por ejemplo, ahorro por compra), con su fuente.],
  fuentes: [REF-2 (INE: gasto en alimentación), REF-3 (SERNAC: dispersión de precios); resultados de @validacion.],
)

*Costo.* El costo valorizado estimado es de \$9.260.800 (@presupuesto) y la operación cuesta US\$ 0 al mes bajo las cuotas gratuitas: cada usuario adicional no agrega costo monetario hasta acercarse a ellas.

*Beneficio en términos del usuario.* En las capitales regionales, el 21,2 % del gasto mensual de un hogar, \$307.947 de \$1.451.782, va a alimentos y bebidas no alcohólicas @ine-epf-2023. Si un hogar comprara con rebaja de góndola el 10 % de ese gasto, con un descuento medio de 30 %, ahorraría unos \$9.200 al mes (\$307.947 × 0,10 × 0,30). La dispersión de precios que da sentido al servicio está documentada, aunque fuera de Concepción: una canasta de 37 productos varió \$21.699 según el lugar de compra en la Región Metropolitana @sernac-2021.

*Comparación.* Con esas cifras, el costo valorizado equivale al ahorro de unos 1.000 hogares durante un mes (\$9.260.800 / \$9.200 ≈ 1.007). Si los 500 usuarios mensuales que supone el dimensionamiento fueran hogares que logran ese ahorro, el costo se igualaría en unos dos meses de operación. Para el locatario, el beneficio es vender antes del vencimiento productos que de otro modo se pierden, y para el entorno, menos desperdicio de perecibles.

*Límites del análisis.* Es una comparación de orden de magnitud sobre supuestos no validados: el 10 % de compra con rebaja y el 30 % de descuento son del equipo, los 500 usuarios son una hipótesis y la frecuencia de rebajas no publicadas en Concepción sigue sin evidencia propia (EV-3, EV-4) y la validación con usuarios no se ejecutó (@validacion). El costo, además, es valorizado. El análisis no concluye que el proyecto se pague, sino que, con operación a costo cero, basta un uso modesto para que el beneficio supuesto supere el costo; la cifra que más falta medir es el ahorro real por hogar.

== Registro final de riesgos <riesgos>

#guia(
  criterio: [Artefacto 6 (@tab-artefactos), exigido para aprobar. Apoya C3 y C10.],
  exige: [Registro final de riesgos (enunciado §6, E4): técnicos, de datos, legales, de disponibilidad de usuarios y de equipo, con probabilidad, impacto, mitigación y condición de activación (§4.1, actividad 6). Indicar cuáles se materializaron. La evolución va en el Anexo C.],
  fuentes: [PRD §12; PRD §15, C-10 (cambios del registro desde E1); E3, lámina «Riesgos».],
)

El registro parte del de E2. Exposición = probabilidad × impacto (Baja 1, Media 2, Alta 3); «P · I (exp.)» da ambos (B, M, A) y la exposición entre paréntesis, o «—» donde el PRD solo da la exposición. El estado final es el del repositorio al 10-12-2026.

#tabla([Registro final de riesgos])[
  #data-table(
    columns: (6%, 19%, 10%, 10%, 33%, 22%),
    header: ([ID], [Riesgo], [Categoría], [P · I (exp.)], [Mitigación y condición de activación], [Estado final]),
    [R-15], [Demora en la aprobación de ofertas], [Operación], [A · A (9)], [Turnos de aprobación antes de la semana 13; cola por antigüedad. Se activa con una mediana de espera mayor que 15 min en una semana], [Abierto: cola construida; turnos a cargo de C. Figueroa desde el 10-12-2026, sin calendario],
    [R-3], [Validación sin voluntarios o con el mapa vacío], [Usuarios], [M · A (6)], [Muestreo en el campus; sembrar ofertas reales de 15 locales. Se activa con menos de 3 voluntarios en la semana 12 o menos de 10 ofertas a 1 km], [*Materializado*: sin validación antes de E3; al cierre, solo un cuestionario breve con 10 personas (@validacion)],
    [R-2], [Ofertas falsas o spam], [Datos], [M · M (4)], [3 reportes ocultan; «agotada» no advierte (RB-7); el moderador filtra. Se activa con más de 10 % de ofertas semanales rechazadas como spam o falsas], [Abierto; sus mitigaciones están en producción desde el 09-12-2026],
    [R-11], [Incumplimiento de la Ley 21.719], [Legal], [M · M (4)], [Argon2id, DPA de Supabase, política de privacidad. Se activa con una vulnerabilidad en la autenticación], [Abierto y agravado: política publicada sin responsable ni correo de contacto, y términos sin texto (D-3)],
    [R-13], [Supabase restringe o pausa el proyecto], [Técnico y costo], [B · A (3)], [Egress al 13 % sin caché de borde (ADR-006); el job horario mantiene actividad. Se activa con más de 3 GB de egress al día 20], [Abierto, sin activación; depende de que la purga corra (D-18)],
    [R-4], [Fotos con rostros o patentes], [Legal], [— (3; antes 6)], [El moderador rechaza la foto antes de publicarla; aviso al capturar. Se activa con una denuncia por privacidad de terceros], [Mitigado en el diseño; sin detección automática],
    [R-1], [Denegación de GPS], [Técnico], [— (4; antes 6)], [Pin manual sobre el mapa centrado en la Plaza de la Independencia. Se activa con más de 35 % de denegación], [Mitigado; tasa de denegación sin medir],
    [R-5], [Sobrecarga académica], [Equipo], [— (4)], [Tareas de 4 h o menos; reunión semanal. Se activa con un integrante con avance menor que 50 % en el sprint], [*Materializado*: construcción tardía por la carga de fin de semestre y dos integrantes con jornada completa (@proceso)],
    [R-14], [Pérdida de datos sin respaldos], [Datos], [— (2)], [`pg_dump` horario a R2 privado. Se activa si el job falla 2 veces seguidas (propuesta)], [Mitigado en parte; falta restaurar una copia real (D-2)],
    [R-9], [El registro espanta usuarios], [Usuarios], [—], [Mapa sin cuenta (ADR-003) y 60 consultas/min por IP. Se activa con un rebote en el registro mayor que 40 %], [Mitigado; el límite por IP no se construyó],
    [R-6], [Bloqueo de teselas OSM], [Técnico], [B · M (2)], [Caché local y conmutación a CARTO. Se activa con HTTP 429 desde OSM], [Mitigado: conmutación construida],
    [R-7], [Cámara en Safari iOS], [Técnico], [M · M (4)], [Selector de galería si falla la captura. Se activa con fallas de apertura de cámara en iOS], [Mitigado en el diseño; sin prueba en iPhone],
    [R-8], [Cuota de almacenamiento], [Técnico y costo], [B · M (2)], [Foto de 500 KB o menos y purga a 24 h. Se activa con un uso mayor que 80 % del nivel], [Abierto: las fotos vencidas se acumulan si la purga se atrasa],
    [N-1], [Se agota la cuota de GitHub Actions (nuevo)], [Técnico y costo], [—], [Un único job por ejecución (cálculo en @tab-cuotas). Se activa con un consumo del mes que amenace la cuota], [Abierto (D-17)],
    [N-2], [Un `schedule` atrasado deja una oferta más de 25 h (nuevo)], [Legal], [—], [Ejecuciones cada 30 min; cron diario de Vercel como respaldo; alerta si una oferta sigue 40 min después de vencer. Se activa con más de unos 30 min sin ejecuciones], [*Activado* (@tab-alcance; D-18)],
    [R-10], [Cambio de condiciones de un proveedor], [Costo], [B · A (3)], [Docker Compose para migrar en menos de un día. Se activa con un aviso del proveedor o un costo mayor que US\$ 0], [Mitigado en parte; sin probar en una máquina limpia],
    [R-12], [Neon excede 100 CU-h], [Costo], [—], [Migración a Supabase (ADR-001)], [*Materializado en el diseño* y cerrado (C-1)],
  )
] <tab-riesgos>

Fuente: registro de E2, salvo N-1 y N-2, riesgos nuevos de la especificación 009 sin probabilidad ni impacto estimados por el equipo. E3 declaró además dos riesgos materializados sin ID: el pooler de Supabase no admite sentencias preparadas (la API las desactivó, ADR-001) y no había datos de prueba para la demostración. La evolución del registro desde E1 está en el Anexo C.

== Implicancias éticas y legales <etica>

#guia(
  criterio: [C9 · 6 % (KPI 4.1, 4.2, 4.3). Destacado: analiza datos personales, sesgo, exclusión, accesibilidad y dependencia; fundamenta en la normativa o en códigos profesionales; «asume responsabilidad por el impacto de la solución, incluyendo lo que decidió no hacer y por qué».],
  exige: [Implicancias éticas y legales de la solución construida (enunciado §6, E4). Para los datos personales, los siete puntos del enunciado §5.3. La Ley 21.719 rige desde el 01-12-2026, durante el piloto.],
  fuentes: [PRD §11 (privacidad y legal), §8.4 (retención); REF-4 (leyes 19.628 y 21.719); PRD §15, C-8 (aprobación previa por fotos con terceros). *Observaciones abiertas de E1* (PRD §16.1, R1-C6): falta el procedimiento de portabilidad (P-27) y el plazo de eliminación de cuentas inactivas (P-43).],
)

El marco es la Ley 19.628 sobre protección de la vida privada @ley-19628, modificada por la Ley 21.719 @ley-21719, publicada el 13-12-2024 y vigente desde el 01-12-2026, es decir, durante el piloto. La tabla separa lo que se diseñó de lo que el sistema construido cumple al cierre (10-12-2026).

#tabla([Tratamiento de datos personales (enunciado §5.3)])[
  #data-table(
    columns: (5%, 35%, 60%),
    header: ([\#], [Aspecto], [Situación en el sistema construido]),
    [1], [Datos tratados y finalidad], [Correo y hash de la contraseña, para el acceso, el control de tasa y la moderación. Coordenadas del local, no del domicilio. La posición de quien consulta el mapa viaja en el cuerpo de la solicitud y no se guarda ni se registra (`test_la_posicion_no_queda_en_los_logs`). Las fotos pueden contener datos de terceros por accidente],
    [2], [Base de licitud y consentimiento], [Diseño: aceptación de términos y política al registrarse, e interés legítimo en prevenir fraude; permiso del navegador para la ubicación, que se puede denegar. Construido: el registro exige la aceptación, pero los términos dicen «Texto por redactar» y la política, publicada el 10-12-2026, conserva nueve datos sin completar (@tab-alcance, D-3). Aceptar textos inexistentes o incompletos no es un consentimiento informado: la base de licitud no está cumplida],
    [3], [Datos que se decidió no recolectar (minimización)], [No se piden nombre, RUT, teléfono, edad, perfiles sociales ni identificadores publicitarios; no hay rastreo en segundo plano. Verificado: la tabla `usuario` tiene seis columnas (`test_registro_guarda_solo_correo_y_hash`). Explorar no pide cuenta (ADR-003). La respuesta pública y la cola no muestran datos de quien publicó (`test_la_cola_no_muestra_datos_de_quien_publico`). En Android el GPS ni siquiera llega al navegador, y en todos los casos se borra en el cliente (PoC; RNF-S-4)],
    [4], [Medidas de seguridad: cifrado en tránsito y en reposo, control de acceso por rol, auditoría], [En tránsito: TLS 1.2 o superior y HSTS en la PWA y la API, medidos el 09-12-2026 (@tab-medicion-rnf), y conexión cifrada al pooler. En reposo: cifrado del proveedor, sin verificar en su documentación (RNF-S-3). Argon2id y JWT firmados de 7 días. Seguridad por filas activa en las seis tablas de Supabase. Roles `usuario` y `moderador`, leídos de la base en cada solicitud (`test_identidad.py`); la matriz de permisos completa no está escrita. Auditoría: `revisado_por` y `revisado_at` registran quién aprobó, pero se borrarán con la oferta (abierta). MFA activado en el acceso a Supabase (10-12-2026)],
    [5], [Plazo de conservación y procedimiento de eliminación], [Diseño: ofertas y fotos borradas en 25 h o menos; `evento_emisor`, 90 días; cuentas, hasta la baja; respaldos de 7 días solo de las tres tablas que persisten (ADR-007). Construido (PR \#28): cada 30 min la purga borra toda oferta con 24 h desde su creación, en cualquier estado, con sus votos y su foto, entre 24 h y 24 h 30 min más el atraso del cron. En producción las ejecuciones son irregulares (@tab-alcance), y si GitHub las atrasa, el cron diario de Vercel acota el peor caso a unas 48 h. Sin plazo para cuentas inactivas],
    [6], [Derechos del titular: acceso, rectificación, supresión, oposición y portabilidad], [Diseño: solicitudes por correo con respuesta en 30 días corridos, baja de cuenta y retiro inmediato de una foto. Construido: la baja voluntaria, en producción desde el PR \#45 (los respaldos conservan la cuenta hasta 7 días). No hay correo de contacto publicado, el retiro de una foto a pedido no está construido y la portabilidad no tiene procedimiento (observación C6 de E1)],
    [7], [Datos sensibles o de niños, niñas y adolescentes], [No se tratan datos sensibles. El SRS dice que el servicio no está dirigido a menores, pero E2 define la población entre 17 y 30 años; si parte en 17, hacen falta resguardos para adolescentes (abierta)],
  )
] <tab-datos-personales>

*Transferencia internacional y encargados.* La base y la API corren en São Paulo; Vercel, Supabase y Cloudflare son encargados del tratamiento, y que sus acuerdos de tratamiento de datos (DPA) cubran la transferencia está por confirmar.

*Datos de terceros en las fotos.* Una foto de góndola puede captar rostros o patentes de personas que no aceptaron nada. Por eso la oferta nace pendiente y un moderador la revisa (C-8; T-3); la PWA avisa «No fotografíes rostros ni patentes» al capturar y la cola pide rechazarlas. El precio es la inmediatez (R-15). Si una foto así pasa la revisión, cualquier cuenta puede reportarla como «Contenido inapropiado», lo que la oculta de inmediato (RB-5, en producción desde el PR \#35). Las fotos rechazadas siguen accesibles por su dirección hasta la purga, y cada atraso del cron alarga ese plazo.

*Sesgo.* El SRS anticipa más ofertas en el centro que en los barrios periféricos, y el sistema no lo corrige. En la moderación hay un sesgo posible: modera el propio equipo, un moderador puede aprobar su propia oferta y el rechazo no registra motivo, así que una revisión externa no podría detectar un criterio desigual, y el rastro de quién aprobó desaparece con la oferta. Como el moderador decide además si un reporte por contenido inapropiado suspende la cuenta 7 días (duración por confirmar), ese sesgo alcanza también a las cuentas.

*Exclusión y accesibilidad.* Quedan fuera quienes no tienen teléfono inteligente, tienen poca alfabetización digital o no tienen datos móviles. La decisión de explorar sin cuenta (ADR-003) baja la barrera para consultar. La accesibilidad WCAG 2.1 AA @wcag-21 solo se midió en la portada, con accesibilidad 1,00 en Lighthouse (medición del 09-12-2026, @medicion-rnf). El tamaño de los controles se midió en las pantallas sin sesión: 142 de 169 cumplen los 48 px (RNF-U-3). Las otras vistas y el lector de pantalla siguen sin verificar.

*Salud y bienestar.* El SRS identifica dos daños posibles: promociones de medicamentos con receta y desplazamientos infructuosos. Lo primero queda en manos del moderador, porque las categorías no lo excluyen de forma automática (RB-10). Para lo segundo, la ficha advierte «La disponibilidad no está garantizada» (observado el 09-12-2026).

*Dependencia.* Las condiciones de los niveles gratuitos pueden cambiar (R-10); el plan de continuidad está en @continuidad.

*Lo que se decidió no hacer.* Datos demográficos e identificadores publicitarios (la finalidad no los necesita), histórico de ofertas y fotos (retención de un día), notificaciones por proximidad (exigirían seguir la posición), detección automática de rostros (sin presupuesto; la reemplaza la revisión humana) y bloqueo por huella de dispositivo (otro identificador).

*Responsabilidad.* Con los incumplimientos de @limitaciones (purga, política y términos) y sin un canal operativo para los derechos del titular, el sistema no debe abrirse a personas reales hasta resolverlos (D-3, D-18).

== Licenciamiento de terceros <licencias>

#guia(
  criterio: [C9 · 6 %: «licenciamiento de terceros verificado y declarado»; C10 lo pide también en el traspaso.],
  exige: [Condiciones de licenciamiento (enunciado §6, E4, capítulos 6 y 7) y condiciones de servicio de terceros (restricción legal, §5.1).],
  fuentes: [`apps/web/package.json`, `apps/api/requirements.txt`; REF-5 (OSM: ODbL y política de teselas). Las licencias se pueden listar con `npx license-checker --summary` y `pip-licenses`.],
)

Las licencias de las dependencias directas se leyeron el 09-12-2026 de los metadatos de los paquetes instalados en el entorno de desarrollo: el campo `license` de cada `package.json` en `node_modules` y `License-Expression` o `License` en los metadatos de Python. Coinciden con las que declara el PRD para Leaflet, Leaflet.markercluster, React y FastAPI. Se omiten las herramientas de desarrollo que no se distribuyen (Vite, Vitest, ESLint, TypeScript, Pytest).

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
    [PostGIS], [GPL-2.0], [Corre como extensión de la base de Supabase y no se distribuye con el proyecto: no impone su copyleft al código propio],
    [Datos de OpenStreetMap], [ODbL 1.0 @osm-odbl], [Atribuir a los colaboradores de OpenStreetMap: ambos proveedores de teselas la muestran con enlace a la página de copyright en el mapa principal (`proveedorTeselas.ts`). El mapa pequeño del paso «Detalles» de publicar la oculta (`attributionControl={false}` en `MiniMapa.tsx`), lo que no cumple la atribución visible que piden OSM y CARTO],
    [Teselas de OpenStreetMap], [Política de uso de teselas @osm-tiles], [Uso razonable, sin tráfico masivo. El piloto es de baja carga; si OSM responde 429 la PWA cambia a CARTO (R-6)],
    [Teselas de CARTO], [_CARTO Basemaps Terms and Conditions_, 29-09-2026 @carto-basemap-terms], [El uso gratuito se concede a quien usa una clave de API emitida por CARTO (§3.b), con un límite de 5 millones de teselas al mes para uso no comercial (§12.c) y atribución visible a OpenStreetMap y CARTO (§13). Sin clave, CARTO puede marcar las teselas con una marca de agua (§3.d). La PWA usa CARTO solo como respaldo, tras tres errores seguidos de OSM, y lo pide sin clave (`proveedorTeselas.ts`): ese uso queda fuera de la concesión gratuita del §3.b. Pedir la clave, que es gratuita, queda como deuda (@tab-deuda)],
    [Google Maps (ruta al local)], [Enlace por URL], [Solo se abre un enlace `google.com/maps/dir/` con las coordenadas; no se usa una API ni una clave],
    [Vercel Hobby, Supabase Free, Cloudflare R2, GitHub], [Términos de servicio de cada proveedor], [Vercel Hobby: solo uso no comercial; el proyecto es académico y sin ingresos. Los DPA de los encargados están por confirmar],
    [Código del proyecto], [MIT, según el PRD], [Aplicada el 10-12-2026: archivo `LICENSE` en la raíz del repositorio y campo `license` en `apps/web/package.json`],
  )
] <tab-licencias>

Al compilar la PWA del commit `691aa32` (09-12-2026), Vite conserva los avisos de licencia de React, React Router y Tailwind (MIT), pero no los de Leaflet (BSD-2-Clause), Leaflet.markercluster (MIT), lucide-react (ISC) ni react-leaflet, y `dist/` no trae un archivo de avisos, que esas licencias piden incluir en las copias o en su documentación. Generar ese archivo en el build queda como deuda junto con D-10 (@tab-deuda).
