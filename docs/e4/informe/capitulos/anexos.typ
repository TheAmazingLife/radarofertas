#import "../e4.typ": *

#pagebreak()

#heading(level: 1, numbering: none)[Anexos] <anexos>

#guia(
  criterio: [C4, C7, C10 y C12.],
  exige: [Bitácora de decisiones de diseño, registros de restricciones y riesgos, instrumentos y datos de las instancias de validación, manuales y declaración de uso de IA generativa (enunciado §6, E4). La bitácora semanal del equipo también se adjunta en E4 (§8.2).],
)

#tabla([Anexos del informe])[
  #data-table(
    columns: (9%, 61%, 30%),
    header: ([Anexo], [Contenido], [Origen de la exigencia]),
    [#link(<anexo-abet>)[A]], [Tabla de correspondencia con la definición ABET], [Rúbrica R4-C12],
    [#link(<anexo-adr>)[B]], [Bitácora de decisiones de diseño (ADR-001 a ADR-010)], [Enunciado §6, E4; R4-C4],
    [#link(<anexo-registros>)[C]], [Evolución de los registros de restricciones y riesgos (E1 → E4)], [Enunciado §6, E4],
    [#link(<anexo-validacion>)[D]], [Instrumentos y datos de la validación con usuarios, y consentimiento informado], [Enunciado §6, E4; §8.3],
    [#link(<anexo-instalacion>)[E]], [Manual de instalación], [Enunciado §6, E4; R4-C6, C10],
    [#link(<anexo-usuario>)[F]], [Manual de usuario], [Enunciado §6, E4; R4-C10],
    [#link(<anexo-api>)[G]], [Contrato de la API (OpenAPI)], [Si aplica: estándar técnico declarado],
    [#link(<anexo-bitacora>)[H]], [Bitácora semanal del equipo y actas de reunión], [Enunciado §8.2],
    [#link(<anexo-ia>)[I]], [Declaración de uso de IA generativa], [Enunciado §9.1; obligatoria],
  )
] <tab-anexos>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo A · Tabla de correspondencia con la definición ABET] <anexo-abet>

#guia(
  criterio: [C12 · 3 % (KPI 3.1, 3.3). Destacado: tabla «completa y exacta, con localización verificable de cada elemento». En desarrollo si «remite a secciones que no contienen lo que declaran».],
  exige: [La rúbrica la llama «Anexo F.2», pero no hay formato oficial: el formato lo define el equipo. Se arma con la definición pública de ABET (criterios 2025–2026: definición de _engineering design_, Student Outcome 2 y Criterio 5).],
  fuentes: [@abet-2025; las citas en inglés son textuales. Completar «Evidencia concreta» con la tabla, figura o medición exacta, no solo la sección.],
)

La tabla relaciona cada elemento de la definición de diseño de ingeniería de ABET con la sección del informe que lo evidencia. Se basa en los criterios de acreditación 2025–2026 @abet-2025: la definición de _engineering design_, el Student Outcome 2 y el Criterio 5. La localización de los siete artefactos de diseño que exige el enunciado §4.1 está en @tab-artefactos (@localizacion); la columna «Evidencia concreta» de esta tabla remite a la tabla, figura o medición exacta.

#v(6pt)

#tabla([Correspondencia del informe con la definición ABET de diseño de ingeniería])[
  #data-table(
    columns: (22%, 30%, 14%, 34%),
    header: ([Elemento ABET], [Texto de referencia @abet-2025], [Sección], [Evidencia concreta]),
    [Satisfacer necesidades y especificaciones], [«a process of devising a system, component, or process to meet desired needs and specifications within constraints»], [@problema-evidencia, @rf-finales, @rnf-finales], [Requisitos finales en @tab-rf y @tab-rnf; veredicto por objetivo en @tab-cumplimiento (12 de 12 RF Must en producción, @tab-alcance)],
    [Dentro de restricciones], [«within constraints»; ejemplos: _cost, schedule, legal considerations, usability, maintainability_…], [@restricciones], [Registro final en @tab-restricciones; su evolución desde E1 en @tab-evol-restricciones (Anexo C)],
    [Proceso iterativo y de toma de decisiones], [«an iterative, creative, decision-making process»], [@iteraciones, @matriz], [Iteraciones con disparador, alternativas, decisión y efecto verificado en @tab-iteraciones; bitácora ADR-001 a ADR-010 en @tab-adr (Anexo B)],
    [Aplicación de ciencias básicas, matemática y ciencias de la ingeniería], [«the basic sciences, mathematics, and engineering sciences are applied to convert resources into solutions»], [@ciencia-1, @ciencia-2], [CI-1, Haversine contra `ST_Distance`: error máximo 0,20 % con meta ≤ 0,5 %; CI-2, Argon2id y JWT: 15 de 15 pruebas],
    [Identificar oportunidades], [Actividad del proceso de diseño], [@problema-evidencia, @estado-arte], [Caso del problema con fuentes y mapa de partes interesadas (@partes-interesadas); EV-3 y EV-4 siguen como hipótesis],
    [Desarrollar requisitos], [Actividad del proceso de diseño], [@rf-finales, @rnf-finales, @evolucion], [@tab-rf, @tab-rnf y @tab-evolucion, con cada cambio C-1 a C-19 respecto de E1 y su causa],
    [Análisis y síntesis], [Actividad del proceso de diseño], [@arquitectura, @dimensionamiento], [Modelos C4 y de secuencia en @arquitectura; dimensionamiento del piloto en @tab-dimensionamiento; componentes construidos en @tab-componentes],
    [Generar múltiples soluciones], [Actividad del proceso de diseño], [@alternativas], [Cuatro alternativas descritas al mismo nivel: ALT-1 a ALT-4 (E2; ADR-004)],
    [Evaluar soluciones frente a los requisitos], [Actividad del proceso de diseño], [@matriz, @medicion-rnf], [Matriz ponderada con pesos justificados (ADR-002): ALT-1 4,35 frente a ALT-4 4,15 (ADR-004); RNF medidos en @tab-medicion-rnf],
    [Considerar riesgos], [Actividad del proceso de diseño], [@riesgos], [Registro vigente en @tab-riesgos; evolución E1 → E4 en @tab-evol-riesgos (Anexo C)],
    [Asumir intercambios], [Actividad del proceso de diseño], [@intercambios], [Intercambios «se sacrificó X para obtener Y, por la restricción Z» en @tab-intercambios],
    [Salud pública, seguridad y bienestar], [Student Outcome 2: «with consideration of public health, safety, and welfare»], [@factores, @etica], [@tab-factores; datos personales tratados en @tab-datos-personales (Ley 21.719)],
    [Factores globales, culturales, sociales, ambientales y económicos], [Student Outcome 2: «global, cultural, social, environmental, and economic factors»], [@factores, @costo-beneficio], [@tab-factores; presupuesto en @tab-presupuesto-rol y @tab-presupuesto-item],
    [Estándares de ingeniería y restricciones múltiples], [Criterio 5: «incorporates appropriate engineering standards and multiple constraints»], [@restricciones], [@tab-restricciones; licencias en @tab-licencias; contrato OpenAPI en el #link(<anexo-api>)[Anexo G]],
  )
] <tab-abet>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo B · Bitácora de decisiones de diseño] <anexo-adr>

#guia(
  criterio: [C4 · 10 %: «la bitácora de ADR está completa y fechada».],
  exige: [Bitácora de decisiones de diseño (enunciado §6, E4). Índice con fecha y estado, y el texto de cada ADR a continuación.],
  fuentes: [`docs/adr/` (README e índice). Agregar los ADR posteriores al 16-11-2026, si los hay. Para pasar el texto desde Markdown: `pandoc -t typst ADR-00X.md`.],
)

#tabla([Índice de la bitácora de decisiones de diseño])[
  #data-table(
    columns: (11%, 13%, 52%, 24%),
    header: ([ADR], [Fecha], [Decisión], [Estado]),
    [ADR-001], [18-10-2026], [Supabase reemplaza a Neon como PostgreSQL + PostGIS], [Aceptada; ADR-007 reemplaza lo que se respalda],
    [ADR-002], [19-10-2026], [_Cost_ pasa de «exactamente US\$ 0» a costo minimizado, y se reponderan los criterios], [Aceptada],
    [ADR-003], [19-10-2026], [El perfil Explorador consulta sin cuenta], [Aceptada; ADR-006 reemplaza la caché de borde],
    [ADR-004], [19-10-2026], [ALT-4 y ALT-3 se evalúan con su hosting gratuito verificado; la decisión queda condicionada al egress], [Aceptada; ADR-006 precisa la condición],
    [ADR-005], [19-10-2026], [El límite de la foto publicada sube de 250 KB a 500 KB (RNF-R-2)], [Aceptada],
    [ADR-006], [12-11-2026], [Las respuestas con ofertas no usan caché de borde], [Aceptada],
    [ADR-007], [15-11-2026], [El respaldo `pg_dump` incluye solo lo que persiste], [Aceptada],
    [ADR-008], [16-11-2026], [Tailwind CSS para los estilos de la PWA], [Aceptada (02-12-2026); no cuenta como iteración],
    [ADR-009], [18-11-2026], [Producción se publica desde la rama `production` con releases manuales], [Aceptada el 10-12-2026; aplicada en los releases PR \#35, \#45 y \#50],
    [ADR-010], [09-12-2026], [Identidad visual nueva y rediseño del flujo de la PWA], [Propuesta; integrada en `main` (PR \#42) y en producción desde el segundo release (PR \#45)],
  )
] <tab-adr>

A continuación va una síntesis de cada ADR con sus cinco elementos: disparador, alternativas, decisión, consecuencias y efecto verificado; los tres que fueron iteraciones del diseño se desarrollan en @tab-iteraciones. ADR-009, aceptado el 10-12-2026, y ADR-010, en propuesta, se describen en @despliegue y @tab-alcance. El texto completo, con las fuentes consultadas y la lista de documentos afectados, está en `docs/adr/` del repositorio. Los ADR no se editan después de aceptados: cuando una decisión posterior reemplaza una parte, se escribe un ADR nuevo y el anterior lo indica en su estado.

*ADR-001 · Supabase reemplaza a Neon (18-10-2026; decide A. Bustos, líder técnico).* Desarrollado como iteración I-1 en @tab-iteraciones.

*ADR-002 · El costo se minimiza y se reponderan los criterios (19-10-2026; A. Bustos).* _Disparador_: revisión interna de la matriz; el informe y la presentación de E2 trataban distinto la restricción «exactamente US\$ 0». _Alternativas_: mantenerla como filtro eliminatorio, dar costo 1 a quien la incumpla, fijar un tope, o minimizar el costo con una escala absoluta. _Decisión_: costo objetivo US\$ 0, medido como equivalente mensual a 12 meses, con escala de 1 a 5 fijada antes de puntuar; pesos de costo y de fricción al 25 %. _Consecuencias_: ALT-1 gana con los pesos nuevos y con los anteriores; la ventaja sobre ALT-4 proviene casi por completo del costo. _Efecto verificado_: con los puntajes medidos en la PoC, ALT-1 se mantuvo primera (4,35).

*ADR-003 · El Explorador consulta sin cuenta (19-10-2026; A. Bustos).* _Disparador_: el SRS se contradecía: el perfil Explorador figuraba como «usuario registrado» y la mitigación de R-9 pedía explorar sin cuenta. _Alternativas_: explorar sin cuenta, cuenta obligatoria para todo, o mapa sin cuenta con detalles solo con cuenta. _Decisión_: mapa, lista, filtros, búsqueda y ficha sin cuenta; la cuenta se pide al publicar, confirmar o reportar; límite de 60 consultas/min por IP y caché de borde de 30 a 60 s (esta última la reemplaza ADR-006). _Consecuencias_: menos datos personales tratados; las lecturas anónimas quedan expuestas al _scraping_ hasta que exista el límite por IP. _Efecto verificado_: pendiente; la validación del concepto que debía preguntarlo no se registró.

*ADR-004 · ALT-4 y ALT-3 con su hosting gratuito verificado (19-10-2026; A. Bustos).* Desarrollado como iteración I-3 en @tab-iteraciones.

*ADR-005 · El límite de la foto sube de 250 KB a 500 KB (19-10-2026; A. Bustos).* Desarrollado como iteración I-2 en @tab-iteraciones.

*ADR-006 · Las respuestas con ofertas no usan caché de borde (decisión del 12-11-2026, registrada el 15-11-2026; D. Soto).* _Disparador_: auditoría del PRD: la caché de ADR-003 impedía cumplir los 5 s de RF-3 y el ocultamiento inmediato de RF-9. _Alternativas_: mantener la caché o eliminarla en las respuestas con ofertas. _Decisión_: sin caché de borde; el mapa se actualiza al volver a la aplicación y con un botón. _Consecuencias_: R-13 pierde una mitigación y las lecturas anónimas quedan sin protección hasta el límite por IP. _Efecto verificado_: pendiente; el egress sin caché ya estaba medido en la PoC (13 % de la cuota).

*ADR-007 · El respaldo incluye solo lo que persiste (15-11-2026; A. Bustos).* _Disparador_: auditoría del PRD: un respaldo completo guardado 7 días conservaría ofertas purgadas, contra la purga en 25 h o menos. _Alternativas_: respaldar solo las tablas que persisten, respaldar todo con retención corta, o respaldar todo y declarar la excepción. _Decisión_: el `pg_dump` contiene solo `usuario`, `evento_emisor` y `categoria`. _Consecuencias_: una restauración pierde las ofertas vigentes (a lo más 24 h); las copias siguen teniendo correos y hashes. _Efecto verificado_ (09-12-2026, en el CI): con una oferta en la base, la copia trae solo las tres tablas y, restaurada en una base nueva desde las migraciones, queda con 1, 1 y 7 filas y `oferta` vacía (PR \#28). La pregunta abierta de si la copia lleva el esquema quedó respondida: solo datos, porque el esquema sale de las migraciones. La copia real contra Supabase, su tamaño y el RTO siguen sin medir.

*ADR-008 · Tailwind CSS para los estilos de la PWA (16-11-2026, aceptada el 02-12-2026; A. Bustos, a propuesta de D. Soto).* _Disparador_: la llegada de los mockups, escritos con clases de Tailwind; el equipo decidió que no cuenta como iteración de diseño. _Alternativas_: Tailwind en el build con todas las pantallas migradas, CSS plano con variables, Tailwind adoptado pantalla por pantalla, o Tailwind por CDN. _Decisión_: Tailwind 4 en el build, migración completa, fuente e íconos empaquetados; de los mockups se toma el aspecto y no las funciones. _Efecto verificado_ (16-11-2026): lint, tipos, 120 de 120 pruebas de Vitest y build correctos; el CSS sube 3,86 kB gzip y el JavaScript 7,61 kB gzip. El contraste (RNF-U-1) y el recorrido en teléfonos no tienen resultado registrado.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo C · Evolución de los registros de restricciones y riesgos] <anexo-registros>

#guia(
  exige: [Registros de restricciones y riesgos (enunciado §6, E4). La versión final está en @tab-restricciones y @tab-riesgos; aquí va cómo cambiaron entre E1, E2, E3 y E4, para que se pueda reconstruir la evolución (R4-C2).],
  fuentes: [SRS §2.6 y §12; PRD §10, §12 y §15 (C-4, C-10).],
)

Las dos tablas reconstruyen cómo cambiaron los registros entre el SRS v1.0.0 de E1, la revisión de diseño de E2 y el estado al cierre. La columna de E4 solo resume: la versión vigente de cada registro, con su detalle, está en @tab-restricciones, @tab-riesgos y @tab-alcance.

#tabla([Evolución del registro de restricciones de diseño (E1 → E4)])[
  #data-table(
    columns: (14%, 29%, 31%, 26%),
    header: ([Restricción], [E1], [E2 y E3], [Al cierre (E4)]),
    [Costo], [«Exactamente US\$ 0» mensuales; excluía alternativas], [Costo minimizado con objetivo US\$ 0 y puntuado en la matriz al 25 % (ADR-002; C-4). Se cambia Neon por Supabase sin salir del nivel gratuito (ADR-001; C-1)], [Facturación en US\$ 0, sin tarjeta asociada, verificada el 10-12-2026 (@tab-presupuesto-item)],
    [Calendario], [Todos los RF Must desplegados y validados antes de E3 (semana 14); 10 h/semana por integrante], [E2 agrega RF-15 sin asignarlo a un sprint. Al 12-11-2026 no hay código; se adopta la línea de corte de E3], [12 de 12 RF Must en producción el 09-12-2026, un día antes de la entrega; validación diseñada no ejecutada, solo un cuestionario breve con 10 personas (C-17)],
    [Legal], [Leyes 19.628 y 21.719; solo correo y credencial cifrada; bcrypt o Argon2], [La aprobación previa responde a los datos de terceros en las fotos (T-3; C-8). Se elige Argon2id], [Solo correo y hash Argon2id; política publicada con datos por completar y términos sin texto (@tab-alcance)],
    [Interoperabilidad], [Ruta delegada a apps de navegación por URI (`geo:`, Google Maps, Waze)], [Sin cambio], [«Ir al local» construido (RF-7) y recorrido en un navegador; sin probar en Android ni iPhone],
    [Usabilidad], [Publicar con una mano en menos de 30 s; controles ≥ 48 × 48 px], [Sin cambio; tarea 1 de la validación de uso], [Tiempo sin medir: la validación de uso no se ejecutó. En el cuestionario breve, 9 de 10 la encontraron fácil de usar (@validacion)],
    [Sustentabilidad], [100 % de lo vencido invisible a las 24 h y borrado en ≤ 25 h; fotos en WebP], [Foto ≤ 500 KB, WebP o JPEG (ADR-005; C-7). El respaldo solo guarda lo que persiste, para no burlar la purga (ADR-007; C-2). La purga queda fuera de E3 (C-15)], [Purga en producción; las 25 h no están garantizadas (@tab-alcance)],
    [Constructibilidad], [Tecnología crítica dominada o aprendible en ≤ 2 semanas; inventario por completar antes de E2], [Inventario sin completar], [Inventario sin completar. Se agregó Tailwind CSS (ADR-008); ver @tab-aprendizaje],
  )
] <tab-evol-restricciones>

En el registro de riesgos, la exposición es probabilidad × impacto con Baja 1, Media 2 y Alta 3. Para E1 se calcula con la probabilidad y el impacto del SRS; el SRS no la publicaba.

#tabla([Evolución del registro de riesgos (E1 → E4)])[
  #data-table(
    columns: (34%, 13%, 17%, 36%),
    header: ([Riesgo], [E1 (P · I)], [E2 (exposición)], [Al cierre (E4)]),
    [R-1 · Denegación de GPS], [M · A (6)], [4], [Mitigado: pin manual construido],
    [R-2 · Ofertas falsas o spam], [M · A (6)], [4], [Abierto; sus mitigaciones están en producción],
    [R-3 · Validación sin voluntarios], [B · M (2)], [6], [*Materializado*],
    [R-4 · Fotos con rostros o patentes], [M · A (6)], [3], [Mitigado en el diseño],
    [R-5 · Sobrecarga académica], [M · M (4)], [4], [*Materializado*],
    [R-6 · Bloqueo de teselas OSM], [B · M (2)], [No reevaluado], [Mitigado; CARTO sin clave (D-19)],
    [R-7 · Cámara en Safari iOS], [M · M (4)], [No reevaluado], [Mitigado en el diseño; sin prueba en iPhone],
    [R-8 · Cuota de almacenamiento], [B · M (2)], [No reevaluado], [Abierto],
    [R-9 · El registro espanta usuarios], [M · M (4)], [Mitigado], [Mitigado; límite por IP sin construir],
    [R-10 · Cambio de condiciones de un proveedor], [B · A (3)], [No reevaluado], [Mitigado en parte],
    [R-11 · Incumplimiento de la Ley 21.719], [M · M (4)], [4], [Abierto y agravado],
    [R-12 · Neon excede 100 CU-h], [M · A (6)], [Cerrado], [Cerrado por ADR-001],
    [R-13 · Supabase restringe o pausa el proyecto], [—], [3 (nuevo)], [Abierto, sin activación],
    [R-14 · Pérdida de datos sin respaldos], [—], [2 (nuevo)], [Mitigado en parte],
    [R-15 · Demora en la aprobación], [—], [9 (nuevo)], [Abierto],
    [N-1 · Se agota la cuota de GitHub Actions], [—], [— (nuevo en E4)], [Abierto],
    [N-2 · Un `schedule` atrasado deja una oferta más de 25 h], [—], [— (nuevo en E4)], [*Activado*],
    [Pooler de Supabase en producción], [—], [— (nuevo en E3)], [*Materializado* y corregido: el pooler en modo transacción no admite sentencias preparadas; se desactivaron en la conexión (commit `f977ae4`)],
  )
] <tab-evol-riesgos>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo D · Instrumentos y datos de la validación con usuarios] <anexo-validacion>

#guia(
  exige: [Los instrumentos empleados y los datos obtenidos de las dos instancias de validación (enunciado §8.3), y la constancia del consentimiento informado. Datos anonimizados.],
  fuentes: [SRS, Anexos A y B (instrumentos del levantamiento); E3, lámina «Validación»; respuestas y registros de observación.],
)

*Ninguna de las instancias de validación diseñadas se ejecutó*. Este anexo deja los instrumentos tal como se diseñaron y declara, para cada uno, que no hay datos. Agrega el cuestionario breve que se aplicó en su lugar, con sus respuestas anonimizadas.

#tabla([Instrumentos de levantamiento y validación, y su estado])[
  #data-table(
    columns: (22%, 48%, 30%),
    header: ([Instancia], [Instrumento (fuente)], [Estado y datos]),
    [Levantamiento: observación], [Pauta de observación no participante en 15 locales del centro de Concepción (5 farmacias, 5 supermercados _express_, 5 minimarkets), con cuatro variables], [No se aplicó. Sin datos],
    [Levantamiento: encuesta], [Siete preguntas cerradas, n esperado 40 o más, a estudiantes y transeúntes del Barrio Universitario y Plaza Perú], [No se aplicó. Sin datos],
    [Validación del concepto (semana 10)], [Guion de 20 min con 5 personas sin vínculo con el equipo: preguntas abiertas, recorrido del prototipo y ordenamiento de 8 tarjetas], [Sin registro (ADR-003, efecto verificado)],
    [Validación de uso (semana 13)], [Dos tareas cronometradas con 3 a 5 personas; tareas, métricas y criterios de éxito en @validacion], [No ejecutada. Sin datos],
    [Cuestionario SUS], [Diez afirmaciones con escala de 1 a 5, en traducción del equipo del cuestionario de Brooke @brooke-sus; puntaje de 0 a 100], [No aplicado. Sin datos],
    [Cuestionario breve de percepción (09 y 10-12-2026)], [Cinco afirmaciones propias con escala de 1 a 5 y un comentario opcional, en un formulario en línea; lo aplicó C. Figueroa a quienes usaron la aplicación publicada], [Aplicado: 10 respuestas (@tab-respuestas-cuestionario)],
    [Consentimiento informado], [Texto del SRS: sesión de unos 20 min, sin registrar el nombre en los resultados ni grabar rostro o voz, participación voluntaria y retiro con eliminación de las respuestas], [Protocolo diseñado: sin firmas, no hubo participantes. Cuestionario breve: las 10 personas dieron su consentimiento por chat privado antes de recibir el enlace],
  )
] <tab-instrumentos-validacion>

*Respuestas del cuestionario breve.* Los participantes se identifican como P1 a P10, en orden de respuesta; el formulario original, que registra el correo de cada persona, no se incluye. Afirmaciones: (1) me resultó fácil navegar por la aplicación y comprender su funcionamiento; (2) encontré dificultades para localizar las ofertas de mi interés; (3) la información de las ofertas se presenta de forma clara y comprensible; (4) considero que necesitaría ayuda para utilizar correctamente la aplicación; (5) me sentiría cómodo utilizando RadarOfertas con frecuencia para encontrar ofertas. Escala: 1, muy en desacuerdo; 5, muy de acuerdo. Fuente: `docs/e4/mediciones/usabilidad/`.

#tabla([Respuestas anonimizadas del cuestionario breve])[
  #data-table(
    columns: (16%, 18%, 13%, 13%, 13%, 13%, 14%),
    header: ([Participante], [Fecha], [(1)], [(2)], [(3)], [(4)], [(5)]),
    [P1], [09-12-2026], [5], [3], [5], [1], [5],
    [P2], [09-12-2026], [5], [1], [5], [1], [5],
    [P3], [10-12-2026], [3], [4], [2], [1], [3],
    [P4], [10-12-2026], [5], [5], [5], [1], [5],
    [P5], [10-12-2026], [5], [2], [4], [1], [5],
    [P6], [10-12-2026], [5], [2], [5], [1], [5],
    [P7], [10-12-2026], [5], [4], [4], [1], [4],
    [P8], [10-12-2026], [5], [2], [5], [1], [4],
    [P9], [10-12-2026], [5], [1], [5], [1], [5],
    [P10], [10-12-2026], [5], [1], [5], [1], [5],
  )
] <tab-respuestas-cuestionario>

Comentarios, textuales salvo las viñetas de P3, unidas por punto y coma:

- P3: «La iniciativa es buena, y la interfaz es agradable. Pero quedan pulir detalles: la búsqueda es muy lenta, +5segs para que cargue la lista; considerar en algún momento otro mapa; al crear un aviso se puede considerar la opcion de escribir la ubicación; al cancelar un aviso y al entrar de nuevo aparece el borrador de lo anterior, se espera que al cancelar se empiece desde 0, para no borrar todo a mano.»
- P10: «Muy buena iniciativa chicos, mi única recomendación u opinión es que los precios deberían salir en la publicación al tocarla.»


// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo E · Manual de instalación] <anexo-instalacion>

#guia(
  criterio: [C6: «el repositorio permite instalar el sistema siguiendo el manual»; C10: traspaso.],
  exige: [Instalación desde cero en local y despliegue en los servicios gratuitos, con variables de entorno (sin secretos) y verificación final. Probarlo con alguien que no lo haya instalado antes.],
  fuentes: [AGENTS.md, «Comandos»; `docker-compose.yml`; `apps/*/.env.example`; `specs/006-despliegue-ci/quickstart.md`.],
)

El manual resume `AGENTS.md` («Comandos»), `docker-compose.yml`, los `.env.example` de cada aplicación y el contrato de entornos de la 006 (`specs/006-despliegue-ci/contracts/entornos.md`). Ningún valor secreto aparece aquí ni en el repositorio.

*E.1 Requisitos.* Git, Docker con Docker Compose, Python 3.12 o superior y Node 22 o superior. Para producción: cuentas en Vercel (Hobby), Supabase (Free) y Cloudflare (R2), y acceso al repositorio, que es privado.

*E.2 Entorno local completo, con Docker.* Desde la raíz del repositorio:

```bash
docker compose up --build    # PostGIS en :5432, API en :8000 y PWA en :5173
```

La base aplica sola las migraciones de `db/migrations/` al crear el volumen; para reaplicarlas, `docker compose down -v`. El servicio `api` trae una clave de sesión de uso exclusivamente local. La PWA queda en `http://localhost:5173`.

*E.3 API y PWA fuera de Docker (para desarrollar).* Con la base levantada (`docker compose up db`):

```bash
cd apps/api
python -m venv .venv
.venv/bin/python -m pip install -r requirements-dev.txt   # Windows: .venv/Scripts/python
cp .env.example .env          # completar JWT_SECRET (32 caracteres o más)
.venv/bin/python -m uvicorn app.main:app --reload

cd ../web
npm install
cp .env.example .env.local
npm run dev
```

`JWT_SECRET` se genera con `python -c "import secrets; print(secrets.token_urlsafe(48))"`. Con `FOTOS_BACKEND=local` las fotos quedan en disco y la API las sirve en `/ofertas/fotos`.

*E.4 Verificación local.* `curl http://localhost:8000/health` responde `{"status":"ok"}`; en la PWA se puede crear una cuenta, publicar una oferta y verla en la cola de moderación. Para dar el rol de moderador no hay interfaz: se hace con una sentencia en la base, como indica `specs/004-cola-aprobacion/quickstart.md`:

```bash
docker compose exec db psql -U radar radarofertas -c "update usuario set rol = 'moderador' where email = '<correo>'"
```

Las pruebas se corren con `python -m flake8` y `python -m pytest --cov=app` en `apps/api`, y con `npm run lint`, `npm run typecheck`, `npm test` y `npm run build` en `apps/web`. Sin la base arriba, las pruebas de integración de la API se omiten en local. El tiempo de instalación en una máquina limpia no se midió (meta de 15 min; RNF-P-1).

*Datos de demostración (solo local).* `db/seeds/demo.sql` (PR \#31) crea 3 cuentas ficticias de `example.com` (explorador, publicador y moderador, este con el rol ya asignado) y 23 ofertas sintéticas, 20 aprobadas y 3 pendientes, en Concepción centro, el Barrio Universitario, Talcahuano centro y Las Higueras, con fechas relativas al momento de la carga. Se puede recargar, y aborta sin escribir nada si detecta los roles de Supabase. Las fotos de `db/seeds/fotos/` se copian aparte al directorio de fotos de la API. Los comandos y la contraseña de prueba están en `db/seeds/README.md`. Nunca se carga en Supabase ni en el CI. Se verificó el 09-12-2026 con PostgreSQL 18.7 y PostGIS 3.7.0 sin Docker; los comandos `docker compose` de ese README no se han ejecutado.

*E.5 Despliegue en los servicios gratuitos.* El orden y las opciones vienen de `contracts/entornos.md` y del registro de la 006:

+ *Base de datos.* Crear el proyecto de Supabase en la región `sa-east-1`. Aplicar a mano, en orden, cada archivo de `db/migrations/` en el editor SQL y anotarlo en el registro de `db/migrations/README.md`. Las migraciones activan la seguridad por filas en todas las tablas. La `0004` se aplica *antes* de desplegar una API que incluya la 008: sin ella, reportar y la revisión del moderador responden 503 (PR \#26).
+ *Fotos.* Crear un bucket de R2 con acceso público de lectura y un token de API limitado a ese bucket.
+ *API.* Proyecto de Vercel con directorio raíz `apps/api`, sin framework ni build, región `gru1` (declarada en `apps/api/vercel.json`), con acceso a las variables de sistema activado y los despliegues de _preview_ desactivados.
+ *PWA.* Proyecto de Vercel con directorio raíz `apps/web`, framework Vite, build `npm ci && npm run build` y salida `dist`, con los _preview_ desactivados.
+ *Respaldos.* Crear un segundo bucket de R2, privado y distinto del de fotos, y un token limitado a ese bucket. Se recomienda una regla de ciclo de vida de 7 días en el panel de Cloudflare.
+ Cargar las variables de la @tab-variables en Vercel y los secretos del workflow en GitHub (_Settings_, _Secrets and variables_, _Actions_), y publicar con un release `main → production` que integra el dueño de la cuenta de Vercel, después de aplicar en Supabase las migraciones pendientes (ADR-009; `db/migrations/README.md`). Los `schedule` del workflow de purga y respaldo solo corren desde `main`.

#tabla([Variables de entorno de producción (sin valores secretos)])[
  #data-table(
    columns: (24%, 12%, 64%),
    header: ([Variable], [¿Secreta?], [Valor en producción y origen]),
    [`DATABASE_URL` (API)], [Sí], [Cadena del pooler de Supabase en modo transacción, puerto 6543 (panel de Supabase, _Connect_)],
    [`JWT_SECRET` (API)], [Sí], [Clave propia de 32 caracteres o más, distinta de la local],
    [`CORS_ORIGINS` (API)], [No], [Dirección pública de la PWA],
    [`FOTOS_BACKEND` (API)], [No], [`r2`. Con `local`, la API publicada responde 503 a propósito],
    [`FOTOS_URL_BASE` (API)], [No], [Dirección pública del bucket de R2],
    [`R2_ENDPOINT_URL`, `R2_BUCKET` (API)], [No], [Endpoint S3 de la cuenta de Cloudflare y nombre del bucket],
    [`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` (API)], [Sí], [Token de API de R2 limitado al bucket],
    [`PURGA_TOKEN` (API)], [Sí], [Cadena aleatoria de 32 caracteres o más; el workflow la envía al llamar a `/purga`. Redesplegar la API después de cargarla],
    [`CRON_SECRET` (API)], [Sí], [Otra cadena aleatoria, que Vercel envía en el cron diario a `/purga`. Sin ella el cron recibe 401],
    [`VITE_API_URL` (PWA)], [No], [Dirección pública de la API. Se incrusta en el build: cambiarla exige volver a desplegar],
    [`PURGA_URL` (GitHub)], [No], [Dirección completa de `/purga` en la API publicada],
    [`PURGA_TOKEN` (GitHub)], [Sí], [El mismo valor cargado en Vercel],
    [`RESPALDO_DATABASE_URL` (GitHub)], [Sí], [Cadena del pooler de Supabase en modo sesión (puerto 5432 del pooler), porque los runners de GitHub no tienen IPv6],
    [`R2_RESPALDO_ENDPOINT`, `R2_RESPALDO_BUCKET` (GitHub)], [No], [Endpoint S3 de la cuenta y nombre del bucket privado de respaldos],
    [`R2_RESPALDO_ACCESS_KEY_ID`, `R2_RESPALDO_SECRET_ACCESS_KEY` (GitHub)], [Sí], [Token de R2 con lectura y escritura solo sobre el bucket de respaldos],
  )
] <tab-variables>

*E.6 Verificación del despliegue.* Seguir `specs/006-despliegue-ci/quickstart.md`: `/health` responde 200; la PWA carga por HTTPS; una oferta publicada guarda su foto en R2 y nace `pendiente`; la API rechaza orígenes que no están en `CORS_ORIGINS`. El registro del 17-11-2026 deja constancia de esas comprobaciones sobre las direcciones `radarofertas-web.vercel.app` y `radarofertas-api.vercel.app`. Para la purga y el respaldo se sigue `specs/009-purga-respaldo/quickstart.md` §4: correr el workflow a mano con respaldo, revisar que aparezca la copia en el bucket, listarla con `pg_restore --list`, restaurarla en una base nueva cronometrando el tiempo y, a las 24 h y a los 7 días, revisar el historial y contar las copias. Ninguno de esos pasos se ha hecho. La PWA instalable (PR \#30) se comprueba con `curl -I` sobre `/sw.js` y `/manifest.webmanifest` en producción, y en un teléfono: tampoco se ha hecho.

*E.7 Limitaciones conocidas.* Con el repositorio privado, Vercel Hobby solo despliega los commits del dueño de la cuenta. La protección de `main` no está configurada (`AGENTS.md`). El estado de la purga y del respaldo en producción está en @tab-alcance. GitHub envía el correo de falla a quien modificó por última vez el `cron`. La `0004` está aplicada en Supabase desde el 09-12-2026 (`db/migrations/README.md`). El manual no se probó con alguien que no haya instalado el sistema.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo F · Manual de usuario] <anexo-usuario>

#guia(
  exige: [Uso por perfil: explorar sin cuenta, crear cuenta y publicar, confirmar o reportar, y moderar la cola. Con capturas del sistema final.],
  fuentes: [PRD §2.2 (perfiles), §5 (RF); `docs/mockups/` solo como referencia: las capturas deben ser del sistema real.],
)

El manual describe el sistema construido en `main`, por perfil. Los nombres de botones y pantallas son los de la PWA. Todo lo descrito está en producción: «Sigue disponible», la baja de cuenta y «Mis publicaciones» llegaron con el segundo release (PR \#45, 09-12-2026). «Sigue disponible» se recorrió con sesión en local; la baja de cuenta y «Mis publicaciones», todavía no (@tab-alcance).

*F.1 Explorar sin cuenta.* Al abrir la PWA se ve el mapa con las ofertas aprobadas y vigentes cerca de la posición del teléfono, agrupadas cuando están juntas (RF-4). Si el navegador pide permiso de ubicación y se niega, el mapa se puede recorrer a mano. La pestaña «Lista» muestra las mismas ofertas ordenadas de la más cercana a la más lejana, con su distancia (RF-5). El radio de búsqueda es de 5 km. Al tocar un pin o una fila de la lista se abre la ficha de la oferta, con su foto, su descripción, cuándo se publicó y cuánto le queda; «Ir al local» abre la aplicación de navegación del teléfono con el destino (RF-7). La posición de quien consulta no se guarda. Las ofertas nuevas aparecen al volver a la aplicación o con «Recargar» (ADR-006).

*F.2 Crear una cuenta e ingresar.* «Crear cuenta» pide solo un correo, una contraseña de 8 a 128 caracteres y la aceptación de los términos y de la política de privacidad (RF-14). «Ingresar» abre una sesión que dura 7 días.

*F.3 Publicar una rebaja.* Con la sesión abierta, «Publicar» guía en tres pasos (RF-1 a RF-3):
+ _Foto_: «Tomar foto» abre la cámara; si no está disponible, el teléfono ofrece la galería. La foto se reduce y se limpia de metadatos en el propio teléfono antes de enviarse. No se deben fotografiar rostros ni patentes.
+ _Ubicación_: el pin se ubica con el GPS; si la precisión es mala o el GPS no responde, se arrastra el pin hasta el local y se confirma con «Confirmar ubicación». El local debe estar dentro del Gran Concepción.
+ _Datos_: categoría y una descripción o precio de hasta 140 caracteres. «Publicar», en el tercer paso, envía la oferta, que queda «en revisión» hasta que un moderador la apruebe. Cada oferta dura 24 h desde su publicación.
Se pueden publicar hasta 3 ofertas en 10 minutos; la cuarta recibe el aviso «Llegaste al límite de 3 publicaciones en 10 minutos. Podrás publicar de nuevo en …», con los minutos que faltan (RF-11).

*F.4 Reportar una oferta.* En la ficha, «Reportar esta oferta» pregunta «¿Qué pasa con esta oferta?» con cuatro motivos: «Agotada», «Precio falso», «Spam» y «Contenido inapropiado». «Enviar reporte» lo registra y muestra «Gracias. Tu reporte quedó registrado.». Sin sesión, la ficha pide ingresar. No se puede reportar una oferta propia ni reportar dos veces la misma. Con tres reportes de cuentas distintas la oferta se oculta, y un reporte por contenido inapropiado la oculta de inmediato hasta que un moderador decida (RF-9; RB-5). Con la sesión abierta, «Sigue disponible» en la ficha suma una confirmación y muestra cuántas personas dicen que sigue disponible; cada cuenta confirma una vez y no puede confirmar su propia oferta. La ficha sigue advirtiendo que la disponibilidad no está garantizada (RF-8).

*F.5 Advertencias y suspensión.* Cada oferta propia ocultada por tres reportes suma una advertencia, salvo que todos digan «Agotada» (RB-7). Con dos advertencias en las últimas 24 h, «Publicar» avisa: «Tienes 2 advertencias en las últimas 24 horas porque la comunidad reportó ofertas tuyas. Con una más, no podrás publicar durante 7 días.». La tercera suspende la cuenta 7 días, y la suspensión se levanta sola. Mientras dura, «Publicar» muestra «Tu cuenta no puede publicar ofertas hasta el …», con la fecha de término. Una cuenta suspendida puede seguir explorando y reportando (RF-13).

*F.6 Moderar.* El rol de moderador lo asigna el equipo directamente en la base (Anexo E.4). La pestaña «Moderación» muestra las ofertas pendientes, de la más antigua a la más nueva, con su foto. Para cada una, «Aprobar» la publica en el mapa y la lista, y «Rechazar» la descarta sin aviso a quien la publicó; el rechazo no suma advertencias. Se rechaza si la foto muestra rostros o patentes, o si no corresponde a una rebaja. Si otro moderador ya la revisó, la PWA lo avisa y la oferta sale de la cola (RF-15). Al final de la cola, la sección «Ocultas por contenido inapropiado», que solo aparece si hay algo que revisar, lista las ofertas que alguien reportó con ese motivo, con su foto y los reportes por motivo. «Suspender a quien publicó» confirma el reporte y suspende la cuenta 7 días; «Restaurar» lo desestima, la cuenta sigue habilitada y la oferta vuelve al mapa, salvo que tenga tres reportes que cuentan. Sin decisión, la oferta sigue oculta y la cuenta, habilitada. «Recargar» actualiza la cola y esta sección.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo G · Contrato de la API] <anexo-api>

#guia(
  exige: [Si se declara OpenAPI como estándar técnico (@restricciones), adjuntar el contrato o su resumen por ruta.],
  fuentes: [FastAPI genera el contrato en `/openapi.json`; rutas en `apps/api/app/routers/`.],
)

FastAPI genera el contrato OpenAPI completo a partir del código y lo publica en `/openapi.json`, con documentación navegable en `/docs`; cada especificación guarda además el contrato de sus rutas en `specs/*/contracts/`. La @tab-anexo-api resume las 22 operaciones de `main` (commit `691aa32`), contadas en el contrato que genera la aplicación. Desde el segundo release (PR \#45, 09-12-2026), producción expone también las de la 010 a la 012.

#tabla([Rutas de la API en `main`])[
  #data-table(
    columns: (45%, 15%, 40%),
    header: ([Ruta], [Sesión], [Para qué]),
    [`POST /auth/registro`, `POST /auth/sesion`], [No], [Crear cuenta e iniciar sesión (RF-14)],
    [`GET /auth/yo`], [Sí], [Cuenta propia, advertencias y suspensión (RF-13)],
    [`DELETE /auth/cuenta`], [Sí], [Baja voluntaria de la cuenta (011)],
    [`GET /cuenta/ofertas`], [Sí], [«Mis publicaciones» (012)],
    [`POST /ofertas`], [Sí], [Publicar una oferta con su foto (RF-3, RF-11)],
    [`GET /ofertas/categorias`], [No], [Catálogo de categorías],
    [`POST /ofertas/cercanas`], [No], [Ofertas aprobadas en un radio, en GeoJSON (RF-4, RF-5)],
    [`GET /ofertas/{id}`], [No], [Ficha de una oferta (RF-7)],
    [`GET /ofertas/fotos/{clave}`], [No], [Foto, solo con el almacenamiento local (desarrollo y CI)],
    [`POST`, `GET /ofertas/{id}/confirmaciones`], [Para confirmar], [«Sigue disponible» y su conteo (RF-8, 010)],
    [`POST /ofertas/{id}/reportes`], [Sí], [Reportar una oferta (RF-9)],
    [`GET /moderacion/cola`; `POST …/ofertas/{id}/aprobar`, `…/rechazar`], [Moderador], [Cola de aprobación (RF-15)],
    [`GET /moderacion/revisiones`; `POST …/revisiones/{id}/suspender`, `…/restaurar`], [Moderador], [Ofertas ocultas por contenido inapropiado (RF-9, RF-13)],
    [`POST`, `GET /purga`], [Token propio], [Purga de lo vencido (RF-10); el `GET` es para el cron de Vercel],
    [`GET /health`], [No], [Estado de la API, sin consultar la base],
  )
] <tab-anexo-api>


// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo H · Bitácora semanal del equipo y actas de reunión] <anexo-bitacora>

#guia(
  exige: [Registro de acuerdos, responsables, plazos y estado (enunciado §8.2). Además, las actas: cada integrante condujo al menos dos reuniones.],
  fuentes: [SRS, Anexo C (bitácora hasta E1); actas posteriores.],
)

La bitácora de E1 tiene tres reuniones con quién las condujo. Después de E1 los acuerdos quedaron registrados en el PRD, los ADR, el plan de desarrollo y las especificaciones, pero no como actas de reunión. La tabla reúne los acuerdos con fecha que esos documentos registran. Después de E1 no se registraron actas, así que no se puede acreditar quién condujo cada reunión.

#tabla([Bitácora semanal del equipo])[
  #data-table(
    columns: (12%, 46%, 16%, 12%, 14%),
    header: ([Fecha], [Acuerdo], [Responsable], [Plazo], [Estado]),
    [02-10-2026], [Restricciones del proyecto, diseño de la encuesta y secciones iniciales de E1. Condujo A. Bustos], [A. Ibacache], [04-10-2026], [Hecho],
    [04-10-2026], [Revisión del diagrama C4, matriz MoSCoW y primeros RF y RNF. Condujo C. Figueroa], [C. Figueroa], [06-10-2026], [Hecho],
    [08-10-2026], [Consolidación de E1, presupuesto, Gantt y formato. Condujo M. Figueroa], [D. Soto], [08-10-2026], [Hecho],
    [18-10-2026], [Supabase reemplaza a Neon (ADR-001)], [A. Bustos], [—], [Hecho],
    [19-10-2026], [Costo minimizado, explorar sin cuenta, hosting gratuito de ALT-3 y ALT-4 y foto de 500 KB (ADR-002 a ADR-005)], [A. Bustos], [—], [Hecho],
    [12-11-2026], [Línea de corte para E3: flujo principal desplegado; RF-7, RF-9, RF-10, RF-11 y RF-13 después de E3], [Equipo], [17-11-2026], [Hecho el tramo de E3. Lo posterior no estaba ejecutado al 07-12-2026; se integró a `main` y se desplegó el 09-12-2026 (PR \#26, \#28 y \#35)],
    [12-11-2026], [Asignación de las especificaciones 001 a 006], [Un dueño por especificación], [E3], [Hecho: las seis en `main` el 16-11-2026],
    [12-11-2026], [Decisiones sobre quién modera, desde cuándo corre la vigencia de 24 h, región de Supabase, dirección pública de las fotos, duración de la sesión, área de servicio, retorno a quien publica, refresco del mapa y dónde se calcula Haversine], [D. Soto], [—], [Hecho],
    [12-11-2026], [Datos de prueba en `db/seeds/`], [A. Ibacache], [Lo antes posible], [Hecho el 09-12-2026 solo para la base local (PR \#31); sin usar en mediciones ni con usuarios],
    [12-11-2026], [Plan de pruebas y medición de los RNF críticos], [A. Ibacache], [E3], [Medidos el 09-12-2026, después de E3: cobertura, CI-1, carga con k6, memoria y Semgrep en local; TLS y HSTS en producción (registro de mediciones del 09-12-2026). Sin medir: disponibilidad, despliegue, RTO real y máquina limpia],
    [12-11-2026], [Validación con usuarios: protocolo y SUS], [A. Ibacache, con D. Soto], [Antes de E3 o con fecha], [No ejecutada como se diseñó; cuestionario breve con 10 personas el 09 y 10-12-2026 (C. Figueroa)],
    [12-11-2026], [Turnos de moderación, mitigación de R-15], [D. Soto], [E3], [Pendiente. Desde el 10-12-2026 a cargo de C. Figueroa, sin calendario],
    [12-11-2026], [Texto de los términos y de la política de privacidad], [Por asignar], [01-12-2026], [Con atraso: la política en producción el 10-12-2026 (PR \#25 y \#50), con marcadores por completar; los términos, pendientes],
    [15-11-2026], [ADR-006 y ADR-007; límite de consultas por IP, ubicación de los documentos de E2 y alcance del respaldo], [A. Bustos], [—], [Hecho],
    [15-11-2026], [El repositorio queda privado], [Equipo], [—], [Hecho],
    [17-11-2026], [Proyectos de Vercel y despliegue], [J. San Martín], [14-11-2026], [Hecho con 3 días de atraso],
    [19-11-2026], [Compromisos de E3: RF-7, RF-9, RF-10, RF-11 y RF-13 y cobertura ≥ 75 % hasta el 30-11; mediciones desde el 01-12; política de privacidad antes del 01-12], [Equipo], [30-11-2026], [Con atraso: RF-7 en `main` el 09-12-2026; RF-9, RF-10, RF-11 y RF-13 en `main` el 09-12-2026 y desplegados ese día (PR \#26, \#28 y \#35). Cobertura de la API de 96 % en el CI. Mediciones parciales el 09-12-2026. Política de privacidad publicada el 10-12-2026 (PR \#25 y \#50), con marcadores por completar],
    [02-12-2026], [ADR-008 aceptada; no cuenta como iteración (ADR-008)], [Equipo], [—], [Hecho],
    [07-12-2026], [Ventana de RF-11 y decisiones sobre la purga de pendientes y rechazadas, el estado `oculta`, la ventana de advertencias, la duración de la suspensión, la retención de eventos, el retorno a quien publica y los reportes por contenido inapropiado; especificaciones de backlog 007 a 010], [D. Soto], [—], [Hecho],
    [09-12-2026], [Integrar las especificaciones 008 y 009, la PWA instalable y los datos de demostración (PR \#26 a \#31), y publicar el primer release `main → production` (PR \#35, ADR-009)], [Integró la cuenta de J. San Martín, dueño de la cuenta de Vercel], [E4], [Hecho; pendientes en @tab-alcance],
    [09-12-2026], [Integrar las especificaciones 010 a 012 y el rediseño de la PWA (PR \#38 a \#42, ADR-010)], [Integró la cuenta de J. San Martín], [E4], [Desplegado con el segundo release (PR \#45)],
    [09-12-2026], [Segundo release `main → production` (PR \#45), con los PR \#37 a \#44 y sin migraciones; relanzado a mano por el cupo diario de Vercel (@despliegue)], [Merge: cuenta `TheAmazingLife`, de J. San Martín. Relanzamiento y prueba de humo: agente, a pedido del equipo], [—], [Hecho. Falta el recorrido con sesión],
    [10-12-2026], [Tercer release `main → production` (PR \#50), con la política de privacidad, el aviso de primera visita y la corrección del pin (PR \#25 y \#46 a \#49), sin migraciones], [Merge: cuenta `TheAmazingLife`, de J. San Martín], [—], [Hecho: desplegado 23 s (API) y 28 s (PWA) después del merge. Falta el recorrido con sesión],
  )
] <tab-bitacora>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo I · Declaración de uso de IA generativa] <anexo-ia>

#guia(
  exige: [Qué herramientas se emplearon, en qué componentes y con qué propósito (enunciado §9.1). El equipo responde íntegramente por el contenido entregado. Cada integrante agrega sus filas.],
  fuentes: [Formato de la declaración del informe E2.],
)

El uso de IA generativa está permitido y es de declaración obligatoria (enunciado §9.1). La tabla declara el uso que consta en el repositorio: la configuración de los asistentes (`.claude/skills/`, `.opencode/commands/` y `.specify/`), los commits que declaran co-autoría de un modelo y los registros que nombran a un agente. Las cuentas de git corresponden a los integrantes así: `TheAmazingLife` y «Joaquin San Martin Vargas», J. San Martín; `diss17`, «Daniel» y «Daniel Soto», D. Soto; `Ado-do` y «adodo», A. Bustos; `Krozzito`, C. Figueroa; `martinfigue30`, M. Figueroa; `alanyur`, A. Ibacache. El equipo responde íntegramente por el contenido entregado, incluido el generado con estas herramientas. Fuera de lo que muestra la tabla, ningún integrante declaró otro uso de IA generativa.

#tabla([Declaración de uso de IA generativa])[
  #data-table(
    columns: (20%, 28%, 52%),
    header: ([Herramienta], [Componente o sección], [Propósito y control humano]),
    [Claude (Anthropic), mediante Claude Code], [SRS de E1: resumen ejecutivo, detalle de RF, justificación de RNF, protección de datos, alternativas, anexos B, D y H, y diagrama C4], [Revisión contra la rúbrica y el enunciado, búsqueda de fuentes públicas y propuesta de redacción; el equipo verificaría las fuentes contra el original. Declarado en el SRS, Anexo E],
    [Claude (Anthropic), mediante Claude Code (modelos Claude Fable 5.2 y Claude Opus 5.5)], [Código de la API y de la PWA, pruebas, CI, especificaciones de Spec Kit, PRD, ADR y documentación del repositorio], [Generación y refactorización de código, generación de pruebas y redacción de documentación. 91 commits del historial, entre el 12-11-2026 y el 10-12-2026, declaran co-autoría de Claude: 47 de D. Soto, 40 de A. Bustos y 4 de J. San Martín (`git log --all`, línea `Co-Authored-By`). J. San Martín usó Claude Code en local y en la web, y la mayoría de sus commits no declara co-autoría. Los cambios se integraron por pull request con la CI, pero solo 2 de los 50 pull requests (\#18 y \#20) tienen una revisión registrada en GitHub; los demás los integró su autor o otro integrante sin revisión formal. J. San Martín revisó sus propios pull requests],
    [Spec Kit con las integraciones de Claude Code y OpenCode], [Especificaciones 001 a 010: `spec.md`, `plan.md`, `research.md`, `tasks.md` y `quickstart.md`], [Spec Kit (`.specify/`) es un conjunto de plantillas y comandos que un asistente de IA ejecuta para especificar, planificar, generar tareas e implementar (`AGENTS.md`, «Spec Kit»). OpenCode lo integró D. Soto el 15-11-2026 (commit `809ef01`) y lo usó principalmente cuando no tenía acceso a Claude Code; el resto de las especificaciones se trabajó con Claude Code],
    [Claude Code, como agente a pedido del equipo], [Verificación del despliegue del 17-11-2026], [Consultas de lectura y `curl` contra la API publicada, revisión de la foto publicada, de CORS y de secretos en el historial. El registro identifica al agente como autor de esas filas],
    [Claude (Anthropic), mediante un _artifact_ de tipo Slides de claude.ai], [Presentación de E3 (`docs/e3/`)], [J. San Martín generó la base de las 12 láminas con IA y la consolidó con iteraciones y cambios manuales (`docs/e3/README.md`)],
    [Claude (Anthropic), mediante Claude Code en local y en la web], [Especificaciones 008 a 012, PWA instalable, datos de demostración y rediseño (PR \#26 a \#48, de J. San Martín)], [Generación del código, las pruebas y la documentación con el flujo de Spec Kit. Los commits de estos cambios casi no declaran co-autoría; las ramas `claude/…` de los PR \#26, \#27 y \#29 son las que crea Claude Code en la web. J. San Martín revisó sus propios pull requests, con la CI como control automático],
    [Herramienta de generación de imágenes con IA], [Siete fotos de los datos de demostración (`db/seeds/fotos/`, PR \#31)], [Imágenes generadas con IA, una por categoría, sin personas, marcas ni texto, y sin metadatos EXIF; no son fotos de locales reales (`db/seeds/README.md`). Se usan solo en la base local. Generadas con Gemini (Google)],
    [Google Stitch], [Mockups de cuatro vistas de la PWA (`docs/mockups/`)], [Generar el aspecto de las vistas de mapa, lista, ficha y publicar; del resultado se tomó solo el aspecto, no las funciones (ADR-008)],
    [Claude (Anthropic), mediante Claude Code], [Estructura base del informe (02-12-2026)], [Ordenar los capítulos según el enunciado §6 y la rúbrica R4; redactar las guías de cada sección (criterio, exigencia y documentos fuente); armar las tablas vacías, la tabla de correspondencia ABET (con citas textuales obtenidas de abet.org) y el índice de ADR (fechas y estados copiados de `docs/adr/`); pasar REF-1 a REF-11 del SRS a `refs.yml`. No generó datos ni resultados. La estructura la aprobó J. San Martín, que revisó e integró el pull request \#20 (commit `25835fd`)],
    [Claude (Anthropic), mediante Claude Code], [Redacción del informe E4 (09-12-2026), incluidos el capítulo de conclusiones y los anexos], [Redactar cada sección a partir de los documentos del repositorio (PRD, ADR, especificaciones, E2 y E3), citando la fuente de cada dato y marcando como «Por confirmar» lo que no tiene evidencia. No generó mediciones ni resultados de validación; las evaluaciones del aprendizaje y del proceso que propuso quedaron marcadas como borrador hasta el cierre. A. Bustos revisa el texto completo antes de la entrega],
    [Claude (Anthropic), mediante Claude Code con búsqueda y lectura web], [Cierre del informe E4 (10-12-2026)], [Investigar fuentes públicas y cruzarlas entre sí (población alcanzable del piloto con la matrícula del SIES; valor hora con mifuturo.cl y la Ley 21.561), y llevar al informe las respuestas del equipo. Las cifras de mifuturo.cl las consultó A. Bustos directamente en el sitio. En la última revisión (22:20 hora de Chile): actualizar las cifras al corte final (pull requests, commits con co-autoría y ejecuciones de la purga, con `gh` y `git log`), comprobar en el JavaScript publicado que el tercer release (PR \#50) llevó la política a producción y quitar las marcas de borrador de @conclusiones. El equipo no respondió el cuestionario de reflexión; A. Bustos, responsable del informe, revisó y aprobó esas evaluaciones],
    [Claude Code, como agente a pedido de A. Bustos], [Recorridos de la 008 y la 010 en local; lectura del egress de Supabase y análisis del cuestionario breve (10-12-2026)], [Escribir y ejecutar el script del recorrido (Playwright contra una base local con datos sintéticos) y registrar el resultado de cada paso; contrastar las cifras de egress con las capturas del panel; anonimizar las respuestas del cuestionario y calcular medianas e intervalos de Wilson. Las capturas del egress y las respuestas las aportó el equipo],
    [Gemini 4 Neon (Google), mediante Antigravity CLI], [Informe E4 (09-12-2026)], [Revisión adversarial del texto, usada por A. Bustos solo como revisor: busca objeciones que luego se contrastan con el repositorio (commit `67e2cce`)],
  )
] <tab-ia>
