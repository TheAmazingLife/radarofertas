#import "../e4.typ": *

= Conclusiones y aprendizaje <conclusiones>

#guia(criterio: [C11 · 5 % (KPI 7.1, 7.2). En desarrollo si las conclusiones son triviales («aprendimos a trabajar en equipo») o si son un resumen del informe sin evaluación.])

El proyecto entrega una PWA desplegada en la que el flujo principal funciona de extremo a extremo: una persona con cuenta fotografía una rebaja, ubica el local y publica; un moderador la aprueba y la oferta aparece en el mapa y en la lista por cercanía de cualquier visitante, con o sin cuenta. Los 12 RF Must están en producción desde el 09-12-2026, un día antes de la entrega (@tab-alcance).

== Cumplimiento de los objetivos <cumplimiento>

#guia(
  criterio: [C11: «evalúa el cumplimiento de los objetivos con evidencia».],
  exige: [Cumplimiento de objetivos con evidencia (enunciado §6, E4). Un veredicto por cada objetivo de @objetivos.],
  fuentes: [@objetivos; @tab-medicion-rnf; @validacion; @tab-trazabilidad.],
)

La @tab-cumplimiento evalúa el objetivo general y los cinco objetivos específicos de @objetivos. Se usan cuatro veredictos: _cumplido_ (construido y con evidencia registrada), _cumplido sin verificar_ (construido, pero la medición o la validación que lo demuestra no se hizo), _parcial_ (una parte del objetivo no está construida) y _no cumplido_.

#tabla([Cumplimiento de los objetivos])[
  #data-table(
    columns: (24%, 52%, 24%),
    header: ([Objetivo], [Evidencia], [Veredicto]),
    [Objetivo general: MVP desplegado con todos los RF Must, validado con 3 a 5 usuarios antes de E3], [12 de 12 RF Must en producción desde el 09-12-2026, probados en el CI (@tab-alcance). E3 mostró 7 de 12. La validación de uso diseñada no se ejecutó; un cuestionario breve con 10 personas dio una percepción favorable, sin medir tareas (@validacion)], [Parcial: construido y desplegado, pero tarde y sin la validación diseñada],
    [O1. Publicar con foto y ubicación en menos de 30 s, con cuenta], [RF-1, RF-2, RF-3 y RF-14 en producción. La foto sale del teléfono bajo 500 KB y sin GPS: máximo 354 KB y 0 fotos con GPS en la PoC con teléfonos reales (ADR-005). El tiempo para publicar no se midió: dependía de la validación de uso], [Cumplido sin verificar: falta la medición de los 30 s],
    [O2. Mapa con agrupación y lista por distancia, sin cuenta], [RF-4 y RF-5 en producción, sin sesión. CI-1: error de Haversine ≤ 0,20 % frente a la geodésica (meta 0,5 %). RNF-R-1: p95 de 148 ms con 10 usuarios en local (meta 400 ms); en producción, sin medir (@medicion-rnf)], [Cumplido sin verificar: el rendimiento se midió solo en local, y la visibilidad en menos de 2 s a 1 km no se midió],
    [O3. Ciclo de vida de 24 h con purga automática], [Las consultas excluyen lo vencido a las 24 h, también en producción. La purga está probada en el CI (98 % de cobertura) y en producción corre, pero con ejecuciones programadas irregulares (@tab-alcance)], [Cumplido en lo construido; incumplido en producción: con ejecuciones irregulares, una oferta puede seguir en la base más de 25 h],
    [O4. Moderación en dos capas: aprobación previa y ocultamiento por 3 reportes], [Las dos capas están en producción y probadas en el CI, incluidos los reportes concurrentes y la suspensión. Los reportes, el límite y la suspensión se recorrieron en local con un navegador automatizado (10-12-2026). Faltan el recorrido en producción (D-4), la medición de la visibilidad en 5 s o menos tras aprobar y el calendario de turnos de moderación], [Parcial: construido, probado en el CI y recorrido en local, sin recorrido en producción ni turnos de moderación],
    [O5. Autenticación con minimización de datos (Ley 21.719)], [De una cuenta solo se guardan el correo y el hash Argon2id; 15 de 15 pruebas de hash y tokens aprobadas (CI-2). La política de privacidad llegó a `main` el 10-12-2026 con marcadores por completar y no está publicada, los términos no tienen texto y la ley rige desde el 01-12-2026], [Cumplido en lo técnico; incumplido en la política de privacidad],
  )
] <tab-cumplimiento>

El balance es que el diseño se sostuvo: ninguna decisión de arquitectura de E2 tuvo que revertirse al construir, y las restricciones de costo (US\$ 0), minimización de datos y limpieza de EXIF en el cliente se cumplen en lo construido. Lo que no se cumplió es el calendario: el alcance se recortó dos veces y lo pendiente se construyó y publicó en los dos últimos días, sin tiempo para validarlo. Por eso una restricción que la constitución declara no negociable, la purga en 25 h o menos, no está garantizada en producción. Los objetivos con componente de uso no tienen evidencia: no se puede afirmar que el sistema cumpla la meta de 30 s ni la de satisfacción SUS ≥ 75.

== Análisis crítico del proceso de ingeniería <proceso>

#guia(
  criterio: [C11: «analiza críticamente qué funcionó y qué no en el proceso de ingeniería».],
  exige: [Análisis crítico del proceso (enunciado §6, E4): del diseño y de la toma de decisiones, no solo del trabajo en equipo.],
  fuentes: [PRD §14.1 (situación al 12-11-2026), §14.2 (línea de corte de E3); bitácora (Anexo H); observaciones recibidas (PRD §16).],
)

=== Lo que funcionó

*Las decisiones que se apoyaron en una medición resistieron.* Las dos iteraciones que se presentaron en E3 nacieron de un dato y se volvieron a medir después del cambio: Neon a Supabase (ADR-001), por una cuota de cómputo que se habría agotado, y el límite de la foto (ADR-005), porque Safari no genera WebP; ambas con su efecto medido en la PoC (@tab-iteraciones). Ninguna de las dos se revirtió durante la construcción.

*La bitácora de ADR permitió cambiar decisiones sin perder su historia.* Cuando la auditoría del PRD del 12-11-2026 encontró que dos mitigaciones contradecían requisitos (la caché de borde frente a los 5 s de RF-3; el respaldo completo frente a la purga en 25 h), se registraron como ADR nuevos (ADR-006 y ADR-007) que reemplazan una parte de los anteriores sin editarlos (Anexo B). Las contradicciones se detectaron en el papel y no en producción.

*El PRD como fuente única y las especificaciones con contratos permitieron trabajar en paralelo.* Entre el 12 y el 16-11-2026 las seis especificaciones de la línea de corte llegaron a `main`, cada una con dueño, archivos propios y contrato con las demás (§4 y §5). La CI con lint, tipos, pruebas y build corrió desde el primer pull request de código.

*La regla de no marcar como hecho lo que no tiene evidencia se respetó.* Las tareas de validación y medición sin ejecutar siguen abiertas en cada `tasks.md`, y este informe declara lo que falta en vez de presentarlo como resultado.

*La revisión independiente de los pull requests encontró lo que las pruebas no mostraban.* En el PR \#26, la revisión encontró un interbloqueo real entre reportes concurrentes de ofertas del mismo autor, que hacía fallar el CI en 2 de 4 corridas; se corrigió con un solo `UPDATE … RETURNING` y una prueba de regresión con 5 ofertas en paralelo. En el PR \#28, notó que la alerta de la purga a 60 min llegaba cuando una oferta ya tenía 25 h, y el umbral bajó a 40 min. En ambos casos el defecto se corrigió antes de integrar.

=== Lo que no funcionó

*La construcción empezó tarde y eso se arrastró hasta el cierre.* Al 12-11-2026, cinco días antes de E3, no había código en el repositorio y los sprints 1 y 2 no se habían ejecutado en las semanas planificadas. El equipo declaró en E3 60 h de desarrollo frente a 180 h planificadas para ese tramo. La línea de corte salvó la demostración, pero los cinco RF comprometidos para el 30-11-2026 no se construyeron en ese plazo.

*Un cambio de diseño entró sin entrar al plan.* La aprobación previa (RF-15) se acordó después de E1 y no se asignó a ningún sprint. Se construyó, pero su mitigación operativa, los turnos de moderación (R-15, el riesgo de mayor exposición del registro, 9), tuvo responsable recién al cierre (C. Figueroa) y sigue sin calendario.

*Todo lo que dependía del despliegue quedó en espera, y el despliegue se atrasó.* La validación con usuarios, las pruebas en teléfonos reales y las mediciones de RNF se planificaron contra la dirección pública. El despliegue estaba previsto para el 14-11-2026 y se hizo el 17-11-2026; las mediciones se movieron a «desde el 01-12» y la validación diseñada no se hizo: solo hubo un cuestionario breve la víspera y el día de la entrega. Varias de esas pruebas podían correr contra el entorno local de `docker compose`, que existía desde el 15-11-2026.

*Se priorizó por visibilidad y no por restricción.* El 07-12-2026 se implementó RF-7 (ficha y ruta) antes que la purga, aunque el propio orden por riesgo del backlog ponía primero la 009, porque «la purga incumple hoy el límite de 25 h». La purga y los otros tres RF Must llegaron a `main` el 09-12-2026, un día antes de la entrega (PR \#26 y \#28), y se publicaron ese mismo día con el primer release (PR \#35), sin el respaldo, que empezó a correr al día siguiente, cuando se cargaron su bucket y sus secretos. El resultado es una restricción no negociable incumplida en producción desde el despliegue del 17-11-2026 hasta el 09-12-2026, cuando la primera purga borró 7 ofertas vencidas y sus 7 fotos.

*Los riesgos se registraron bien, pero algunos se materializaron sin que su disparador se vigilara.* R-3 (validación sin voluntarios) tenía como disparador «menos de 3 voluntarios en la semana 12»; la validación diseñada no llegó a convocarse, y el cuestionario breve se aplicó recién el 09 y el 10-12-2026. Los datos de prueba, que destrababan la 003, la 004 y la 005, no existieron hasta el 09-12-2026 (PR \#31): las ofertas de la demostración de E3 se crearon a mano.

*Las iteraciones posteriores a la PoC tuvieron disparadores débiles.* ADR-002, ADR-003, ADR-006 y ADR-007 nacieron de revisiones internas o de inconsistencias entre documentos, no de una medición, una prueba fallida o la retroalimentación de un usuario, que son los disparadores que nombra el enunciado §4.2.2; los propios ADR lo declaran. Sin validación con usuarios, ninguna decisión del producto se contrastó con su población objetivo.

*El trabajo se concentró en pocas personas y en pocos días.* De los 46 pull requests integrados, 16 se integraron entre el 13 y el 18-11-2026, en torno a E3 (D. Soto 8, A. Bustos 4, y C. Figueroa, A. Ibacache, M. Figueroa y J. San Martín uno cada uno); entre el 19-11 y el 07-12 no se integró ninguno, y del 08 al 10-12 se integraron 30, 24 de ellos de J. San Martín. Las causas fueron la carga académica de fin de semestre, dos integrantes con trabajo de jornada completa y que los asistentes de IA permitían a una sola persona avanzar una especificación completa sin coordinarse con otras. El costo fue la revisión: solo 2 de los 46 pull requests tienen una revisión registrada, y el conocimiento del código quedó en pocas personas. #pend(body: [Borrador: revisar con el equipo])

== Conocimiento y tecnología adquiridos <aprendizaje>

#guia(
  criterio: [C11. Destacado: «identifica el conocimiento y la tecnología nueva adquirida, cómo la adquirió y evalúa la eficacia de esa estrategia de aprendizaje».],
  exige: [Conocimiento y tecnología adquiridos de manera autónoma (enunciado §6, E4).],
  fuentes: [Cada integrante aporta lo suyo: PostGIS, Spec Kit, FastAPI, PWA y compresión en el cliente, CI con GitHub Actions, uso de IA (Anexo I).],
)

La @tab-aprendizaje recoge lo que el repositorio documenta sobre cómo se adquirió cada tecnología y cómo se comprobó que se entendía. Todos los integrantes conocían React y FastAPI antes del proyecto; Leaflet y PostGIS se aprendieron durante él (restricción de constructibilidad, @tab-restricciones). Las reflexiones de la tabla son un borrador que el equipo revisará.

#tabla([Conocimiento adquirido de manera autónoma])[
  #data-table(
    columns: (18%, 24%, 30%, 28%),
    header: ([Tema o tecnología], [Para qué se necesitó], [Cómo se aprendió (evidencia)], [Eficacia de esa estrategia]),
    [PostGIS (`geography`, `ST_DWithin`, índice GiST)], [Consulta por radio del mapa y la lista (RF-4, RF-5)], [Documentación del proveedor (ADR-001, fuentes) y contraste empírico: la distancia de Haversine del cliente se comparó con `ST_Distance` en tres casos de referencia], [El contraste dio un criterio objetivo de comprensión (error máx. 0,20 %, meta 0,5 %). La medición del 09-12-2026 con 10², 10³ y 10⁴ ofertas confirmó el modelo O(log n + k) frente a O(n): con 10⁴, el índice baja el p95 de 18,1 a 2,7 ms (@tab-gist). Medir con y sin índice convirtió una afirmación de la documentación en un resultado propio; con 10² ofertas, como en el piloto, la diferencia no se nota, y eso también se aprendió. #pend(body: [Borrador: revisar con el equipo])],
    [Niveles gratuitos y su letra chica (Supabase, Vercel, R2, GitHub)], [Restricción de costo US\$ 0 (ADR-002)], [Lectura de la documentación oficial, con fecha de consulta y enlace en cada ADR (ADR-001, ADR-004) y en la 006], [Eficaz para anticipar: detectó antes de crear los proyectos que Vercel Hobby con repositorio privado solo despliega los commits del dueño, que se materializó como se previó],
    [FastAPI con psycopg 3 sobre el pooler de Supabase], [API propia en funciones de Vercel (ALT-1)], [Por un defecto en producción: el pooler en modo transacción no admite sentencias preparadas y psycopg 3 las crea tras cinco ejecuciones; se desactivaron (commit `f977ae4`; E3)], [Reactiva: el problema ya estaba descrito en ADR-001 (consecuencia 2) y aun así llegó a producción. Leer la consecuencia no bastó; faltó una prueba contra el pooler. La lección es convertir cada consecuencia técnica de un ADR en una prueba o una verificación con fecha. #pend(body: [Borrador: revisar con el equipo])],
    [Compresión de imágenes y limpieza de EXIF en el navegador], [RF-1, RNF-S-4 y RNF-R-2], [Prueba de concepto en teléfonos reales (ADR-005): reveló que Safari no genera WebP], [La más eficaz del proyecto: un supuesto del SRS (WebP en todos los teléfonos) cayó con una medición antes de construir. Probar en los teléfonos de los propios integrantes fue barato y mostró lo que ninguna documentación decía. #pend(body: [Borrador: revisar con el equipo])],
    [Spec Kit y desarrollo guiado por especificaciones], [Dividir el MVP en especificaciones con dueño y contrato], [Constitución y plantillas en `.specify/`; flujo especificar, planificar, tareas e implementar; integraciones con Claude Code y OpenCode (Anexo I)], [Permitió integrar seis especificaciones en cinco días. Como estrategia de aprendizaje fue útil para dividir el trabajo con contratos claros, pero las especificaciones generadas por un asistente se leyeron menos de lo que se escribieron. #pend(body: [Borrador: revisar con el equipo])],
    [GitHub Actions con PostGIS como servicio], [CI de la API contra una base real (RNF-M-2)], [`.github/workflows/ci.yml`; prueba negativa con una prueba que falla a propósito (15-11-2026)], [La prueba negativa comprobó que la CI detecta fallas; la protección de `main` no se configuró. Entender la CI no bastó para usarla como barrera: sin la protección, un pull request se puede integrar con la CI en rojo. #pend(body: [Borrador: revisar con el equipo])],
    [Tailwind CSS 4], [Aplicar el aspecto de los mockups a toda la PWA (ADR-008)], [Migración completa en una rama (`mockups-pwa`), con medición del peso antes y después (ADR-008, efecto verificado)], [Eficaz: migrar en una rama aparte y medir el peso antes y después permitió adoptar Tailwind sin romper la PWA. #pend(body: [Borrador: revisar con el equipo])],
    [Asistentes de IA generativa (Claude Code)], [Generación de código, pruebas y documentación (Anexo I)], [Uso directo en el trabajo diario; 83 commits del historial declaran co-autoría de Claude (Anexo I)], [Aceleró la escritura de código, pruebas y documentos, y permitió a una persona cerrar especificaciones completas. Lo generado se comprobó con la CI, las pruebas y la revisión de quien lo pedía; la revisión cruzada entre integrantes fue escasa (Anexo I), y el riesgo es integrar código que nadie más del equipo entiende. #pend(body: [Borrador: revisar con el equipo])],
  )
] <tab-aprendizaje>

== Qué haríamos distinto <distinto>

#guia(
  criterio: [C11. Destacado: «señala con precisión qué haría distinto».],
  exige: [Modificaciones que el equipo introduciría (enunciado §6, E4). Cada una concreta y ligada a una causa observada.],
)

Cada cambio responde a una causa observada en @proceso.

+ *Desplegar un esqueleto vacío la semana siguiente a E2.* Una API con `/health`, la PWA en blanco y la CI, publicadas en Vercel antes de escribir un RF. Causa: el despliegue llegó el 17-11-2026 y todo lo que dependía de él (validación, teléfonos reales, mediciones) se atrasó detrás.
+ *Planificar todo cambio de diseño en la misma reunión en que se acepta.* Si RF-15 hubiera entrado a un sprint con responsable al aprobarse en E2, sus turnos de moderación habrían tenido dueño desde E2. Causa: RF-15 no figuró en ningún sprint y el calendario de turnos sigue pendiente al cierre.
+ *Ordenar el backlog por las restricciones no negociables antes que por lo que se ve en una demostración.* La purga (009) antes que la ficha (007). Causa: RF-7 se construyó el 07-12-2026 mientras el límite de 25 h seguía incumplido, y la purga llegó a `main` y a producción el 09-12-2026, un día antes de la entrega (PR \#28 y \#35).
+ *Hacer la validación con usuarios contra el entorno local o un prototipo, sin esperar la dirección pública.* Con el protocolo del SRS ya escrito, bastaban 3 a 5 personas y un computador con `docker compose`. Causa: R-3 se materializó; el único dato de uso es un cuestionario de percepción aplicado la víspera y el día de la entrega, sin tareas ni tiempos.
+ *Cargar los datos de prueba antes de la primera especificación que los necesita.* Causa: `db/seeds/` quedó vacío hasta el 09-12-2026 (PR \#31) y la demostración de E3 se armó con ofertas cargadas a mano.
+ *Medir los RNF en la CI y en local desde la primera integración*, no «en producción con los RF completos». La cobertura y la latencia local se pueden medir sin despliegue. Causa: las mediciones comprometidas «desde el 01-12» no estaban hechas al 07-12-2026.
+ *Asignar un responsable y una fecha a cada obligación legal.* Causa: el texto de los términos y de la política de privacidad figuraba «Por asignar» y la Ley 21.719 entró en vigencia sin él; la política llegó a `main` nueve días después, todavía sin publicar.
+ *Integrar los registros de validación junto con el código que validan.* Causa: el registro del despliegue del 17-11-2026 estuvo en una rama sin fusionar hasta el 09-12-2026 (pull request \#18), y se corrigió el mismo día.

+ *Exigir la revisión de otro integrante antes de integrar.* Con la protección de `main` y una revisión obligatoria, el código generado con IA lo entiende al menos una segunda persona. Causa: solo 2 de 46 pull requests tienen una revisión registrada.
+ *Repartir el trabajo en tareas semanales pequeñas, según la disponibilidad real de cada integrante.* Causa: entre el 19-11 y el 07-12 no se integró ningún pull request, y del 08 al 10-12 se integraron 30, la mayoría de una sola persona. #pend(body: [Borrador: revisar con el equipo])

== Trabajo futuro <trabajo-futuro>

El trabajo pendiente está priorizado, con su esfuerzo, en la deuda técnica (@tab-deuda). En orden de riesgo, lo primero para operar un piloto con personas reales es: que la purga corra con regularidad (D-18) y una restauración de prueba del respaldo (D-2); completar y publicar la política de privacidad y los términos (D-3); la validación de uso con tareas cronometradas (D-6) y los turnos de moderación. Además quedan dos tareas que no son de código: resolver los puntos legales abiertos de la corrección de E1, portabilidad y plazo de borrado de cuentas inactivas, y actualizar el SRS a la versión 1.1 con los cambios de @tab-evolucion.
