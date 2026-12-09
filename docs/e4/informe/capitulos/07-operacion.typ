#import "../e4.typ": *

= Operación, mantención y continuidad <operacion>

Este capítulo es para quien reciba el sistema: qué hay que hacer para mantenerlo en marcha, qué deuda deja el proyecto, dónde está la documentación para instalarlo y usarlo, y qué pasa después del semestre. Parte del estado al cierre (@tab-alcance); las primeras tareas de quien lo opere son las de prioridad alta de @tab-deuda.

== Plan de operación <plan-operacion>

#guia(
  criterio: [C10 · 6 % (KPI 2.2, 4.3). Destacado: «plan de operación con responsables, monitoreo, respaldos y manejo de incidentes». En desarrollo si es «una declaración de intenciones sin responsables ni procedimientos».],
  exige: [Plan de operación (enunciado §6, E4).],
  fuentes: [ADR-007 (respaldo de lo que persiste: `pg_dump` horario a R2); ADR-001 (riesgo residual: GitHub desactiva los workflows programados tras 60 días sin actividad en un repositorio público); PRD §15, C-3 (Supabase pausa el proyecto tras 7 días de baja actividad); PRD §13.3 (turnos de moderación); `.github/workflows/`.],
)

La operación está pensada para que casi todo corra solo: la purga y el respaldo desde GitHub Actions (`.github/workflows/purga-respaldo.yml`), la API sin estado en Vercel y la base sin administración en Supabase (PRD §9.2). Lo que necesita personas es la moderación, la revisión de cuotas y la respuesta a incidentes. Los responsables que el repositorio registra son los del semestre; los del piloto y los posteriores los define el equipo.

#tabla([Tareas de operación])[
  #data-table(
    columns: (22%, 18%, 16%, 44%),
    header: ([Tarea], [Responsable], [Frecuencia], [Procedimiento y señal de alerta]),
    [Moderación de la cola], [Integrantes del equipo, por turnos (PRD §13.3, P-1). Calendario: #pend(body: [Por confirmar (equipo)])], [Continua durante los turnos], [Abrir «Moderación» y revisar de la más antigua a la más nueva; rechazar fotos con rostros o patentes, spam evidente y medicamentos con receta (RB-10; spec 004). No hay aviso de ofertas pendientes (P-32): la espera depende de que alguien abra la cola. *Alerta*: mediana de espera mayor que 15 min en una semana (disparador de R-15; umbral propuesto, P-16)],
    [Monitoreo de cuotas (egress, almacenamiento)], [#pend(body: [Por confirmar (equipo)])], [Semanal; tamaño de la base, diario (RNF-R-3)], [Revisar los paneles de uso de Supabase (egress, tamaño de la base), Vercel (funciones) y Cloudflare (almacenamiento y operaciones de R2). *Alertas*: egress mayor que 3 GB al día 20 del mes (R-13); base sobre 100 MB (RNF-R-3); R2 sobre el 80 % del nivel gratuito (R-8); cualquier cobro distinto de US\$ 0 (R-10)],
    [Disponibilidad de la API], [#pend(body: [Por confirmar (equipo)])], [Cada 5 min (RNF-D-1)], [Vigilar `GET /health`, que responde sin consultar la base (spec 006, research D8). El monitor externo (UptimeRobot, RNF-D-1) no está configurado: quedó fuera de E3. *Alerta*: `/health` distinto de 200 entre 08:00 y 22:00],
    [Respaldo y prueba de restauración], [#pend(body: [Por confirmar (equipo)])], [Respaldo cada hora; restauración de prueba: #pend(body: [Por confirmar (equipo)])], [A los :17 de cada hora el workflow copia `usuario`, `evento_emisor` y `categoria` a un bucket privado de R2 y borra las copias de más de 7 días (ADR-007). Revisar que las ejecuciones terminen bien y restaurar una copia en una base limpia con `db/respaldo/restaurar.sh`, cronometrándola contra el RTO de 30 min. *Alerta*: el workflow falla y GitHub envía un correo. Al cierre no corre en producción (D-1)],
    [Purga de ofertas vencidas], [Automática; revisión: #pend(body: [Por confirmar (equipo)])], [Cada 30 min (:17 y :47); cron diario de Vercel como respaldo], [Borra las ofertas vencidas o con 24 h desde su creación, en cualquier estado, con sus reportes, confirmaciones y foto, y los eventos de más de 90 días; registra solo conteos (spec 009). *Alerta*: si una oferta sigue en la base 40 min después de vencer, el workflow falla y GitHub envía un correo. Al cierre no tiene ejecuciones programadas (D-18)],
    [Migraciones en producción], [M. Figueroa (`db/migrations/README.md`)], [Con cada release que traiga una migración nueva], [Aplicar el `.sql` completo en Supabase antes de integrar el release `main → production` (ADR-009), como se hizo con la `0004` antes del PR \#35; verificar la tabla o columna y registrar la fila en `db/migrations/README.md` (spec 006, contracts/despliegue.md)],
    [Despliegue y vuelta atrás], [J. San Martín, dueño de la cuenta de Vercel (`specs/README.md`)], [Con cada release `main → production` (ADR-009)], [Comprobar `/health` y la carga de la PWA después de cada despliegue. Si producción queda inutilizable, promover el despliegue anterior en el panel de Vercel y revertir el cambio en `main` (spec 006, research D7)],
    [Solicitudes de los titulares de datos], [#pend(body: [Por confirmar (equipo)])], [A pedido; respuesta en 30 días corridos o menos], [Acuse y respuesta por el correo de contacto del proyecto (sin definir, P-27: #pend(body: [Por confirmar (equipo)])). La baja la hace la propia persona con su contraseña, desde `/cuenta` cuando se despliegue; una cuenta dada de baja sigue hasta 7 días en los respaldos (P-46)],
  )
] <tab-operacion>

=== Manejo de incidentes

El procedimiento general es: detectar, contener, restaurar el servicio, corregir en el repositorio por un pull request y anotar lo ocurrido con su fecha en el `quickstart` de la especificación afectada, como se hizo con el registro del despliegue (spec 006, quickstart). Los incidentes previstos y su respuesta:

#tabla([Incidentes previstos y respuesta])[
  #data-table(
    columns: (22%, 22%, 40%, 16%),
    header: ([Incidente], [Cómo se detecta], [Respuesta], [Fuente]),
    [Despliegue defectuoso], [`/health` o la PWA dejan de responder tras integrar], [Promover el despliegue anterior en Vercel (PWA y API son independientes), verificar `/health` y revertir en `main` con un pull request. Sin entorno de staging, los cambios riesgosos se prueban antes en local], [Spec 006, research D6 y D7; contracts/despliegue.md],
    [Supabase pausa el proyecto], [Correo de aviso de Supabase; la API responde error al consultar], [Reactivar el proyecto desde el panel de Supabase (la restauración es manual). Prevención: el workflow de purga y respaldo genera actividad real en la base cada 30 min, una vez que corra en producción (ADR-001; PRD §15, C-3; spec 009)], [ADR-001, consecuencia 3],
    [Cuota gratuita excedida], [Panel del proveedor o aviso por correo], [En Vercel Hobby la función se pausa hasta 30 días; en Supabase hay un período de gracia y luego restricción. Reducir el uso o pasar a Supabase Pro (US\$ 25/mes) o migrar con el contenedor de `docker-compose.yml` (R-10)], [PRD §10.1, §12.1; ADR-001, fuentes],
    [Pérdida o corrupción de la base], [Errores de la API o datos inconsistentes], [Crear una base limpia, restaurar la copia más reciente con `db/respaldo/restaurar.sh` (aplica las migraciones y carga los datos), apuntar `DATABASE_URL` a la base nueva y redesplegar. Las ofertas no se recuperan: no se respaldan, para cumplir la purga de 25 h (ADR-007)], [ADR-007; spec 009, quickstart §5],
    [La purga no borra una foto], [Aviso en el registro del job; correo de GitHub si persiste], [La oferta ya es invisible por el filtro de `expires_at`. La foto se borra antes que la fila: si R2 falla, la fila queda y la ejecución siguiente reintenta. Si la oferta sigue en la base 40 min después de vencer, el workflow falla y llega el correo], [RF-10 EX-1; spec 009, research D3 y D8],
    [Falla el workflow de purga y respaldo], [Correo de GitHub a quien modificó por última vez el `cron`], [Revisar el registro del job: si es un secreto o un token, volver a cargarlo en GitHub o en Vercel; si es la API, tratarlo como un despliegue defectuoso. Correr el workflow a mano con `workflow_dispatch` para comprobar. El cron diario de Vercel sigue purgando mientras tanto], [Spec 009, research D6 a D8; quickstart §4.1],
    [Se agota la cuota de minutos de GitHub Actions], [Panel de facturación de GitHub; los workflows dejan de correr], [La purga, el respaldo y el CI se detienen hasta el mes siguiente; el cron diario de Vercel acota la vida de una oferta a unas 48 h. Pasar la purga a Vercel Schedules exige decisión del equipo y ADR (N-1 en @tab-riesgos)], [Spec 009, research D6 y D7],
    [Contenido indebido publicado (rostros, patentes, contenido ilegal)], [Revisión del moderador o reporte de una persona], [Si está pendiente, el moderador la rechaza. Si ya está aprobada, en `main` un reporte por «Contenido inapropiado» la oculta de inmediato; el moderador decide en «Ocultas por contenido inapropiado» entre «Suspender a quien publicó» (7 días) y «Restaurar».], [PRD §11, §13.5 (P-34); spec 008],
    [Bloqueo de las teselas de OpenStreetMap], [Tres errores seguidos de teselas en la PWA], [La PWA cambia sola a CARTO, con la atribución de OSM y de CARTO (implementado en `apps/web/src/mapa/proveedorTeselas.ts`)], [R-6; spec 005, research D9],
    [Filtración de `JWT_SECRET` o de las claves de R2], [Revisión del repositorio o aviso de un proveedor], [Generar una clave nueva y cargarla en Vercel; volver a desplegar la API. Cambiar `JWT_SECRET` invalida todas las sesiones abiertas, porque los tokens se firman con ella. Revocar el token de R2 y crear otro limitado al bucket. Notificación a los afectados según la Ley 21.719: #pend(body: [Por confirmar (equipo)])], [Spec 006, contracts/entornos.md; @ciencia-2],
    [GitHub desactiva los workflows programados], [Aviso de GitHub; la purga y el respaldo dejan de correr], [Ocurre en un repositorio público tras 60 días sin actividad; hoy el repositorio es privado (P-21). Reactivar los workflows desde la pestaña Actions], [ADR-001, consecuencia 3],
  )
] <tab-incidentes>

== Deuda técnica y mejoras priorizadas <deuda>

#guia(
  criterio: [C10 · 6 %: «deuda técnica declarada y mejoras priorizadas con esfuerzo estimado».],
  exige: [Deuda técnica declarada y mejoras priorizadas (enunciado §6, E4).],
  fuentes: [PRD §4.3 (fuera del MVP), §13.2 (preguntas abiertas); @limitaciones; issues abiertos; AGENTS.md, «Por definir» (protección de `main`, despliegue automático).],
)

La prioridad sigue un criterio fijo. *Alta*: incumple una restricción no negociable de la constitución o una ley vigente. *Media*: impide verificar el sistema u operarlo con seguridad. *Baja*: mejora sin riesgo inmediato. La tabla está ordenada por prioridad; el esfuerzo lo estima el equipo.

#tabla([Deuda técnica y mejoras priorizadas])[
  #data-table(
    columns: (6%, 40%, 9%, 13%, 32%),
    header: ([\#], [Elemento], [Prioridad], [Esfuerzo (h)], [Motivo]),
    [D-18], [Confirmar que la purga corre programada (:17 y :47) y, si no, diagnosticar por qué], [Alta], [#pend(body: [Por confirmar])], [Sin ejecuciones programadas al 09-12-2026, el límite de 25 h depende del cron diario de Vercel, cuyo `CRON_SECRET` está por confirmar],
    [D-1], [Respaldo en producción: bucket privado de R2 y secretos del workflow en GitHub (spec 009, T025)], [Alta], [#pend(body: [Por confirmar])], [Supabase Free no respalda: sin copia, una falla pierde las cuentas (R-14)],
    [D-2], [Validar en producción la purga y el respaldo: copia real, restauración cronometrada contra el RTO de 30 min (spec 009, T026)], [Alta], [#pend(body: [Por confirmar])], [El RTO solo se probó en el CI sobre una base casi vacía],
    [D-3], [Texto de la política de privacidad y de los términos (borrador en el PR \#25)], [Alta], [#pend(body: [Por confirmar])], [La Ley 21.719 rige desde el 01-12-2026 y el registro exige aceptarlos],
    [D-4], [Recorrer en un navegador reportes, límite y suspensión (spec 008, T018)], [Alta], [#pend(body: [Por confirmar])], [Son RF Must y su funcionamiento en producción no se ha observado],
    [D-5], [Proteger `main` con los dos trabajos del CI y adoptar formalmente ADR-009], [Media], [#pend(body: [Por confirmar])], [Hoy se puede integrar con el CI en rojo; ADR-009 sigue en «Propuesta» aunque ya se usó en el primer release],
    [D-6], [Validación con 3 a 5 usuarios (SRS Anexo B.2)], [Media], [#pend(body: [Por confirmar])], [Sin ella no hay evidencia de RNF-U-2 ni RNF-U-4],
    [D-7], [Mediciones pendientes: carga en producción, despliegue (RNF-P-3), máquina limpia (RNF-P-1), OWASP ZAP (RNF-S-5)], [Media], [#pend(body: [Por confirmar])], [Una carga sobre producción gasta cuota de egress de Supabase y debe acordarse antes],
    [D-8], [Probar la PWA instalable en Android e iPhone], [Media], [#pend(body: [Por confirmar])], [La instalación solo se verificó en Chrome de escritorio],
    [D-9], [Monitor externo de `/health` (UptimeRobot)], [Media], [#pend(body: [Por confirmar])], [RNF-D-1 no se puede verificar sin él],
    [D-10], [Archivo `LICENSE`, avisos de terceros en el build y revisión de la licencia de react-leaflet], [Media], [#pend(body: [Por confirmar])], [El código se declara MIT sin archivo de licencia; el build no conserva los avisos de Leaflet ni de lucide-react (@licencias)],
    [D-17], [Decidir dónde corre la purga si la cuota de Actions o el atraso del cron no alcanzan (N-1, N-2)], [Media], [#pend(body: [Por confirmar])], [Margen de 12 a 15 % de la cuota con el plan Free; cambiar de servicio exige ADR],
    [D-19], [Clave de API de CARTO y atribución visible en el mapa pequeño de «Publicar»], [Media], [#pend(body: [Por confirmar])], [Los términos de CARTO conceden el uso gratuito a quien usa una clave @carto-basemap-terms y OSM exige la atribución @osm-tiles],
    [D-20], [Imágenes de Docker con un usuario sin privilegios (`USER`)], [Media], [#pend(body: [Por confirmar])], [Los dos hallazgos altos de Semgrep (RNF-S-5); afecta la imagen de contingencia de R-10],
    [D-11], [Dirección propia para las fotos en lugar de `r2.dev`], [Media], [#pend(body: [Por confirmar])], [Cloudflare recomienda `r2.dev` solo para desarrollo; un dominio propio tiene costo anual, contra la restricción de US\$ 0],
    [D-15], [Segundo release con RF-6, RF-8, RF-12, la baja de cuenta, «Mis publicaciones» y el rediseño], [Baja], [#pend(body: [Por confirmar])], [Están en `main` desde el 09-12-2026, sin desplegar],
    [D-12], [Límite de 60 consultas/min por IP en el mapa sin cuenta (RNF-S-6)], [Baja], [#pend(body: [Por confirmar])], [Única protección de las lecturas anónimas tras ADR-006; no construido],
    [D-13], [Control de migraciones y migración automática antes de publicar la API], [Baja], [#pend(body: [Por confirmar])], [Hoy se migra a mano],
    [D-14], [Sesión en cookie `HttpOnly` si la PWA y la API pasan a un mismo dominio], [Baja], [#pend(body: [Por confirmar])], [El token en `localStorage` queda expuesto a un script inyectado],
    [D-16], [Contrato OpenAPI unificado y README del repositorio al día], [Baja], [#pend(body: [Por confirmar])], [El contrato completo sigue pendiente (PRD §9.3) y el README dice que la purga corre «cada hora»],
    [D-21], [Responder 503, y no 500, con `R2_ENDPOINT_URL` mal escrita], [Baja], [#pend(body: [Por confirmar])], [El error ocurre al crear el cliente, fuera del bloque que lo traduce],
  )
] <tab-deuda>

== Documentación de traspaso <traspaso>

#guia(
  criterio: [C10 · 6 %: «documentación de traspaso completa: manuales de instalación y de usuario, licenciamiento declarado».],
  exige: [Manuales de instalación y de usuario, y condiciones de licenciamiento (enunciado §6, E4). Aquí se resume qué contiene cada uno y dónde está; los manuales van en los Anexos E y F, y las licencias en @licencias.],
  fuentes: [`README.md`; AGENTS.md, «Comandos»; `specs/006-despliegue-ci/quickstart.md`.],
)

Quien reciba el sistema encuentra en el repositorio lo necesario para entenderlo, instalarlo y cambiarlo. El acceso al repositorio requiere invitación, porque es privado (P-21).

#tabla([Documentos de traspaso en el repositorio])[
  #data-table(
    columns: (34%, 66%),
    header: ([Documento], [Qué contiene]),
    [`README.md`], [Qué es el sistema, stack y estructura de carpetas],
    [`AGENTS.md`], [Restricciones no negociables, convenciones, comandos de instalación y prueba, direcciones de producción y variables],
    [`docs/prd/PRD.md`], [Fuente de verdad del producto: requisitos, reglas, modelo de datos, decisiones (§13), alcance final (§14.4) y registro de cambios (§15)],
    [`docs/adr/`], [ADR-001 a ADR-010, con disparador, alternativas y consecuencias],
    [`.specify/memory/constitution.md`], [Los seis principios que ninguna especificación puede contradecir],
    [`specs/001` a `specs/012`], [Especificación, decisiones (`research.md`), tareas y registro de validación (`quickstart.md`) por funcionalidad],
    [`specs/006-despliegue-ci/contracts/`], [`entornos.md` (matriz de variables por entorno) y `despliegue.md` (flujo, migraciones y vuelta atrás)],
    [`db/migrations/README.md`], [Procedimiento para aplicar migraciones y registro de lo aplicado en producción],
    [`specs/009-purga-respaldo/quickstart.md` y `db/respaldo/`], [Secretos de la purga y el respaldo, validación en producción y procedimiento de restauración de emergencia (`respaldar.sh`, `restaurar.sh`)],
    [`db/seeds/README.md`], [Carga de los datos sintéticos de demostración en la base local; prohíbe cargarlos en Supabase],
  )
] <tab-traspaso>

Los manuales están en los anexos: el de instalación (@anexo-instalacion) cubre el entorno local, las pruebas, la asignación del rol de moderador y el despliegue en producción con sus variables; el de usuario (@anexo-usuario) recorre cada perfil con los nombres reales de los botones y pantallas. Ninguno se ha probado con una persona ajena al proyecto: #pend(body: [Por confirmar (equipo): prueba del manual de instalación por alguien que no haya instalado el sistema]).

=== Licencias <licencias-dependencias>

Las condiciones de licenciamiento del código, de las dependencias, de los datos del mapa y de los servicios están en @tab-licencias, con la obligación que impone cada una y cómo se cumple. Quien reciba el sistema debe resolver antes de distribuirlo tres puntos abiertos: el archivo `LICENSE` del proyecto, los avisos de terceros en el build de la PWA y la compatibilidad de la licencia de react-leaflet (D-10), y la clave de CARTO con la atribución visible (D-19).

== Plan de continuidad <continuidad>

#guia(
  criterio: [C10 · 6 %: «plan de continuidad coherente con los recursos supuestos en el escenario». R5-C6 pide además un «responsable identificado más allá del semestre».],
  exige: [Plan de continuidad para el escenario definido (enunciado §6, E4): quién mantiene el sistema después del semestre, con qué costo y qué pasa si se superan los niveles gratuitos.],
  fuentes: [@costo-operacion; SRS §7.3 y §7.4 (sustentabilidad); restricción _sustainability_ en @tab-restricciones.],
)

*Recursos supuestos.* El escenario supone infraestructura en niveles gratuitos y, después del semestre, un mantenedor voluntario con unas 2 h por semana (SRS §2.3; PRD §2.1 y §13.1). El diseño está hecho para ese supuesto: la purga y el respaldo no requieren intervención (restricción de sustentabilidad, @tab-restricciones), la API no tiene estado y el entorno local se levanta sin cuentas en la nube (RNF-P-1). Con 2 h semanales alcanza para revisar cuotas y ejecuciones de los workflows (@tab-operacion); no alcanza para moderar en turnos. La moderación necesita personas disponibles en el horario del piloto, y el PRD la deja en manos del equipo (P-1).

*Responsable después del semestre.* #pend(body: [Por confirmar (equipo): persona u organización que mantiene el sistema después del semestre, y quién modera]). El SRS proponía transferirlo como proyecto de código abierto comunitario (SRS §7.3), lo que exige resolver antes D-10 (licencia) y la privacidad del repositorio (P-21).

*Cuentas y accesos.* El traspaso no es solo de código: las cuentas de los proveedores están a nombre de integrantes. La de Vercel es de J. San Martín (`specs/README.md`); el bucket de R2 lo creó D. Soto (spec 006, T009); las migraciones de producción las aplica M. Figueroa (`db/migrations/README.md`). Dueños de la cuenta de Supabase y del repositorio, y procedimiento de traspaso: #pend(body: [Por confirmar (equipo)]). Al traspasar, se invita a quien recibe como miembro o dueño en cada servicio, se generan claves nuevas (`JWT_SECRET`, `PURGA_TOKEN`, `CRON_SECRET`, los tokens de R2 de fotos y de respaldos y la contraseña de la base) y se retiran los accesos de quien sale.

*Costo y qué pasa si se superan los niveles gratuitos.* Mientras el uso quede bajo las cuotas, el costo de operación es US\$ 0 al mes (@costo-operacion). El dimensionamiento deja holgura: egress medido en 13 % de la cuota de Supabase y fotos vivas del orden de 75 MB frente a 10 GB de R2 (@dimensionamiento). Si una cuota se supera, las salidas en orden son:

+ Bajar el consumo sin cambiar de proveedor: reducir el radio de búsqueda o la resolución de las fotos, o mantener el servicio solo en horario comercial (SRS §7.4).
+ Pasar a Supabase Pro, US\$ 25 al mes, que además trae respaldos diarios de 7 días y quita la pausa por inactividad (PRD §12.1 y §15, nota de cifras). Vercel Hobby es solo para uso no comercial: si el proyecto se monetiza, necesita un plan pagado (PRD §10.1).
+ Buscar patrocinio de un municipio o de una agrupación de comerciantes, o publicar el código para que otra comunidad lo aloje (SRS §7.4).
+ Migrar con el contenedor de `docker-compose.yml` a otro proveedor, sin cambiar el código de la API (R-10), o pasar a la alternativa de respaldo ALT-4, un monolito en Oracle Always Free (PRD §9.1).

*Riesgos de continuidad propios de los niveles gratuitos.* Supabase pausa el proyecto tras 7 días de baja actividad; lo evita el workflow de purga y respaldo, si corre programado (ADR-001; C-3; D-18). Con el plan Free de GitHub, ese workflow usa 1.440 a 1.488 de los 2.000 min/mes y deja un margen total de 12 a 15 %: si el CI crece, la cuota se agota y se detienen purga, respaldo y CI hasta el mes siguiente (spec 009, research D6). Si el repositorio se hace público, GitHub desactiva los workflows programados tras 60 días sin actividad y la purga dejaría de correr (ADR-001); el cron diario de Vercel la mantendría, pero con un peor caso de unas 48 h (research D7). El subdominio `r2.dev` no está pensado para un piloto (D-11). Y la Ley 21.719, vigente desde el 01-12-2026, exige publicar la política de privacidad antes de seguir operando con usuarios reales (D-3; PRD §11).

*Cierre del servicio.* Si nadie asume la operación, la salida coherente con la minimización de datos es dar de baja el servicio y borrar la base, el bucket de fotos y el de respaldos, en vez de dejarlo sin mantención con cuentas y correos guardados. Es una propuesta de este informe; la decisión es del equipo: #pend(body: [Por confirmar (equipo)]).
