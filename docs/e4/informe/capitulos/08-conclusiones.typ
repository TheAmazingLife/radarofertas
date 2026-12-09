#import "../e4.typ": *

= Conclusiones y aprendizaje <conclusiones>

#guia(criterio: [C11 · 5 % (KPI 7.1, 7.2). En desarrollo si las conclusiones son triviales («aprendimos a trabajar en equipo») o si son un resumen del informe sin evaluación.])

El proyecto entrega una PWA desplegada en la que el flujo principal funciona de extremo a extremo: una persona con cuenta fotografía una rebaja, ubica el local y publica; un moderador la aprueba y la oferta aparece en el mapa y en la lista por cercanía de cualquier visitante, con o sin cuenta. El MVP comprometido en E1 tenía 12 RF Must. Al 07-12-2026 había 8 en `main` (RF-1, RF-2, RF-3, RF-4, RF-5, RF-7, RF-14 y RF-15; PRD §14.4). Los otros cuatro se integraron el 09-12-2026, un día antes de la entrega: RF-9, RF-11 y RF-13 con la especificación 008 (PR \#26), y RF-10 con la 009, junto con el respaldo (PR \#28). En `main` están los 12, construidos y probados en el CI (235 pruebas de la API aprobadas y cobertura de 96 % en la corrida 48233026954). Los 12 llegaron a producción el mismo 09-12-2026 con el primer release (PR \#35; spec 006, quickstart, registro), con la `0004` aplicada antes en Supabase; el respaldo horario no corre allí porque falta su bucket en R2. La validación con usuarios no se ejecutó. Los datos sintéticos de demostración existen desde el 09-12-2026, solo para la base local (PR \#31), y no se usaron para medir ni para validar. Por eso las conclusiones de este capítulo separan lo que está construido, desplegado y verificado de lo que está construido sin evidencia, y de lo que no está construido. Los _Should_ y las specs 011 y 012 se publicaron también el 09-12-2026, con el segundo release (PR \#45, 09-12-2026).

== Cumplimiento de los objetivos <cumplimiento>

#guia(
  criterio: [C11: «evalúa el cumplimiento de los objetivos con evidencia».],
  exige: [Cumplimiento de objetivos con evidencia (enunciado §6, E4). Un veredicto por cada objetivo de @objetivos.],
  fuentes: [@objetivos; @tab-medicion-rnf; @validacion; @tab-trazabilidad.],
)

La @tab-cumplimiento evalúa el objetivo general y los cinco objetivos específicos de @objetivos, que son los del PRD §3.1 (SRS §1.2, actualizados). Se usan cuatro veredictos: _cumplido_ (construido y con evidencia registrada), _cumplido sin verificar_ (construido, pero la medición o la validación que lo demuestra no se hizo), _parcial_ (una parte del objetivo no está construida) y _no cumplido_.

#tabla([Cumplimiento de los objetivos])[
  #data-table(
    columns: (24%, 52%, 24%),
    header: ([Objetivo], [Evidencia], [Veredicto]),
    [Objetivo general: MVP desplegado con todos los RF Must, validado con 3 a 5 usuarios antes de E3 (PRD §4.1)], [12 de 12 RF Must en `main` desde el 09-12-2026, probados en el CI (PR \#26 y \#28; C-17). La PWA y la API responden en Vercel desde el 17-11-2026, y los 12 RF Must están en producción desde el primer release del 09-12-2026 (PR \#35; spec 006, quickstart, registro). E3 mostró 7 de 12 (E3, lámina «Estado de la construcción»). La validación con usuarios no se ejecutó (PRD §14.4)], [Parcial: construido y desplegado, pero no validado. El plazo de E3 no se cumplió],
    [O1. Publicar una oferta física con foto y ubicación en menos de 30 s, con cuenta], [RF-1, RF-2, RF-3 y RF-14 construidos (specs 001 a 003). La foto sale del cliente bajo 500 KB y sin GPS: máximo 354 KB en la PoC con seis teléfonos y 0 fotos con GPS (E3, lámina 8; ADR-005); una foto publicada en producción no traía GPS (spec 006, quickstart, 17-11-2026). El tiempo para publicar (mediana ≤ 30 s, PRD §3.2) no se midió: dependía de la validación de uso], [Cumplido sin verificar: falta la medición de los 30 s],
    [O2. Mapa con agrupación y lista ordenada por distancia, visibles sin cuenta (ADR-003)], [RF-4 y RF-5 construidos (spec 005); el mapa, la lista y la ficha no piden sesión (@tab-anexo-api). CI-1: la distancia de Haversine del cliente difiere a lo más 0,20 % de `ST_Distance` en tres distancias de referencia, con meta ≤ 0,5 % (E3, lámina 6). La latencia del mapa (p95 ≤ 400 ms, RNF-R-1) no se midió en E3: #pend(body: [Por confirmar (medición)])], [Cumplido en lo funcional; rendimiento sin verificar],
    [O3. Ciclo de vida de 24 h por oferta con purga automática], [Las consultas públicas excluyen lo vencido a las 24 h (RB-1), también en producción. En `main`, la purga cada 30 min borra toda oferta vencida o con 24 h desde su creación, en cualquier estado, con su foto, reportes y confirmaciones, y los eventos de más de 90 días (spec 009, PR \#28). Sus pruebas pasan en el CI, con cobertura de 98 % en `app/purga.py` y 100 % en `app/routers/purga.py`, y el respaldo se restauró en una base nueva en el CI. Corre en producción desde el release \#35: la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos (spec 009, quickstart §6); la primera programada: #pend(body: [Por confirmar]). El respaldo no corre en producción: falta su bucket en R2 (C-15). Aun en marcha, un `schedule` atrasado de GitHub puede llevar el peor caso a unas 48 h (research D6)], [Cumplido en producción desde el 09-12-2026, a falta de observar la purga programada],
    [O4. Moderación en dos capas: aprobación previa y ocultamiento por 3 reportes], [Primera capa construida y desplegada: la oferta nace `pendiente` y solo la aprobada llega al mapa (RF-15, spec 004). Segunda capa en `main` (spec 008, PR \#26): tres reportes de cuentas distintas ocultan la oferta; un reporte por contenido inapropiado la oculta de inmediato y deja la decisión al moderador; límite de 3 publicaciones en 10 min (TC-08: de 20 publicaciones concurrentes, 3 aceptadas y 17 con 429) y advertencias con suspensión de 7 días, con 50 pruebas nuevas de la API (@tab-inventario-pruebas). Está desplegada desde el release \#35, con la `0004` aplicada en Supabase, pero el recorrido manual en un navegador no se hizo (spec 008, T018). Los turnos de moderación, mitigación de R-15, siguen sin calendario (PRD §13.3, P-1)], [Parcial: segunda capa construida, probada en el CI y desplegada; sin recorrido manual],
    [O5. Autenticación con minimización de datos (Ley 21.719)], [RF-14 construido: de una cuenta solo se guardan el correo y el hash Argon2id (`apps/api/app/routers/auth.py`; PRD §13.3). CI-2: 15 de 15 pruebas de hash y de tokens aprobadas (E3, lámina 6). La 008 no agrega datos personales: la suspensión es un evento en `evento_emisor`, sin tablas nuevas (PR \#26). La política de privacidad sigue sin texto definitivo en `main` («Texto por redactar», `apps/web/src/paginas/Privacidad.tsx`; el borrador del PR \#25 no está integrado) y la ley rige desde el 01-12-2026 (PRD §14.4)], [Cumplido en lo técnico; incumplido en la política de privacidad],
  )
] <tab-cumplimiento>

El balance es que el diseño se sostuvo: ninguna de las decisiones de arquitectura de E2 tuvo que revertirse al construir, y las restricciones de costo (US\$ 0), de minimización de datos y de limpieza de EXIF en el cliente se cumplen en lo construido. Lo que no se cumplió es el calendario: el alcance se recortó dos veces (línea de corte de E3, PRD §14.2, y especificaciones pendientes al 07-12-2026, §14.4). Lo pendiente se construyó en los dos últimos días, pero no alcanzó a desplegarse, y entre ello está una restricción que la constitución declara no negociable (purga en 25 h o menos, principio IV), que sigue incumplida en producción. Los objetivos con componente de uso (O1 y la validación del objetivo general) no tienen evidencia: no se puede afirmar que el sistema cumpla la meta de 30 s ni la de satisfacción SUS ≥ 75 (PRD §3.2).

== Análisis crítico del proceso de ingeniería <proceso>

#guia(
  criterio: [C11: «analiza críticamente qué funcionó y qué no en el proceso de ingeniería».],
  exige: [Análisis crítico del proceso (enunciado §6, E4): del diseño y de la toma de decisiones, no solo del trabajo en equipo.],
  fuentes: [PRD §14.1 (situación al 12-11-2026), §14.2 (línea de corte de E3); bitácora (Anexo H); observaciones recibidas (PRD §16).],
)

=== Lo que funcionó

*Las decisiones que se apoyaron en una medición resistieron.* Las dos iteraciones que se presentaron en E3 nacieron de un dato y se volvieron a medir después del cambio: Neon a Supabase (ADR-001), por una estimación de unas 111 CU-h/mes frente a 100 gratuitas, verificada con un egress de 0,64 GB/mes y un arranque en frío p95 de 2,36 s; y el límite de la foto (ADR-005), porque Safari no genera WebP y un iPhone 13 Pro produjo 611 KB, corregido a 298 KB (E3, lámina 3; `docs/poc/resultados.md`). Ninguna de las dos se revirtió durante la construcción.

*La bitácora de ADR permitió cambiar decisiones sin perder su historia.* Cuando la auditoría del PRD del 12-11-2026 encontró que dos mitigaciones contradecían requisitos (la caché de borde frente a los 5 s de RF-3, P-36; el respaldo completo frente a la purga en 25 h, P-38), se registraron como ADR nuevos (ADR-006 y ADR-007) que reemplazan una parte de los anteriores sin editarlos (Anexo B). Las contradicciones se detectaron en el papel y no en producción.

*El PRD como fuente única y las especificaciones con contratos permitieron trabajar en paralelo.* Entre el 12 y el 16-11-2026 las seis especificaciones de la línea de corte llegaron a `main` (plan de desarrollo §1.1), cada una con dueño, archivos propios y contrato con las demás (§4 y §5). La CI con lint, tipos, pruebas y build corrió desde el primer pull request de código (`.github/workflows/ci.yml`).

*La regla de no marcar como hecho lo que no tiene evidencia se respetó.* Las tareas de validación y medición sin ejecutar siguen abiertas en cada `tasks.md` (`specs/README.md`, «Estado al 07-12-2026»), y este informe declara lo que falta en vez de presentarlo como resultado.

*La revisión independiente de los pull requests encontró lo que las pruebas no mostraban.* En el PR \#26, la revisión encontró un interbloqueo real entre reportes concurrentes de ofertas del mismo autor, que hacía fallar el CI en 2 de 4 corridas; se corrigió con un solo `UPDATE … RETURNING` y una prueba de regresión con 5 ofertas en paralelo (spec 008, research D3). En el PR \#28, notó que la alerta de la purga a 60 min llegaba cuando una oferta ya tenía 25 h, y el umbral bajó a 40 min (spec 009, research D8). En ambos casos el defecto se corrigió antes de integrar.

=== Lo que no funcionó

*La construcción empezó tarde y eso se arrastró hasta el cierre.* Al 12-11-2026, cinco días antes de E3, no había código en el repositorio y los sprints 1 y 2 no se habían ejecutado en las semanas planificadas (PRD §14.1). El equipo declaró en E3 60 h de desarrollo frente a 180 h planificadas para ese tramo (E3, lámina «Costos»). La línea de corte salvó la demostración, pero los cinco RF comprometidos para el 30-11-2026 no se construyeron en ese plazo (PRD §14.2: «No ejecutado al 07-12-2026»).

*Un cambio de diseño entró sin entrar al plan.* La aprobación previa (RF-15) se acordó después de E1 y no se asignó a ningún sprint (PRD §14, P-19). Se construyó, pero su mitigación operativa, los turnos de moderación (R-15, el riesgo de mayor exposición del registro, 9), nunca se definió (P-1 sigue abierta).

*Todo lo que dependía del despliegue quedó en espera, y el despliegue se atrasó.* La validación con usuarios, las pruebas en teléfonos reales y las mediciones de RNF se planificaron contra la dirección pública (plan de desarrollo §1.3). El despliegue estaba previsto para el 14-11-2026 y se hizo el 17-11-2026 (spec 006, quickstart); las mediciones se movieron a «desde el 01-12» (E3, lámina 11) y la validación no se hizo. Varias de esas pruebas podían correr contra el entorno local de `docker compose`, que existía desde el 15-11-2026.

*Se priorizó por visibilidad y no por restricción.* El 07-12-2026 se implementó RF-7 (ficha y ruta) antes que la purga, aunque el propio orden por riesgo del backlog ponía primero la 009, porque «la purga incumple hoy el límite de 25 h» (`specs/README.md`, «Backlog al cierre»). La purga y los otros tres RF Must llegaron a `main` el 09-12-2026, un día antes de la entrega (PR \#26 y \#28), y se publicaron ese mismo día con el primer release (PR \#35), sin el respaldo, que todavía no tiene su bucket. El resultado es una restricción no negociable incumplida en producción desde el despliegue del 17-11-2026 hasta el 09-12-2026, cuando la primera purga borró 7 ofertas vencidas y sus 7 fotos (spec 009, quickstart §6).

*Los riesgos se registraron bien, pero algunos se materializaron sin que su disparador se vigilara.* R-3 (validación sin voluntarios) tenía como disparador «menos de 3 voluntarios en la semana 12» (PRD §12); la validación no llegó a convocarse. Los datos de prueba, que destrababan la 003, la 004 y la 005 (PRD §14.3), no existieron hasta el 09-12-2026 (PR \#31): las ofertas de la demostración de E3 se crearon a mano (E3, lámina 11).

*Las iteraciones posteriores a la PoC tuvieron disparadores débiles.* ADR-002, ADR-003, ADR-006 y ADR-007 nacieron de revisiones internas o de inconsistencias entre documentos, no de una medición, una prueba fallida o la retroalimentación de un usuario, que son los disparadores que nombra el enunciado §4.2.2; los propios ADR lo declaran. Sin validación con usuarios, ninguna decisión del producto se contrastó con su población objetivo.

#pend(body: [Por confirmar (equipo): lectura del equipo sobre la coordinación interna y la distribución del trabajo. Lo documentado: según los pull requests integrados hasta E3, D. Soto 8, A. Bustos 4, C. Figueroa 1, A. Ibacache 1 y M. Figueroa 1; J. San Martín configuró el despliegue en Vercel, que no queda en el historial de git (E3, notas de la lámina 4)])

== Conocimiento y tecnología adquiridos <aprendizaje>

#guia(
  criterio: [C11. Destacado: «identifica el conocimiento y la tecnología nueva adquirida, cómo la adquirió y evalúa la eficacia de esa estrategia de aprendizaje».],
  exige: [Conocimiento y tecnología adquiridos de manera autónoma (enunciado §6, E4).],
  fuentes: [Cada integrante aporta lo suyo: PostGIS, Spec Kit, FastAPI, PWA y compresión en el cliente, CI con GitHub Actions, uso de IA (Anexo I).],
)

La @tab-aprendizaje recoge lo que el repositorio documenta sobre cómo se adquirió cada tecnología y cómo se comprobó que se entendía. La constructibilidad del SRS §2.6 exigía un inventario de competencias por tecnología crítica, que quedó sin completar (PRD §10, P-26); por eso no se puede afirmar quién dominaba cada tema antes del proyecto. Las reflexiones individuales sobre la eficacia de cada estrategia quedan por confirmar con cada integrante.

#tabla([Conocimiento adquirido de manera autónoma])[
  #data-table(
    columns: (18%, 24%, 30%, 28%),
    header: ([Tema o tecnología], [Para qué se necesitó], [Cómo se aprendió (evidencia)], [Eficacia de esa estrategia]),
    [PostGIS (`geography`, `ST_DWithin`, índice GiST)], [Consulta por radio del mapa y la lista (RF-4, RF-5)], [Documentación del proveedor (ADR-001, fuentes) y contraste empírico: la distancia de Haversine del cliente se comparó con `ST_Distance` en tres casos de referencia (E3, lámina 6; spec 005)], [El contraste dio un criterio objetivo de comprensión (error máx. 0,20 %, meta 0,5 %). Los tiempos con y sin GiST no se midieron #pend(body: [Por confirmar (medición)]). Reflexión: #pend(body: [Por confirmar (equipo)])],
    [Niveles gratuitos y su letra chica (Supabase, Vercel, R2, GitHub)], [Restricción de costo US\$ 0 (ADR-002)], [Lectura de la documentación oficial, con fecha de consulta y enlace en cada ADR (ADR-001, ADR-004) y en la 006 (research D5, D12, D13)], [Eficaz para anticipar: detectó antes de crear los proyectos que Vercel Hobby con repositorio privado solo despliega los commits del dueño (plan de desarrollo §1.5), que se materializó como se previó (E3, notas de la lámina 11)],
    [FastAPI con psycopg 3 sobre el pooler de Supabase], [API propia en funciones de Vercel (ALT-1)], [Por un defecto en producción: el pooler en modo transacción no admite sentencias preparadas y psycopg 3 las crea tras cinco ejecuciones; se desactivaron (commit `f977ae4`; E3, notas de la lámina 11)], [Reactiva: el problema ya estaba descrito en ADR-001 (consecuencia 2) y aun así llegó a producción. Leer la consecuencia no bastó; faltó una prueba contra el pooler. Reflexión: #pend(body: [Por confirmar (equipo)])],
    [Compresión de imágenes y limpieza de EXIF en el navegador], [RF-1, RNF-S-4 y RNF-R-2], [Prueba de concepto en seis teléfonos reales (ADR-005; `docs/poc/resultados.md`): reveló que Safari no genera WebP], [La más eficaz del proyecto: un supuesto del SRS (WebP en todos los teléfonos) cayó con una medición antes de construir. Reflexión: #pend(body: [Por confirmar (equipo)])],
    [Spec Kit y desarrollo guiado por especificaciones], [Dividir el MVP en especificaciones con dueño y contrato (`specs/`)], [Constitución y plantillas en `.specify/`; flujo especificar, planificar, tareas e implementar (`AGENTS.md`, «Spec Kit»); integraciones con Claude Code y OpenCode (Anexo I)], [Permitió integrar seis especificaciones en cinco días (plan de desarrollo §1.1). Su eficacia como estrategia de aprendizaje: #pend(body: [Por confirmar (equipo)])],
    [GitHub Actions con PostGIS como servicio], [CI de la API contra una base real (RNF-M-2)], [`.github/workflows/ci.yml`; prueba negativa con una prueba que falla a propósito (spec 006, quickstart, 15-11-2026)], [La prueba negativa comprobó que la CI detecta fallas; la protección de `main` no se configuró (plan de desarrollo §1.5). Reflexión: #pend(body: [Por confirmar (equipo)])],
    [Tailwind CSS 4], [Aplicar el aspecto de los mockups a toda la PWA (ADR-008)], [Migración completa en una rama (`mockups-pwa`), con medición del peso antes y después (ADR-008, efecto verificado)], [#pend(body: [Por confirmar (equipo)])],
    [Asistentes de IA generativa (Claude Code)], [Generación de código, pruebas y documentación (Anexo I)], [Uso directo en el trabajo diario; 73 commits del historial declaran co-autoría de Claude (Anexo I)], [#pend(body: [Por confirmar (equipo): qué aprendió cada integrante con la IA y cómo comprobó que entendía lo generado (enunciado §9.1)])],
  )
] <tab-aprendizaje>

== Qué haríamos distinto <distinto>

#guia(
  criterio: [C11. Destacado: «señala con precisión qué haría distinto».],
  exige: [Modificaciones que el equipo introduciría (enunciado §6, E4). Cada una concreta y ligada a una causa observada.],
)

Cada cambio responde a una causa observada en @proceso.

+ *Desplegar un esqueleto vacío la semana siguiente a E2.* Una API con `/health`, la PWA en blanco y la CI, publicadas en Vercel antes de escribir un RF. Causa: el despliegue llegó el 17-11-2026 y todo lo que dependía de él (validación, teléfonos reales, mediciones) se atrasó detrás (PRD §14.1; plan de desarrollo §1.3).
+ *Planificar todo cambio de diseño en la misma reunión en que se acepta.* Si RF-15 hubiera entrado a un sprint con responsable al aprobarse en E2, sus turnos de moderación habrían tenido dueño. Causa: RF-15 no figuró en ningún sprint (PRD §14, P-19) y el calendario de turnos (P-1) sigue pendiente al cierre.
+ *Ordenar el backlog por las restricciones no negociables antes que por lo que se ve en una demostración.* La purga (009) antes que la ficha (007). Causa: RF-7 se construyó el 07-12-2026 mientras el límite de 25 h seguía incumplido (`specs/README.md`), y la purga llegó a `main` el 09-12-2026 sin tiempo para desplegarla (PR \#28).
+ *Hacer la validación con usuarios contra el entorno local o un prototipo, sin esperar la dirección pública.* Con el protocolo del SRS Anexo B.2 ya escrito, bastaban 3 a 5 personas y un computador con `docker compose`. Causa: R-3 se materializó y ningún objetivo de uso tiene evidencia.
+ *Cargar los datos de prueba antes de la primera especificación que los necesita.* Causa: `db/seeds/` quedó vacío hasta el 09-12-2026 (PR \#31) y la demostración de E3 se armó con ofertas cargadas a mano (E3, lámina 11).
+ *Medir los RNF en la CI y en local desde la primera integración*, no «en producción con los RF completos». La cobertura y la latencia local se pueden medir sin despliegue. Causa: las mediciones comprometidas «desde el 01-12» no estaban hechas al 07-12-2026 (E3, lámina 11; PRD §14.4).
+ *Asignar un responsable y una fecha a cada obligación legal.* Causa: el texto de los términos y de la política de privacidad figuraba «Por asignar» (PRD §14.3) y la Ley 21.719 entró en vigencia sin él.
+ *Integrar los registros de validación junto con el código que validan.* Causa: el registro del despliegue del 17-11-2026 estuvo en una rama sin fusionar hasta el 09-12-2026 (pull request \#18). El PRD §14.4 lo corrigió el mismo día.

#pend(body: [Por confirmar (equipo): cambios en la organización del equipo que sus integrantes introducirían, desde su propia experiencia])

== Trabajo futuro <trabajo-futuro>

Lo que falta para operar un piloto con usuarios reales, por orden de riesgo. La 008 y la 009 ya no son trabajo de construcción sino de despliegue y validación. La deuda técnica detallada está en @deuda.

+ *Completar la puesta en producción.* El primer release (PR \#35, 09-12-2026) llevó la 007, la 008 y la 009, con la `0004` aplicada, y la purga corre. Faltan el bucket privado de respaldos en R2 y sus secretos en GitHub, y confirmar el `CRON_SECRET` de Vercel (spec 009, T025). El segundo release (PR \#45, 09-12-2026) publicó lo integrado después (specs 010 a 012 y el rediseño). Adopción formal de ADR-009, que sigue en «Propuesta»: #pend(body: [Por confirmar (equipo)])
+ *Validar en producción la 008 y la 009.* Recorrido manual de reportes, límite y suspensión en un navegador (spec 008, T018). Quickstart §4 de la 009: primera copia real, `pg_restore --list`, restauración cronometrada contra el RTO de 30 min, minutos facturables por ejecución y 168 copias a los 7 días (T026). Probar en Android e iPhone la PWA instalable, desplegada con el release \#35 (PR \#30).
+ *Decidir sobre la cuota de Actions y el atraso del cron* (spec 009, research D6): mantener la purga en GitHub con un margen de 12 a 15 % en el plan Free, o pasarla a Vercel Schedules con su ADR.
+ *Validación con usuarios y medición de los RNF críticos*, con el protocolo del SRS Anexo B y el plan de @estrategia-pruebas. Sin ellas no se puede afirmar el cumplimiento de O1 ni de la satisfacción SUS.
+ *Política de privacidad y términos definitivos*, y los puntos legales abiertos de la corrección de E1: portabilidad (P-27) y plazo de borrado de cuentas inactivas (P-43) (PRD §16.1).
+ *Turnos de moderación* (P-1), sin los cuales R-15 no tiene mitigación.
+ *Límite de 60 consultas/min por IP* (ADR-003, RNF-S-6), única protección de las lecturas anónimas tras ADR-006.
+ *Recorrer los Should y el rediseño en producción.* RF-6, RF-8 y RF-12, la baja de cuenta y «Mis publicaciones» están en producción desde el segundo release (PR \#45, 09-12-2026), pero solo con una prueba de humo sin sesión: falta recorrerlos con sesión en un navegador y en teléfonos. Falta probar el hook `useOfertasCercanas` (no hay jsdom), y el equipo debe decidir ADR-010, que sigue en «Propuesta». La baja ya está publicada, y el equipo sigue sin decidir P-44 a P-46 del PRD.
+ *Actualizar el SRS a v1.1* con los cambios C-1 a C-18 del PRD §15, que cada ADR deja pendientes.
