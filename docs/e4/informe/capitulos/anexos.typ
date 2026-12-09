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
    [#link(<anexo-adr>)[B]], [Bitácora de decisiones de diseño (ADR-001 a ADR-008)], [Enunciado §6, E4; R4-C4],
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
    [Satisfacer necesidades y especificaciones], [«a process of devising a system, component, or process to meet desired needs and specifications within constraints»], [@problema-evidencia, @rf-finales, @rnf-finales], [Requisitos finales en @tab-rf y @tab-rnf; veredicto por objetivo en @tab-cumplimiento (12 de 12 RF Must en `main`, PR \#26 y \#28, y en producción desde el release \#35 del 09-12-2026)],
    [Dentro de restricciones], [«within constraints»; ejemplos: _cost, schedule, legal considerations, usability, maintainability_…], [@restricciones], [Registro final en @tab-restricciones; su evolución desde E1 en @tab-evol-restricciones (Anexo C)],
    [Proceso iterativo y de toma de decisiones], [«an iterative, creative, decision-making process»], [@iteraciones, @matriz], [Iteraciones con disparador, alternativas, decisión y efecto verificado en @tab-iteraciones; bitácora ADR-001 a ADR-008 en @tab-adr (Anexo B)],
    [Aplicación de ciencias básicas, matemática y ciencias de la ingeniería], [«the basic sciences, mathematics, and engineering sciences are applied to convert resources into solutions»], [@ciencia-1, @ciencia-2], [CI-1, Haversine contra `ST_Distance`: error máximo 0,20 % con meta ≤ 0,5 %; CI-2, Argon2id y JWT: 15 de 15 pruebas (E3, lámina 6)],
    [Identificar oportunidades], [Actividad del proceso de diseño], [@problema-evidencia, @estado-arte], [Caso del problema con fuentes y mapa de partes interesadas (@partes-interesadas); EV-3 y EV-4 siguen como hipótesis (PRD §1.4, §16.1)],
    [Desarrollar requisitos], [Actividad del proceso de diseño], [@rf-finales, @rnf-finales, @evolucion], [@tab-rf, @tab-rnf y @tab-evolucion, con cada cambio C-1 a C-18 respecto de E1 y su causa (PRD §15)],
    [Análisis y síntesis], [Actividad del proceso de diseño], [@arquitectura, @dimensionamiento], [Modelos C4 y de secuencia en @arquitectura; dimensionamiento del piloto en @tab-dimensionamiento; componentes construidos en @tab-componentes],
    [Generar múltiples soluciones], [Actividad del proceso de diseño], [@alternativas], [Cuatro alternativas descritas al mismo nivel: ALT-1 a ALT-4 (E2; ADR-004)],
    [Evaluar soluciones frente a los requisitos], [Actividad del proceso de diseño], [@matriz, @medicion-rnf], [Matriz ponderada con pesos justificados (ADR-002): ALT-1 4,35 frente a ALT-4 4,15 (ADR-004); RNF medidos en @tab-medicion-rnf],
    [Considerar riesgos], [Actividad del proceso de diseño], [@riesgos], [Registro vigente en @tab-riesgos; evolución E1 → E4 en @tab-evol-riesgos (Anexo C)],
    [Asumir intercambios], [Actividad del proceso de diseño], [@intercambios], [Intercambios «se sacrificó X para obtener Y, por la restricción Z» en @tab-intercambios (E2 L11; PRD §12.1)],
    [Salud pública, seguridad y bienestar], [Student Outcome 2: «with consideration of public health, safety, and welfare»], [@factores, @etica], [@tab-factores; datos personales tratados en @tab-datos-personales (Ley 21.719)],
    [Factores globales, culturales, sociales, ambientales y económicos], [Student Outcome 2: «global, cultural, social, environmental, and economic factors»], [@factores, @costo-beneficio], [@tab-factores; presupuesto en @tab-presupuesto-rol y @tab-presupuesto-item],
    [Estándares de ingeniería y restricciones múltiples], [Criterio 5: «incorporates appropriate engineering standards and multiple constraints»], [@restricciones], [@tab-restricciones; licencias en @tab-licencias; contrato OpenAPI en @tab-anexo-api (Anexo G)],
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
  )
] <tab-adr>

A continuación va una síntesis de cada ADR con sus cinco elementos: disparador, alternativas, decisión, consecuencias y efecto verificado. El texto completo, con las fuentes consultadas y la lista de documentos afectados, está en `docs/adr/` del repositorio. Los ADR no se editan después de aceptados: cuando una decisión posterior reemplaza una parte, se escribe un ADR nuevo y el anterior lo indica en su estado.

*ADR-001 · Supabase reemplaza a Neon (18-10-2026; decide A. Bustos, líder técnico).* _Disparador_: el dimensionamiento del SRS §2.3 estimaba unas 111 CU-h/mes frente a las 100 gratuitas de Neon, que suspende el cómputo al excederlas (R-12); es una estimación, no una medición. _Alternativas_: seguir en Neon con mitigaciones, Neon de pago (unos US\$ 12/mes), Supabase Free solo como PostgreSQL, o PostgreSQL en un VPS propio. _Decisión_: Supabase Free en São Paulo, solo como motor de base de datos; la autenticación, la moderación y el límite de tasa siguen en la API propia. _Consecuencias_: se cierra R-12; aparecen R-13 (pausa tras 7 días sin actividad) y R-14 (sin respaldos administrados, que se suplen con un `pg_dump` horario a R2); la API se conecta por el pooler en modo transacción y sin sentencias preparadas. _Efecto verificado_ (PoC, 22-10-2026): egress proyectado de 0,64 GB/mes (13 % de la cuota) y primera respuesta en frío p95 de 2,36 s (n = 10, el SRS pedía 20). El tamaño del respaldo y el RTO quedaron sin medir.

*ADR-002 · El costo se minimiza y se reponderan los criterios (19-10-2026; A. Bustos).* _Disparador_: revisión interna de la matriz; el informe y la presentación de E2 trataban distinto la restricción «exactamente US\$ 0». _Alternativas_: mantenerla como filtro eliminatorio, dar costo 1 a quien la incumpla, fijar un tope, o minimizar el costo con una escala absoluta. _Decisión_: costo objetivo US\$ 0, medido como equivalente mensual a 12 meses, con escala de 1 a 5 fijada antes de puntuar; pesos de costo y de fricción al 25 %. _Consecuencias_: ALT-1 gana con los pesos nuevos y con los anteriores; la ventaja sobre ALT-4 proviene casi por completo del costo. _Efecto verificado_: con los puntajes medidos en la PoC, ALT-1 se mantuvo primera (4,35).

*ADR-003 · El Explorador consulta sin cuenta (19-10-2026; A. Bustos).* _Disparador_: el SRS se contradecía: el perfil Explorador figuraba como «usuario registrado» y la mitigación de R-9 pedía explorar sin cuenta. _Alternativas_: explorar sin cuenta, cuenta obligatoria para todo, o mapa sin cuenta con detalles solo con cuenta. _Decisión_: mapa, lista, filtros, búsqueda y ficha sin cuenta; la cuenta se pide al publicar, confirmar o reportar; límite de 60 consultas/min por IP y caché de borde de 30 a 60 s (esta última la reemplaza ADR-006). _Consecuencias_: menos datos personales tratados; las lecturas anónimas quedan expuestas al _scraping_ hasta que exista el límite por IP. _Efecto verificado_: pendiente; la validación del concepto que debía preguntarlo no se registró.

*ADR-004 · ALT-4 y ALT-3 con su hosting gratuito verificado (19-10-2026; A. Bustos).* _Disparador_: dos supuestos de costo sin fuente en la matriz (un VPS de pago para ALT-4 y cómputo gratuito sin proveedor para ALT-3). _Alternativas_: evaluar ALT-4 en Oracle Cloud _Always Free_ o mantener el VPS de pago; evaluar ALT-3 con su diseño actual o con uno reescrito. _Decisión_: ALT-4 con costo 4 y ALT-3 con costo 4 y calendario 4; ALT-1 sigue elegida (4,35 frente a 4,15), con una condición de reapertura: que el egress medido supere 2,5 GB/mes. _Consecuencias_: la decisión deja de ser robusta frente a ALT-4; mover en ±1 el costo o la fricción de ALT-1 o de ALT-4 cambia la ganadora. _Efecto verificado_: egress de 0,64 GB/mes sin caché; la decisión no se reabrió.

*ADR-005 · El límite de la foto sube de 250 KB a 500 KB (19-10-2026; A. Bustos).* _Disparador_: la PoC (prueba 1) mostró que Safari en iOS no genera WebP y entrega JPEG: 354 KB en un iPhone 13 y 611 KB en un iPhone 13 Pro con calidad 0,8. _Alternativas_: mantener 250 KB con otra justificación, subir a 500 KB, agregar una miniatura o bajar a 150 KB. _Decisión_: ≤ 500 KB, WebP donde el navegador lo genere y JPEG en iOS, lado mayor ≤ 1280 px y ajuste automático de calidad. _Consecuencias_: ninguna cuota gratuita se acerca a su límite; se aparta del SRS v1.0.0. _Efecto verificado_: Android de 29 a 80 KB en WebP; iPhone 13 Pro con la página ajustada, 298 KB y p95 168 ms (n = 30). El ajuste con una foto mayor a 500 KB quedó por verificar.

*ADR-006 · Las respuestas con ofertas no usan caché de borde (decisión del 12-11-2026, registrada el 15-11-2026; D. Soto).* _Disparador_: auditoría del PRD (P-36): la caché de ADR-003 impedía cumplir los 5 s de RF-3 y el ocultamiento inmediato de RF-9. _Alternativas_: mantener la caché o eliminarla en las respuestas con ofertas. _Decisión_: sin caché de borde; el mapa se actualiza al volver a la aplicación y con un botón. _Consecuencias_: R-13 pierde una mitigación y las lecturas anónimas quedan sin protección hasta el límite por IP. _Efecto verificado_: pendiente; el egress sin caché ya estaba medido en la PoC (13 % de la cuota).

*ADR-007 · El respaldo incluye solo lo que persiste (15-11-2026; A. Bustos).* _Disparador_: auditoría del PRD (P-38): un respaldo completo guardado 7 días conservaría ofertas purgadas, contra la purga en 25 h o menos. _Alternativas_: respaldar solo las tablas que persisten, respaldar todo con retención corta, o respaldar todo y declarar la excepción. _Decisión_: el `pg_dump` contiene solo `usuario`, `evento_emisor` y `categoria`. _Consecuencias_: una restauración pierde las ofertas vigentes (a lo más 24 h); las copias siguen teniendo correos y hashes. _Efecto verificado_ (09-12-2026, en el CI): con una oferta en la base, la copia trae solo las tres tablas y, restaurada en una base nueva desde las migraciones, queda con 1, 1 y 7 filas y `oferta` vacía (spec 009, quickstart §6; PR \#28). La pregunta abierta de si la copia lleva el esquema quedó respondida: solo datos, porque el esquema sale de las migraciones (spec 009, research D9). La copia real contra Supabase, su tamaño y el RTO siguen sin medir (spec 009, T026).

*ADR-008 · Tailwind CSS para los estilos de la PWA (16-11-2026, aceptada el 02-12-2026; A. Bustos, a propuesta de D. Soto).* _Disparador_: la llegada de los mockups, escritos con clases de Tailwind; el equipo decidió que no cuenta como iteración de diseño. _Alternativas_: Tailwind en el build con todas las pantallas migradas, CSS plano con variables, Tailwind adoptado pantalla por pantalla, o Tailwind por CDN. _Decisión_: Tailwind 4 en el build, migración completa, fuente e íconos empaquetados; de los mockups se toma el aspecto y no las funciones. _Efecto verificado_ (16-11-2026): lint, tipos, 120 de 120 pruebas de Vitest y build correctos; el CSS sube 3,86 kB gzip y el JavaScript 7,61 kB gzip. El contraste (RNF-U-1) y el recorrido en teléfonos no tienen resultado registrado.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo C · Evolución de los registros de restricciones y riesgos] <anexo-registros>

#guia(
  exige: [Registros de restricciones y riesgos (enunciado §6, E4). La versión final está en @tab-restricciones y @tab-riesgos; aquí va cómo cambiaron entre E1, E2, E3 y E4, para que se pueda reconstruir la evolución (R4-C2).],
  fuentes: [SRS §2.6 y §12; PRD §10, §12 y §15 (C-4, C-10).],
)

Las dos tablas reconstruyen cómo cambiaron los registros entre el SRS v1.0.0 de E1 (§2.6 y §12), la revisión de diseño de E2 (láminas 1, 11 y 12, y el PRD §10 y §12, que la recogen) y el estado al cierre. La columna de E4 describe lo que hay en `main`; la versión vigente de cada registro está en @tab-restricciones y @tab-riesgos.

#tabla([Evolución del registro de restricciones de diseño (E1 → E4)])[
  #data-table(
    columns: (14%, 26%, 26%, 34%),
    header: ([Restricción], [E1 (SRS §2.6)], [E2 y E3], [Al cierre (E4)]),
    [Costo], [«Exactamente US\$ 0» mensuales; excluía alternativas], [Costo minimizado con objetivo US\$ 0 y puntuado en la matriz al 25 % (ADR-002; C-4). Se cambia Neon por Supabase sin salir del nivel gratuito (ADR-001; C-1)], [Se opera en los niveles gratuitos de Vercel, Supabase, R2 y GitHub (E3, lámina 10). Con el plan Free de GitHub, la purga usaría 1.440 a 1.488 de los 2.000 min/mes de Actions (spec 009, research D6). Facturación en US\$ 0 verificada en los paneles: #pend(body: [Por confirmar (medición)])],
    [Calendario], [Todos los RF Must desplegados y validados antes de E3 (semana 14); 10 h/semana por integrante], [E2 agrega RF-15 sin asignarlo a un sprint (P-19). Al 12-11-2026 no hay código; se adopta la línea de corte de E3 (PRD §14.1, §14.2)], [8 de 12 RF Must al 07-12-2026 (PRD §14.4); 12 de 12 en `main` el 09-12-2026, un día antes de la entrega (PR \#26 y \#28), y desplegados ese día con el release \#35. Validación no ejecutada (C-15, C-17)],
    [Legal], [Leyes 19.628 y 21.719; solo correo y credencial cifrada; bcrypt o Argon2], [La aprobación previa responde a los datos de terceros en las fotos (T3; C-8). Se elige Argon2id (PRD §13.3)], [Solo correo y hash Argon2id. La política de privacidad sigue sin texto definitivo en `main` (borrador sin integrar en el PR \#25), con la ley vigente desde el 01-12-2026 (PRD §14.4)],
    [Interoperabilidad], [Ruta delegada a apps de navegación por URI (`geo:`, Google Maps, Waze)], [Sin cambio], [«Ir al local» construido (RF-7, spec 007) y recorrido en un navegador; sin probar en Android ni iPhone (spec 007, T012)],
    [Usabilidad], [Publicar con una mano en menos de 30 s; controles ≥ 48 × 48 px], [Sin cambio; T1 de la validación de uso (SRS Anexo B.2)], [Sin medir: la validación de uso no se ejecutó (PRD §14.4)],
    [Sustentabilidad], [100 % de lo vencido invisible a las 24 h y borrado en ≤ 25 h; fotos en WebP], [Foto ≤ 500 KB, WebP o JPEG (ADR-005; C-7). El respaldo solo guarda lo que persiste, para no burlar la purga (ADR-007; C-2). La purga queda fuera de E3 (C-15)], [En `main`, la purga cada 30 min borra lo vencido con su foto y está probada en el CI (spec 009, PR \#28). Corre en producción desde el release \#35 (09-12-2026): la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, quickstart §6). Aun en marcha, un `schedule` atrasado puede llevar el peor caso a unas 48 h (spec 009, research D6)],
    [Constructibilidad], [Tecnología crítica dominada o aprendible en ≤ 2 semanas; inventario por completar antes de E2], [Inventario sin completar (P-26)], [Inventario sin completar. Se agregó Tailwind CSS (ADR-008); ver @tab-aprendizaje],
  )
] <tab-evol-restricciones>

En el registro de riesgos, la exposición es probabilidad × impacto con Baja 1, Media 2 y Alta 3 (E2 L12). Para E1 se calcula con la probabilidad y el impacto del SRS §12; el SRS no la publicaba.

#tabla([Evolución del registro de riesgos (E1 → E4)])[
  #data-table(
    columns: (21%, 10%, 21%, 48%),
    header: ([Riesgo], [E1 (P · I)], [E2 (exposición)], [Al cierre (E4)]),
    [R-1 · Denegación de GPS], [M · A (6)], [4], [Mitigación construida: pin manual sobre el mapa (RF-2, spec 002). Tasa de denegación sin medir],
    [R-2 · Ofertas falsas o spam], [M · A (6)], [4], [La aprobación previa filtra antes de publicar (RF-15). Ocultamiento por reportes y límite por cuenta construidos y probados en `main` (spec 008, PR \#26) y desplegados con el release \#35 (09-12-2026), con la `0004` aplicada en Supabase],
    [R-3 · Validación sin voluntarios], [B · M (2)], [6], [*Materializado*: la validación con usuarios no se ejecutó (PRD §14.4)],
    [R-4 · Fotos con rostros o patentes], [M · A (6)], [3], [Mitigación construida: aviso al capturar y criterio de rechazo en la cola de moderación (`PasoFoto.tsx`, `Cola.tsx`)],
    [R-5 · Sobrecarga académica], [M · M (4)], [4], [El calendario se atrasó (PRD §14.1); la causa no está documentada. #pend(body: [Por confirmar (equipo)])],
    [R-6 · Bloqueo de teselas OSM], [B · M (2)], [No reevaluado], [Mitigación construida: cambio a CARTO tras tres errores de teselas (`CapaBase.tsx`). Condiciones de uso de CARTO por confirmar (plan de desarrollo §1.4)],
    [R-7 · Cámara en Safari iOS], [M · M (4)], [No reevaluado], [Si la cámara falla, el sistema del teléfono ofrece la galería (`PasoFoto.tsx`). Sin prueba en iPhone registrada (spec 002, T025)],
    [R-8 · Cuota de almacenamiento], [B · M (2)], [No reevaluado], [Foto ≤ 500 KB construida. La purga de fotos corre en producción desde el release \#35 (C-15)],
    [R-9 · El registro espanta usuarios], [M · M (4)], [Mitigado], [Mapa, lista y ficha sin cuenta (ADR-003). El límite por IP no está construido (P-15)],
    [R-10 · Cambio de condiciones de un proveedor], [B · A (3)], [No reevaluado], [Entorno completo en `docker compose` (RNF-P-1). Migración en menos de 1 día sin probar],
    [R-11 · Incumplimiento de la Ley 21.719], [M · M (4)], [4], [Argon2id y solo correo y hash. Sin política de privacidad definitiva al 01-12-2026 (PRD §14.4; PR \#25 sin integrar). La purga y la retención de 90 días corren en producción desde el release \#35 (PR \#28)],
    [R-12 · Neon excede 100 CU-h], [M · A (6)], [Cerrado], [Cerrado por ADR-001],
    [R-13 · Supabase restringe o pausa el proyecto], [—], [3 (nuevo)], [Egress medido en la PoC al 13 % (ADR-001). La purga, que mantiene la actividad, corre contra producción desde el release \#35 (spec 009, quickstart §6); su primera ejecución programada: #pend(body: [Por confirmar])],
    [R-14 · Pérdida de datos sin respaldos], [—], [2 (nuevo)], [`pg_dump` horario en `main`, probado en el CI con restauración en una base nueva (spec 009, PR \#28). Sin ejecutar contra Supabase y RTO sin medir (T026)],
    [R-15 · Demora en la aprobación], [—], [9 (nuevo)], [Sin calendario de turnos (P-1); la mediana de espera no se midió],
    [N-1 · Se agota la cuota de GitHub Actions], [—], [— (nuevo en E4)], [Declarado por la spec 009: con el plan Free la purga usa 1.440 a 1.488 de 2.000 min/mes y el margen total queda en 12 a 15 % (research D6)],
    [N-2 · Un `schedule` atrasado deja una oferta más de 25 h], [—], [— (nuevo en E4)], [Declarado por la spec 009: si GitHub atrasa el cron más de unos 30 min seguidos, el cron diario de Vercel acota el peor caso a unas 48 h (research D6 y D7)],
    [Pooler de Supabase en producción], [—], [— (nuevo en E3)], [*Materializado*: el pooler en modo transacción no admite sentencias preparadas; se desactivaron en la conexión (commit `f977ae4`; E3, lámina 11)],
  )
] <tab-evol-riesgos>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo D · Instrumentos y datos de la validación con usuarios] <anexo-validacion>

#guia(
  exige: [Los instrumentos empleados y los datos obtenidos de las dos instancias de validación (enunciado §8.3), y la constancia del consentimiento informado. Datos anonimizados.],
  fuentes: [SRS, Anexos A y B (instrumentos del levantamiento); E3, lámina «Validación»; respuestas y registros de observación.],
)

*Ninguna instancia de validación con usuarios se ejecutó* (PRD §14.4). Este anexo deja los instrumentos tal como se diseñaron y declara, para cada uno, que no hay datos. No se presentan resultados porque no existen.

#tabla([Instrumentos de levantamiento y validación, y su estado])[
  #data-table(
    columns: (22%, 48%, 30%),
    header: ([Instancia], [Instrumento (fuente)], [Estado y datos]),
    [Levantamiento: observación], [Pauta de observación no participante en 15 locales del centro de Concepción (5 farmacias, 5 supermercados _express_, 5 minimarkets), con cuatro variables (SRS Anexo A.1)], [Resultados no incorporados a los documentos (PRD §16.1, C1). #pend(body: [Por confirmar (equipo): si se aplicó])],
    [Levantamiento: encuesta], [Siete preguntas cerradas, n esperado 40 o más, a estudiantes y transeúntes del Barrio Universitario y Plaza Perú (SRS Anexo A.2)], [Resultados no incorporados (PRD §16.1, C1). #pend(body: [Por confirmar (equipo): si se aplicó])],
    [Validación del concepto (semana 10)], [Guion de 20 min con 5 personas sin vínculo con el equipo: preguntas abiertas, recorrido del prototipo y ordenamiento de 8 tarjetas (SRS Anexo B.1)], [Sin registro (ADR-003, efecto verificado)],
    [Validación de uso (semana 13)], [T1: registrarse o ingresar y publicar; T2: encontrar la oferta más cercana de «Farmacias» y abrir la ruta. Métricas: éxito sin ayuda, tiempo de T1, punto de bloqueo y SUS. Éxito: ≥ 80 % sin ayuda, mediana de T1 ≤ 30 s y SUS ≥ 75 (SRS Anexo B.2; E3, lámina 9)], [No ejecutada (PRD §14.4). Sin datos],
    [Cuestionario SUS], [Diez afirmaciones con escala de 1 a 5, en traducción del equipo del cuestionario de Brooke @brooke-sus; puntaje de 0 a 100 (SRS Anexo B.3)], [No aplicado. Sin datos],
    [Consentimiento informado], [Texto del SRS Anexo F: sesión de unos 20 min, sin registrar el nombre en los resultados ni grabar rostro o voz, participación voluntaria y retiro con eliminación de las respuestas], [Sin firmas: no hubo participantes],
  )
] <tab-instrumentos-validacion>

Dos ajustes quedaron sin resolver en el diseño de la validación y se deben resolver antes de aplicarla: si el T1 de 30 s incluye el registro o solo la publicación (P-41), y que T2 pide filtrar por categoría, que es RF-6, un Should que llegó a `main` con el rediseño de ADR-010 el 09-12-2026 (PR \#42) y a producción con el segundo release (PR \#45, 09-12-2026), así que T2 se puede aplicar como está diseñada.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo E · Manual de instalación] <anexo-instalacion>

#guia(
  criterio: [C6: «el repositorio permite instalar el sistema siguiendo el manual»; C10: traspaso.],
  exige: [Instalación desde cero en local y despliegue en los servicios gratuitos, con variables de entorno (sin secretos) y verificación final. Probarlo con alguien que no lo haya instalado antes.],
  fuentes: [AGENTS.md, «Comandos»; `docker-compose.yml`; `apps/*/.env.example`; `specs/006-despliegue-ci/quickstart.md`.],
)

El manual resume `AGENTS.md` («Comandos»), `docker-compose.yml`, los `.env.example` de cada aplicación y el contrato de entornos de la 006 (`specs/006-despliegue-ci/contracts/entornos.md`). Ningún valor secreto aparece aquí ni en el repositorio.

*E.1 Requisitos.* Git, Docker con Docker Compose, Python 3.12 o superior y Node 22 o superior. Para producción: cuentas en Vercel (Hobby), Supabase (Free) y Cloudflare (R2), y acceso al repositorio, que es privado (PRD §13.3, P-21).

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

Las pruebas se corren con `python -m flake8` y `python -m pytest --cov=app` en `apps/api`, y con `npm run lint`, `npm run typecheck`, `npm test` y `npm run build` en `apps/web`. Sin la base arriba, las pruebas de integración de la API se omiten en local. Tiempo de instalación en una máquina limpia: #pend(body: [Por confirmar (medición)]) (meta de 15 min, spec 006, SC-006).

*Datos de demostración (solo local).* `db/seeds/demo.sql` (PR \#31) crea 3 cuentas ficticias de `example.com` (explorador, publicador y moderador, este con el rol ya asignado) y 23 ofertas sintéticas, 20 aprobadas y 3 pendientes, en Concepción centro, el Barrio Universitario, Talcahuano centro y Las Higueras, con fechas relativas al momento de la carga. Se puede recargar, y aborta sin escribir nada si detecta los roles de Supabase. Las fotos de `db/seeds/fotos/` se copian aparte al directorio de fotos de la API. Los comandos y la contraseña de prueba están en `db/seeds/README.md`. Nunca se carga en Supabase ni en el CI. Se verificó el 09-12-2026 con PostgreSQL 18.7 y PostGIS 3.7.0 sin Docker; los comandos `docker compose` de ese README no se han ejecutado.

*E.5 Despliegue en los servicios gratuitos.* El orden y las opciones vienen de `contracts/entornos.md` y del registro de la 006:

+ *Base de datos.* Crear el proyecto de Supabase en la región `sa-east-1`. Aplicar a mano, en orden, cada archivo de `db/migrations/` en el editor SQL y anotarlo en el registro de `db/migrations/README.md`. Las migraciones activan la seguridad por filas en todas las tablas. La `0004` se aplica *antes* de desplegar una API que incluya la 008: sin ella, reportar y la revisión del moderador responden 503 (PR \#26).
+ *Fotos.* Crear un bucket de R2 con acceso público de lectura y un token de API limitado a ese bucket.
+ *API.* Proyecto de Vercel con directorio raíz `apps/api`, sin framework ni build, región `gru1` (declarada en `apps/api/vercel.json`), con acceso a las variables de sistema activado y los despliegues de _preview_ desactivados.
+ *PWA.* Proyecto de Vercel con directorio raíz `apps/web`, framework Vite, build `npm ci && npm run build` y salida `dist`, con los _preview_ desactivados.
+ *Respaldos.* Crear un segundo bucket de R2, privado y distinto del de fotos, y un token limitado a ese bucket. Se recomienda una regla de ciclo de vida de 7 días en el panel de Cloudflare (spec 009, quickstart §1).
+ Cargar las variables de la @tab-variables en Vercel y los secretos del workflow en GitHub (_Settings_, _Secrets and variables_, _Actions_), y publicar con un release `main → production` que integra el dueño de la cuenta de Vercel, después de aplicar en Supabase las migraciones pendientes (ADR-009; `db/migrations/README.md`). Los `schedule` del workflow de purga y respaldo solo corren desde `main` (spec 009, research D6).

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
    [`PURGA_TOKEN` (API)], [Sí], [Cadena aleatoria de 32 caracteres o más; el workflow la envía al llamar a `/purga`. Redesplegar la API después de cargarla (spec 009, quickstart §1)],
    [`CRON_SECRET` (API)], [Sí], [Otra cadena aleatoria, que Vercel envía en el cron diario a `/purga`. Sin ella el cron recibe 401 (spec 009, research D7)],
    [`VITE_API_URL` (PWA)], [No], [Dirección pública de la API. Se incrusta en el build: cambiarla exige volver a desplegar],
    [`PURGA_URL` (GitHub)], [No], [Dirección completa de `/purga` en la API publicada],
    [`PURGA_TOKEN` (GitHub)], [Sí], [El mismo valor cargado en Vercel],
    [`RESPALDO_DATABASE_URL` (GitHub)], [Sí], [Cadena del pooler de Supabase en modo sesión (puerto 5432 del pooler), porque los runners de GitHub no tienen IPv6],
    [`R2_RESPALDO_ENDPOINT`, `R2_RESPALDO_BUCKET` (GitHub)], [No], [Endpoint S3 de la cuenta y nombre del bucket privado de respaldos],
    [`R2_RESPALDO_ACCESS_KEY_ID`, `R2_RESPALDO_SECRET_ACCESS_KEY` (GitHub)], [Sí], [Token de R2 con lectura y escritura solo sobre el bucket de respaldos],
  )
] <tab-variables>

*E.6 Verificación del despliegue.* Seguir `specs/006-despliegue-ci/quickstart.md`: `/health` responde 200; la PWA carga por HTTPS; una oferta publicada guarda su foto en R2 y nace `pendiente`; la API rechaza orígenes que no están en `CORS_ORIGINS`. El registro del 17-11-2026 deja constancia de esas comprobaciones sobre las direcciones `radarofertas-web.vercel.app` y `radarofertas-api.vercel.app`. Para la purga y el respaldo se sigue `specs/009-purga-respaldo/quickstart.md` §4: correr el workflow a mano con respaldo, revisar que aparezca la copia en el bucket, listarla con `pg_restore --list`, restaurarla en una base nueva cronometrando el tiempo y, a las 24 h y a los 7 días, revisar el historial y contar las copias. Ninguno de esos pasos se ha hecho (T026). La PWA instalable (PR \#30) se comprueba con `curl -I` sobre `/sw.js` y `/manifest.webmanifest` en producción, y en un teléfono: tampoco se ha hecho.

*E.7 Limitaciones conocidas.* Con el repositorio privado, Vercel Hobby solo despliega los commits del dueño de la cuenta (plan de desarrollo §1.5). La protección de `main` no está configurada (`AGENTS.md`). La purga corre contra producción desde el release \#35; el respaldo no, porque faltan el bucket privado de R2 y sus secretos, y desde el PR \#37 el workflow lo omite con un aviso (spec 009, quickstart §6; T025). GitHub envía el correo de falla a quien modificó por última vez el `cron` (research D8). La `0004` está aplicada en Supabase desde el 09-12-2026 (`db/migrations/README.md`). La prueba del manual por alguien que no haya instalado el sistema: #pend(body: [Por confirmar (equipo)]).

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo F · Manual de usuario] <anexo-usuario>

#guia(
  exige: [Uso por perfil: explorar sin cuenta, crear cuenta y publicar, confirmar o reportar, y moderar la cola. Con capturas del sistema final.],
  fuentes: [PRD §2.2 (perfiles), §5 (RF); `docs/mockups/` solo como referencia: las capturas deben ser del sistema real.],
)

El manual describe el sistema construido en `main`, por perfil (PRD §2.2). Los nombres de botones y pantallas son los de la PWA. Reportar, el límite de publicaciones, las advertencias y la revisión de las ofertas ocultas (spec 008) están en producción desde el release \#35 (09-12-2026), pero el recorrido manual en un navegador no se ha hecho (spec 008, T018). «Sigue disponible» (spec 010) está en producción desde el segundo release (PR \#45, 09-12-2026). El manual se escribió antes del rediseño de ADR-010 (PR \#42), que cambió el aspecto, llevó Publicar a tres pasos (foto, ubicación y detalles) y cambió algunos rótulos: revisarlo contra la PWA de `main`: #pend(body: [Por confirmar (equipo)]). Las capturas de E2 y `docs/mockups/` ya no reflejan el aspecto actual. Las del rediseño, 30 pantallas a 375 px tomadas en local, están en `docs/capturas/2026-12-09-rebranding/`. Capturas en un teléfono, tomadas de producción: #pend(body: [Por confirmar (equipo)])

*F.1 Explorar sin cuenta.* Al abrir la PWA se ve el mapa con las ofertas aprobadas y vigentes cerca de la posición del teléfono, agrupadas cuando están juntas (RF-4). Si el navegador pide permiso de ubicación y se niega, el mapa se puede recorrer a mano. La pestaña «Lista» muestra las mismas ofertas ordenadas de la más cercana a la más lejana, con su distancia (RF-5). El radio de búsqueda es de 5 km. Al tocar un pin o una fila de la lista se abre la ficha de la oferta, con su foto, su descripción, cuándo se publicó y cuánto le queda; «Ir al local» abre la aplicación de navegación del teléfono con el destino (RF-7). La posición de quien consulta no se guarda. Las ofertas nuevas aparecen al volver a la aplicación o con «Recargar» (ADR-006).

*F.2 Crear una cuenta e ingresar.* «Crear cuenta» pide solo un correo, una contraseña de 8 a 128 caracteres y la aceptación de los términos y de la política de privacidad (RF-14). «Ingresar» abre una sesión que dura 7 días (P-10).

*F.3 Publicar una rebaja.* Con la sesión abierta, «Publicar» guía en tres pasos (RF-1 a RF-3):
+ _Foto_: «Tomar foto» abre la cámara; si no está disponible, el teléfono ofrece la galería. La foto se reduce y se limpia de metadatos en el propio teléfono antes de enviarse. No se deben fotografiar rostros ni patentes.
+ _Ubicación_: el pin se ubica con el GPS; si la precisión es mala o el GPS no responde, se arrastra el pin hasta el local y se confirma con «Confirmar ubicación». El local debe estar dentro del Gran Concepción.
+ _Datos_: categoría y una descripción o precio de hasta 140 caracteres. «Publicar», en el tercer paso, envía la oferta, que queda «en revisión» hasta que un moderador la apruebe. Cada oferta dura 24 h desde su publicación.
Se pueden publicar hasta 3 ofertas en 10 minutos; la cuarta recibe el aviso «Llegaste al límite de 3 publicaciones en 10 minutos. Podrás publicar de nuevo en …», con los minutos que faltan (RF-11; `app/control_cuenta.py`).

*F.4 Reportar una oferta.* En la ficha, «Reportar esta oferta» pregunta «¿Qué pasa con esta oferta?» con cuatro motivos: «Agotada», «Precio falso», «Spam» y «Contenido inapropiado». «Enviar reporte» lo registra y muestra «Gracias. Tu reporte quedó registrado.». Sin sesión, la ficha pide ingresar. No se puede reportar una oferta propia ni reportar dos veces la misma. Con tres reportes de cuentas distintas la oferta se oculta, y un reporte por contenido inapropiado la oculta de inmediato hasta que un moderador decida (RF-9; RB-5, P-34). Con la sesión abierta, «Sigue disponible» en la ficha suma una confirmación y muestra cuántas personas dicen que sigue disponible; cada cuenta confirma una vez y no puede confirmar su propia oferta. La ficha sigue advirtiendo que la disponibilidad no está garantizada (RF-8; spec 010, research D3 a D5). Está en `main` desde el 09-12-2026, pero no en la versión publicada.

*F.5 Advertencias y suspensión.* Cada oferta propia ocultada por tres reportes suma una advertencia, salvo que todos digan «Agotada» (RB-7). Con dos advertencias en las últimas 24 h, «Publicar» avisa: «Tienes 2 advertencias en las últimas 24 horas porque la comunidad reportó ofertas tuyas. Con una más, no podrás publicar durante 7 días.». La tercera suspende la cuenta 7 días, y la suspensión se levanta sola. Mientras dura, «Publicar» muestra «Tu cuenta no puede publicar ofertas hasta el …», con la fecha de término. Una cuenta suspendida puede seguir explorando y reportando (RF-13; P-12, P-13; spec 008, research D2).

*F.6 Moderar.* El rol de moderador lo asigna el equipo directamente en la base (Anexo E.4). La pestaña «Moderación» muestra las ofertas pendientes, de la más antigua a la más nueva, con su foto. Para cada una, «Aprobar» la publica en el mapa y la lista, y «Rechazar» la descarta sin aviso a quien la publicó; el rechazo no suma advertencias (P-33). Se rechaza si la foto muestra rostros o patentes, o si no corresponde a una rebaja. Si otro moderador ya la revisó, la PWA lo avisa y la oferta sale de la cola (RF-15, spec 004). Al final de la cola, la sección «Ocultas por contenido inapropiado», que solo aparece si hay algo que revisar, lista las ofertas que alguien reportó con ese motivo, con su foto y los reportes por motivo. «Suspender a quien publicó» confirma el reporte y suspende la cuenta 7 días; «Restaurar» lo desestima, la cuenta sigue habilitada y la oferta vuelve al mapa, salvo que tenga tres reportes que cuentan. Sin decisión, la oferta sigue oculta y la cuenta, habilitada (P-34; spec 008, research D5). «Recargar» actualiza la cola y esta sección.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo G · Contrato de la API] <anexo-api>

#guia(
  exige: [Si se declara OpenAPI como estándar técnico (@restricciones), adjuntar el contrato o su resumen por ruta.],
  fuentes: [FastAPI genera el contrato en `/openapi.json`; rutas en `apps/api/app/routers/`.],
)

FastAPI genera el contrato OpenAPI completo a partir del código y lo publica en `/openapi.json`, con su documentación navegable en `/docs`. La @tab-anexo-api lo resume por ruta, según `apps/api/app/main.py` y `apps/api/app/routers/`. Las rutas con sesión esperan el token en la cabecera `Authorization`; las de moderación exigen además el rol de moderador y una cuenta activa. `/purga` no usa la sesión de las cuentas: es una llamada de máquina a máquina con un token propio. Los mensajes de error van en español de Chile (PRD §13.3, decisión D11 de la 003).

#tabla([Rutas de la API en `main`])[
  #data-table(
    columns: (30%, 13%, 33%, 24%),
    header: ([Ruta], [Acceso], [Qué hace], [Respuestas de error]),
    [`GET /health`], [Público], [Estado del servicio, sin consultar la base (RNF-D-1)], [—],
    [`POST /auth/registro`], [Público], [Crea la cuenta (correo, contraseña y aceptación de términos) y abre una sesión (RF-14)], [409 si el correo ya existe; 422 si los datos no son válidos],
    [`POST /auth/sesion`], [Público], [Abre una sesión con correo y contraseña], [401 si no coinciden],
    [`GET /auth/yo`], [Sesión], [Cuenta propia: `id`, `email`, `rol`, `estado` (`activo` o `suspendido`), `advertencias` en las últimas 24 h y `suspendida_hasta` (RF-13, P-33). La respuesta de `/auth/registro` y `/auth/sesion` incluye la misma cuenta], [401],
    [`GET /ofertas/categorias`], [Público], [Catálogo provisional de 7 categorías (P-25)], [—],
    [`POST /ofertas`], [Sesión y cuenta activa], [Publica una oferta con su foto (`multipart/form-data`); nace `pendiente` (RF-3)], [401; 403 si la cuenta está suspendida; 409; 413 si la foto supera 500 KB; 415 si no es WebP ni JPEG; 422 fuera del área de servicio; 429 con `Retry-After` tras 3 publicaciones en 10 min (RF-11); 503],
    [`POST /ofertas/cercanas`], [Público], [Ofertas aprobadas y vigentes en el radio, en GeoJSON, de la más cercana a la más lejana; la posición viaja en el cuerpo (P-37)], [503],
    [`GET /ofertas/{id}`], [Público], [Detalle de una oferta aprobada y vigente (RF-7)], [404 si no existe, no está aprobada o venció; 503],
    [`GET /ofertas/fotos/{clave}`], [Público], [Sirve la foto solo con almacenamiento local (desarrollo y CI); en producción las fotos salen de R2], [404],
    [`GET /moderacion/cola`], [Moderador], [Ofertas pendientes y vigentes, de la más antigua a la más nueva (RF-15)], [401; 403; 503],
    [`POST /moderacion/ofertas/{id}/aprobar`], [Moderador], [Pasa la oferta a `aprobada`], [401; 403; 404; 409 si otro moderador ya la revisó o venció; 503],
    [`POST /moderacion/ofertas/{id}/rechazar`], [Moderador], [Pasa la oferta a `rechazada`, sin motivo ni aviso], [Las mismas de aprobar],
    [`POST /ofertas/{id}/reportes`], [Sesión], [Reporta una oferta aprobada y vigente con uno de cuatro motivos; responde 201 e indica si la oferta quedó `oculta`. No exige cuenta activa (RF-9; spec 008, research D2)], [401; 403 si la oferta es propia; 404 si no existe, no está aprobada o venció; 409 si la cuenta ya la reportó; 503],
    [`GET /moderacion/revisiones`], [Moderador], [Ofertas ocultas por contenido inapropiado que esperan decisión, con los reportes por motivo (P-34)], [401; 403; 503],
    [`POST /moderacion/revisiones/{id}/suspender`], [Moderador], [Confirma el reporte: suspende 7 días a quien publicó y devuelve `suspendida_hasta`], [401; 403; 404 si no hay revisión pendiente; 503],
    [`POST /moderacion/revisiones/{id}/restaurar`], [Moderador], [Desestima el reporte inapropiado: la cuenta sigue habilitada y la oferta vuelve a `aprobada`, salvo que tenga tres reportes que cuentan], [Las mismas de suspender],
    [`POST /purga` y `GET /purga`], [Token `PURGA_TOKEN` o `CRON_SECRET`], [Purga las ofertas vencidas o con 24 h, sus fotos, los eventos de más de 90 días y las fotos huérfanas; responde solo conteos y `alerta`. `POST` lo usa el workflow y `GET`, el cron de Vercel (RF-10; spec 009, research D1 y D7)], [401 si el token no es válido; 503 si no hay ningún token configurado],
    [`GET /ofertas/{id}/confirmaciones`], [Público], [Contador de confirmaciones de una oferta aprobada y vigente y, con sesión, si esa cuenta ya confirmó (RF-8; spec 010, research D2)], [404 si no existe, no está aprobada o venció; 503],
    [`POST /ofertas/{id}/confirmaciones`], [Sesión], [Confirma que la oferta sigue disponible y devuelve el contador. No exige cuenta activa (spec 010, research D3 y D4)], [401; 403 si la oferta es propia; 404; 409 si la cuenta ya la confirmó; 503],
    [`DELETE /auth/cuenta`], [Sesión], [Baja voluntaria con la contraseña en el cuerpo: borra la cuenta, sus ofertas con sus fotos, sus reportes, sus confirmaciones y sus eventos; responde 204. Acepta cuentas suspendidas y moderadoras (spec 011, research D1 a D3)], [401 sin sesión o con la contraseña errada (sin borrar nada); 422 sin contraseña; 503],
    [`GET /cuenta/ofertas`], [Sesión], [Ofertas propias creadas hace menos de 25 h, en cualquier estado, con `en_revision` y `vigente`, de la más reciente a la más antigua, hasta 100. Sin datos de otras cuentas ni motivo de rechazo (spec 012, research D2 a D5)], [401; 503],
  )
] <tab-anexo-api>

Las rutas de reportes, revisiones y purga llegaron a `main` el 09-12-2026 (PR \#26 y \#28; `apps/api/app/routers/reportes.py` y `purga.py`) y se publicaron con el release \#35 ese mismo día, con la `0004` aplicada antes en Supabase. Las de confirmaciones, baja de cuenta y Mis publicaciones llegaron a `main` el 09-12-2026 (PR \#38 a \#40; `confirmaciones.py`, `cuenta.py` y `mis_ofertas.py`), sin migración, y no están en la API publicada.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo H · Bitácora semanal del equipo y actas de reunión] <anexo-bitacora>

#guia(
  exige: [Registro de acuerdos, responsables, plazos y estado (enunciado §8.2). Además, las actas: cada integrante condujo al menos dos reuniones.],
  fuentes: [SRS, Anexo C (bitácora hasta E1); actas posteriores.],
)

La bitácora de E1 tiene tres reuniones con quién las condujo (SRS Anexo C). Después de E1 los acuerdos quedaron registrados en el PRD, los ADR, el plan de desarrollo y las especificaciones, pero no como actas de reunión. La tabla reúne los acuerdos con fecha que esos documentos registran. Las actas posteriores a E1, quién condujo cada reunión y si cada integrante condujo al menos dos: #pend(body: [Por confirmar (equipo)]).

#tabla([Bitácora semanal del equipo])[
  #data-table(
    columns: (12%, 46%, 16%, 12%, 14%),
    header: ([Fecha], [Acuerdo], [Responsable], [Plazo], [Estado]),
    [02-10-2026], [Restricciones del proyecto, diseño de la encuesta y secciones iniciales de E1. Condujo A. Bustos (SRS Anexo C)], [A. Ibacache], [04-10-2026], [Hecho],
    [04-10-2026], [Revisión del diagrama C4, matriz MoSCoW y primeros RF y RNF. Condujo C. Figueroa (SRS Anexo C)], [C. Figueroa], [06-10-2026], [Hecho],
    [08-10-2026], [Consolidación de E1, presupuesto, Gantt y formato. Condujo M. Figueroa (SRS Anexo C)], [D. Soto], [08-10-2026], [Hecho],
    [18-10-2026], [Supabase reemplaza a Neon (ADR-001)], [A. Bustos], [—], [Hecho],
    [19-10-2026], [Costo minimizado, explorar sin cuenta, hosting gratuito de ALT-3 y ALT-4 y foto de 500 KB (ADR-002 a ADR-005)], [A. Bustos], [—], [Hecho],
    [12-11-2026], [Línea de corte para E3: flujo principal desplegado; RF-7, RF-9, RF-10, RF-11 y RF-13 después de E3 (PRD §14.2)], [Equipo], [17-11-2026], [Hecho el tramo de E3. Lo posterior no estaba ejecutado al 07-12-2026; se integró a `main` y se desplegó el 09-12-2026 (PR \#26, \#28 y \#35)],
    [12-11-2026], [Asignación de las especificaciones 001 a 006 (PRD §14.3)], [Un dueño por especificación], [E3], [Hecho: las seis en `main` el 16-11-2026],
    [12-11-2026], [Decisiones P-1, P-2, P-8, P-9, P-10, P-24, P-33, P-36 y P-40 (PRD §13.3)], [D. Soto], [—], [Hecho],
    [12-11-2026], [Datos de prueba en `db/seeds/` (PRD §14.3)], [A. Ibacache], [Lo antes posible], [Hecho el 09-12-2026 solo para la base local (PR \#31); sin usar en mediciones ni con usuarios],
    [12-11-2026], [Plan de pruebas y medición de los RNF críticos (PRD §14.3)], [A. Ibacache], [E3], [#pend(body: [Por confirmar (medición)])],
    [12-11-2026], [Validación con usuarios: protocolo y SUS (PRD §14.3)], [A. Ibacache, con D. Soto], [Antes de E3 o con fecha], [No ejecutada],
    [12-11-2026], [Turnos de moderación, mitigación de R-15 (PRD §14.3)], [D. Soto], [E3], [Pendiente (P-1)],
    [12-11-2026], [Texto de los términos y de la política de privacidad (PRD §14.3)], [Por asignar], [01-12-2026], [Pendiente],
    [15-11-2026], [ADR-006 y ADR-007; P-15, P-20 y P-38 (PRD §13.3)], [A. Bustos], [—], [Hecho],
    [15-11-2026], [El repositorio queda privado (P-21)], [Equipo], [—], [Hecho],
    [17-11-2026], [Proyectos de Vercel y despliegue (spec 006, T007, T008, T010)], [J. San Martín], [14-11-2026], [Hecho con 3 días de atraso],
    [19-11-2026], [Compromisos de E3: RF-7, RF-9, RF-10, RF-11 y RF-13 y cobertura ≥ 75 % hasta el 30-11; mediciones desde el 01-12; política de privacidad antes del 01-12 (E3, lámina 11)], [Equipo], [30-11-2026], [Con atraso: RF-7 en `main` el 09-12-2026; RF-9, RF-10, RF-11 y RF-13 en `main` el 09-12-2026 y desplegados ese día (PR \#26, \#28 y \#35). Cobertura de la API de 96 % en el CI (corrida 48233026954). Mediciones parciales el 09-12-2026. Política de privacidad sin integrar (PR \#25)],
    [02-12-2026], [ADR-008 aceptada; no cuenta como iteración (ADR-008)], [Equipo], [—], [Hecho],
    [07-12-2026], [Ventana de RF-11 y decisiones P-3, P-4, P-12, P-13, P-14, P-33 y P-34; especificaciones de backlog 007 a 010 (PRD §13.4, §13.5, §14.4)], [D. Soto], [—], [Hecho],
    [09-12-2026], [RF-7 integrado a `main` (PRD §14.4)], [D. Soto], [—], [Hecho; falta la prueba en teléfonos],
    [09-12-2026], [Especificación 008: reportes, límite de publicaciones y advertencias (RF-9, RF-11, RF-13; PR \#26)], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [En producción desde el release \#35; falta el recorrido manual (T018)],
    [09-12-2026], [Especificación 009: purga cada 30 min y respaldo horario (RF-10, RNF-D-2; PR \#28)], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [La purga, en producción desde el release \#35; el respaldo, sin bucket ni secretos (T025); falta la validación en producción (T026)],
    [09-12-2026], [PWA instalable (PR \#30) y datos sintéticos de demostración para la base local (PR \#31)], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [La PWA instalable, desplegada con el release \#35 y sin probar en teléfonos; los datos, solo en local],
    [09-12-2026], [Primer release `main → production` (PR \#35, ADR-009), con la `0004` aplicada antes en Supabase, y primera purga en producción a mano (ejecución 48236956631: 7 ofertas y 7 fotos borradas)], [Integró el dueño de la cuenta de Vercel], [—], [Hecho (spec 006, quickstart, registro; spec 009, quickstart §6; `db/migrations/README.md`). Falta el bucket del respaldo],
    [09-12-2026], [Especificación 010, solo RF-8: confirmación «Sigue disponible» (PR \#38). RF-6 y RF-12 pasan al rediseño de ADR-010], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [Desplegada con el PR \#45; falta marcar el recorrido (T008)],
    [09-12-2026], [Especificación 011: baja voluntaria de cuenta (PR \#39); la pantalla pasa al rediseño de ADR-010], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [Desplegada con el PR \#45, con la pantalla del PR \#42; falta decidir P-44 a P-46 (PRD §13.2)],
    [09-12-2026], [P-33 reabierta en lo de la vista propia; especificación 012: API de «Mis publicaciones» (PR \#40) (PRD §13.5, C-22)], [Cuenta de git `TheAmazingLife`; integró la cuenta de J. San Martín], [—], [Desplegada con el PR \#45, con la pantalla del PR \#42],
    [09-12-2026], [Rediseño de la PWA e identidad visual nueva (ADR-010, en «Propuesta»; PR \#42, merge `4409c82`): RF-6, RF-12, `/cuenta`, `/mis-publicaciones` y «Sigue disponible» rediseñado], [Cuenta de git `TheAmazingLife`, que también integró], [—], [Desplegado con el PR \#45; falta probar el hook `useOfertasCercanas` y que el equipo decida ADR-010 (PRD C-23)],
    [09-12-2026], [Segundo release `main → production` (PR \#45, merge `a67df86`), con los PR \#37 a \#44 y sin migraciones. Vercel limitó los despliegues automáticos por su cupo diario; se relanzaron a mano con su API], [Merge: cuenta `TheAmazingLife`. Relanzamiento y prueba de humo: agente, a pedido del equipo], [—], [Hecho; la API respondía con el código nuevo a las 20:52:20 UTC (spec 006, quickstart, registro). Falta el recorrido con sesión],
  )
] <tab-bitacora>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo I · Declaración de uso de IA generativa] <anexo-ia>

#guia(
  exige: [Qué herramientas se emplearon, en qué componentes y con qué propósito (enunciado §9.1). El equipo responde íntegramente por el contenido entregado. Cada integrante agrega sus filas.],
  fuentes: [Formato de la declaración del informe E2.],
)

El uso de IA generativa está permitido y es de declaración obligatoria (enunciado §9.1). La tabla declara el uso que consta en el repositorio: la configuración de los asistentes (`.claude/skills/`, `.opencode/commands/` y `.specify/`), los commits que declaran co-autoría de un modelo y los registros que nombran a un agente. El equipo responde íntegramente por el contenido entregado, incluido el generado con estas herramientas. Lo que hizo cada integrante con IA fuera de lo registrado: #pend(body: [Por confirmar (equipo): cada integrante agrega sus filas]).

#tabla([Declaración de uso de IA generativa])[
  #data-table(
    columns: (20%, 28%, 52%),
    header: ([Herramienta], [Componente o sección], [Propósito y control humano]),
    [Claude (Anthropic), mediante Claude Code], [SRS de E1: resumen ejecutivo, detalle de RF, justificación de RNF, protección de datos, alternativas, anexos B, D y H, y diagrama C4], [Revisión contra la rúbrica y el enunciado, búsqueda de fuentes públicas y propuesta de redacción; el equipo verificaría las fuentes contra el original. Declarado en el SRS, Anexo E],
    [Claude (Anthropic), mediante Claude Code (modelos Claude Fable 5.2 y Claude Opus 5.5)], [Código de la API y de la PWA, pruebas, CI, especificaciones de Spec Kit, PRD, ADR y documentación del repositorio], [Generación y refactorización de código, generación de pruebas y redacción de documentación. 73 commits del historial, entre el 12-11-2026 y el 02-12-2026, declaran co-autoría de Claude: 47 de la cuenta de git «Daniel» y 26 de la cuenta «Ado-do» (`git log --all`, línea `Co-Authored-By`). Los cambios se integraron por pull request con la CI. Qué integrante corresponde a cada cuenta y qué revisó cada uno: #pend(body: [Por confirmar (equipo)])],
    [Spec Kit con las integraciones de Claude Code y OpenCode], [Especificaciones 001 a 010: `spec.md`, `plan.md`, `research.md`, `tasks.md` y `quickstart.md`], [Spec Kit (`.specify/`) es un conjunto de plantillas y comandos que un asistente de IA ejecuta para especificar, planificar, generar tareas e implementar (`AGENTS.md`, «Spec Kit»). Con qué modelo se usó OpenCode y qué especificaciones se generaron con cada integración: #pend(body: [Por confirmar (equipo)])],
    [Claude Code, como agente a pedido del equipo], [Verificación del despliegue del 17-11-2026 (spec 006, quickstart, registro)], [Consultas de lectura y `curl` contra la API publicada, revisión de la foto publicada, de CORS y de secretos en el historial. El registro identifica al agente como autor de esas filas],
    [Claude (Anthropic), mediante un _artifact_ de tipo Slides de claude.ai], [Presentación de E3 (`docs/e3/`)], [Edición de la fuente de las 12 láminas (`docs/e3/README.md`). Alcance del uso y revisión: #pend(body: [Por confirmar (equipo)])],
    [Sin declarar en los commits], [Especificaciones 008 y 009, PWA instalable y datos de demostración (PR \#26, \#28, \#30 y \#31, integrados el 09-12-2026)], [Ninguno de los 34 commits de esos cambios (`121323b` a `9ebffae`, todos de la cuenta de git `TheAmazingLife`) declara co-autoría de un modelo. La rama del PR \#26 se llama `claude/008-reportes-control-cuenta-659356`, con el prefijo de las ramas que crea Claude Code, y las especificaciones se generaron con el flujo de Spec Kit. Si se implementaron con asistencia de IA, con qué herramienta y quién revisó el código: #pend(body: [Por confirmar (equipo)])],
    [Herramienta de generación de imágenes con IA], [Siete fotos de los datos de demostración (`db/seeds/fotos/`, PR \#31)], [Imágenes generadas con IA, una por categoría, sin personas, marcas ni texto, y sin metadatos EXIF; no son fotos de locales reales (`db/seeds/README.md`). Se usan solo en la base local. Qué herramienta se usó: #pend(body: [Por confirmar (equipo)])],
    [Google Stitch], [Mockups de cuatro vistas de la PWA (`docs/mockups/`)], [Generar el aspecto de las vistas de mapa, lista, ficha y publicar; del resultado se tomó solo el aspecto, no las funciones (ADR-008)],
    [Claude (Anthropic), mediante Claude Code], [Estructura base del informe (02-12-2026)], [Ordenar los capítulos según el enunciado §6 y la rúbrica R4; redactar las guías de cada sección (criterio, exigencia y documentos fuente); armar las tablas vacías, la tabla de correspondencia ABET (con citas textuales obtenidas de abet.org) y el índice de ADR (fechas y estados copiados de `docs/adr/`); pasar REF-1 a REF-11 del SRS a `refs.yml`. No generó datos ni resultados. Aprobación de la estructura: #pend(body: [Por confirmar]). El pull request \#20 que la incorporó a `main` lo integró la cuenta de J. San Martín (commit `25835fd`)],
    [Claude (Anthropic), mediante Claude Code], [Redacción del informe E4 (09-12-2026), incluidos este capítulo de conclusiones y los anexos], [Redactar cada sección a partir de los documentos del repositorio (PRD, ADR, especificaciones, E2 y E3), citando la fuente de cada dato y marcando como «Por confirmar» lo que no tiene evidencia. No generó mediciones, resultados de validación ni reflexiones del equipo. Revisión humana de todo el texto antes de la entrega: #pend(body: [Por confirmar (equipo)])],
  )
] <tab-ia>
