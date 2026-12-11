#import "../e4.typ": *

= Operación, mantención y continuidad <operacion>

Este capítulo es para quien reciba el sistema. Parte del estado al cierre (@tab-alcance), y sus primeras tareas son las de prioridad alta de @tab-deuda.

== Plan de operación <plan-operacion>

#guia(
  criterio: [C10 · 6 % (KPI 2.2, 4.3). Destacado: «plan de operación con responsables, monitoreo, respaldos y manejo de incidentes». En desarrollo si es «una declaración de intenciones sin responsables ni procedimientos».],
  exige: [Plan de operación (enunciado §6, E4).],
  fuentes: [ADR-007 (respaldo de lo que persiste: `pg_dump` horario a R2); ADR-001 (riesgo residual: GitHub desactiva los workflows programados tras 60 días sin actividad en un repositorio público); PRD §15, C-3 (Supabase pausa el proyecto tras 7 días de baja actividad); PRD §13.3 (turnos de moderación); `.github/workflows/`.],
)

Casi todo corre solo: la purga y el respaldo en GitHub Actions, la API sin estado en Vercel y la base en Supabase. Necesitan personas la moderación, la revisión de cuotas y los incidentes. Los responsables son los del piloto, definidos por el equipo el 10-12-2026; los posteriores dependen de la transferencia (@continuidad).

#tabla([Tareas de operación])[
  #data-table(
    columns: (19%, 14%, 15%, 52%),
    header: ([Tarea], [Responsable], [Frecuencia], [Procedimiento y señal de alerta]),
    [Moderación de la cola], [C. Figueroa (turnos)], [Continua durante los turnos], [Abrir «Moderación» y revisar de la más antigua a la más nueva; rechazar fotos con rostros o patentes, spam y medicamentos con receta (RB-10). *Alerta*: mediana de espera mayor que 15 min en una semana (R-15)],
    [Monitoreo de cuotas (egress, almacenamiento)], [A. Bustos], [Semanal; tamaño de la base, diario (RNF-R-3)], [Revisar los paneles de uso de Supabase, Vercel y Cloudflare. *Alertas*: egress mayor que 3 GB al día 20 del mes (R-13); base sobre 100 MB (RNF-R-3); R2 sobre el 80 % del nivel gratuito (R-8); cualquier cobro distinto de US\$ 0 (R-10)],
    [Disponibilidad de la API], [J. San Martín], [Cada 5 min (RNF-D-1)], [Vigilar `GET /health`, que responde sin consultar la base; el monitor externo no está configurado (D-9). *Alerta*: `/health` distinto de 200 entre 08:00 y 22:00],
    [Respaldo y prueba de restauración], [M. Figueroa], [Cada hora; restauración de prueba pendiente (D-2)], [A los :17 el workflow copia `usuario`, `evento_emisor` y `categoria` a un bucket privado de R2 y borra las copias de más de 7 días (ADR-007). Revisar las ejecuciones y restaurar una copia en una base limpia con `db/respaldo/restaurar.sh`, cronometrándola contra el RTO de 30 min. *Alerta*: correo de GitHub si el workflow falla],
    [Purga de ofertas vencidas], [Automática; revisa M. Figueroa], [Cada 30 min (:17 y :47); cron diario de Vercel de respaldo], [Borra las ofertas vencidas o con 24 h desde su creación, en cualquier estado, con sus reportes, confirmaciones y foto, y los eventos de más de 90 días; registra solo conteos. *Alerta*: si una oferta sigue 40 min después de vencer, el workflow falla y GitHub envía un correo (estado: @tab-alcance)],
    [Migraciones en producción], [M. Figueroa], [Con cada release que traiga una migración], [Aplicar el `.sql` completo en Supabase antes de integrar el release `main → production` (ADR-009); verificar la tabla o columna y registrarla en `db/migrations/README.md`],
    [Despliegue y vuelta atrás], [J. San Martín (dueño de la cuenta de Vercel)], [Con cada release (ADR-009)], [Comprobar `/health` y la carga de la PWA después de cada despliegue. Si producción queda inutilizable, promover el despliegue anterior en el panel de Vercel y revertir el cambio en `main`],
    [Solicitudes de los titulares de datos], [A. Ibacache], [A pedido; respuesta en 30 días corridos o menos], [Acuse y respuesta por el correo de contacto del proyecto (no definido al cierre). La baja la hace la propia persona con su contraseña, desde `/cuenta`; una cuenta dada de baja sigue hasta 7 días en los respaldos],
  )
] <tab-operacion>

=== Manejo de incidentes

El procedimiento general es detectar, contener, restaurar el servicio, corregir por un pull request y anotar lo ocurrido con su fecha en el `quickstart` de la especificación afectada.

#tabla([Incidentes previstos y respuesta])[
  #data-table(
    columns: (19%, 19%, 50%, 12%),
    header: ([Incidente], [Cómo se detecta], [Respuesta], [Spec o ADR]),
    [Despliegue defectuoso], [`/health` o la PWA dejan de responder tras integrar], [Promover el despliegue anterior en Vercel, verificar `/health` y revertir en `main` por pull request; sin staging, lo riesgoso se prueba antes en local], [006],
    [Supabase pausa el proyecto], [Correo de aviso de Supabase; la API responde error al consultar], [Reactivarlo desde el panel. Prevención: la purga genera actividad cada 30 min, si corre con regularidad (C-3; D-18)], [ADR-001],
    [Cuota gratuita excedida], [Panel del proveedor o aviso por correo], [Vercel pausa la función hasta 30 días; Supabase da un período de gracia y luego restringe. Reducir el uso, pasar a Supabase Pro (US\$ 25/mes) o migrar con `docker-compose.yml` (R-10)], [ADR-001],
    [Pérdida o corrupción de la base], [Errores de la API o datos inconsistentes], [Restaurar la última copia en una base limpia con `db/respaldo/restaurar.sh`, apuntar `DATABASE_URL` a ella y redesplegar. Las ofertas no se recuperan (ADR-007)], [ADR-007; 009],
    [La purga no borra una foto], [Aviso en el registro del job; correo de GitHub si persiste], [La oferta ya es invisible. La foto se borra antes que la fila, así que la ejecución siguiente reintenta; a los 40 min de vencida, el workflow falla y llega el correo], [RF-10; 009],
    [Falla el workflow de purga y respaldo], [Correo de GitHub a quien modificó por última vez el `cron`], [Revisar el registro: si es un secreto, recargarlo; si es la API, tratarlo como despliegue defectuoso. Comprobar con `workflow_dispatch`; el cron diario de Vercel sigue purgando], [009],
    [Se agota la cuota de minutos de GitHub Actions], [Panel de facturación de GitHub; los workflows dejan de correr], [Purga, respaldo y CI se detienen hasta el mes siguiente; el cron de Vercel acota la vida de una oferta a unas 48 h. Mover la purga exige un ADR (N-1)], [009],
    [Contenido indebido publicado (rostros, patentes, contenido ilegal)], [Revisión del moderador o reporte de una persona], [Pendiente: se rechaza. Aprobada: un reporte por «Contenido inapropiado» la oculta y el moderador suspende o restaura], [008],
    [Bloqueo de las teselas de OpenStreetMap], [Tres errores seguidos de teselas en la PWA], [La PWA cambia sola a CARTO, con la atribución de OSM y de CARTO (`proveedorTeselas.ts`)], [R-6; 005],
    [Filtración de `JWT_SECRET` o de las claves de R2], [Revisión del repositorio o aviso de un proveedor], [Generar claves nuevas, cargarlas en Vercel y redesplegar (cambiar `JWT_SECRET` cierra todas las sesiones); revocar el token de R2. El aviso a los afectados según la Ley 21.719 no está definido], [006; @ciencia-2],
    [GitHub desactiva los workflows programados], [Aviso de GitHub; la purga y el respaldo dejan de correr], [Ocurre en repositorios públicos tras 60 días sin actividad; reactivarlos en la pestaña Actions], [ADR-001],
  )
] <tab-incidentes>

== Deuda técnica y mejoras priorizadas <deuda>

#guia(
  criterio: [C10 · 6 %: «deuda técnica declarada y mejoras priorizadas con esfuerzo estimado».],
  exige: [Deuda técnica declarada y mejoras priorizadas (enunciado §6, E4).],
  fuentes: [PRD §4.3 (fuera del MVP), §13.2 (preguntas abiertas); @limitaciones; issues abiertos; AGENTS.md, «Por definir» (protección de `main`, despliegue automático).],
)

*Alta*: incumple una restricción de la constitución o una ley vigente. *Media*: impide verificar u operar el sistema con seguridad. *Baja*: mejora sin riesgo inmediato. El esfuerzo es una estimación gruesa del equipo en horas-persona (escala de 1, 2, 4, 8, 16 o 24 h), no una medición: suma unas 166 h, sin las esperas de calendario; bajaría unas 6 h si D-4, D-8 y D-15 se hacen en una sola sesión con teléfonos, y D-10 subiría a unas 16 h si se reemplaza React Leaflet (@tab-licencias). D-6 depende de D-3 y D-18.

#tabla([Deuda técnica y mejoras priorizadas])[
  #data-table(
    columns: (6%, 38%, 9%, 8%, 39%),
    header: ([\#], [Elemento], [Prioridad], [Esfuerzo (h)], [Motivo]),
    [D-18], [Diagnosticar por qué la purga programada (:17 y :47) corre con huecos], [Alta], [8], [Hasta el cierre hubo 4 de las 89 ejecuciones esperadas, con huecos de casi 14 h y de casi 13 h, y uno de casi 17 h abierto al cierre (@tab-alcance). El `CRON_SECRET` del cron diario de Vercel quedó cargado el 10-12-2026: acota el atraso a unas 48 h en el peor caso, pero no garantiza el límite de 25 h, y falta observar una ejecución del cron],
    [D-1], [Respaldo en producción: bucket privado de R2 y secretos del workflow en GitHub], [Resuelta], [—], [Cargados el 10-12-2026: la copia sube al bucket privado en cada ejecución de los :17 y la retención de 7 días funciona. Su frecuencia real depende de D-18, y queda validarla (D-2)],
    [D-2], [Validar en producción la purga y el respaldo: copia real, restauración cronometrada contra el RTO de 30 min], [Alta], [4], [El RTO solo se probó en el CI sobre una base casi vacía],
    [D-3], [Completar la política de privacidad (en producción desde el PR \#50, con nueve marcadores por confirmar), redactar los términos y publicar ambos con un release], [Alta], [16], [La Ley 21.719 rige desde el 01-12-2026 y el registro exige aceptarlos],
    [D-4], [Recorrer en producción reportes, límite y suspensión], [Alta], [4], [Son RF Must; se recorrieron solo en local (10-12-2026) y su funcionamiento en producción no se ha observado],
    [D-5], [Proteger `main` con los dos trabajos del CI], [Media], [2], [Hoy se puede integrar con el CI en rojo. ADR-009, que se usó en los tres releases (PR \#35, \#45 y \#50), quedó aceptado el 10-12-2026],
    [D-6], [Validación de uso con 3 a 5 usuarios: tareas cronometradas y SUS], [Media], [24], [Sin ella no hay evidencia de RNF-U-2 ni RNF-U-4; el cuestionario breve del 09 y 10-12-2026 no la reemplaza],
    [D-7], [Mediciones pendientes: carga en producción, máquina limpia (RNF-P-1), OWASP ZAP (RNF-S-5)], [Media], [16], [Una carga sobre producción gasta cuota de egress de Supabase y debe acordarse antes],
    [D-8], [Probar la PWA instalable en Android e iPhone], [Media], [4], [La instalación solo se verificó en Chrome de escritorio],
    [D-9], [Monitor externo de `/health` (UptimeRobot)], [Media], [2], [RNF-D-1 no se puede verificar sin él],
    [D-10], [Avisos de terceros en el build y revisión de la licencia de react-leaflet], [Media], [2], [El archivo `LICENSE` (MIT) se agregó el 10-12-2026; el build no conserva los avisos de Leaflet ni de lucide-react (@licencias)],
    [D-17], [Decidir dónde corre la purga si la cuota de Actions o el atraso del cron no alcanzan (N-1, N-2)], [Media], [16], [Con el plan Pro, la purga y el respaldo usan la mitad de la cuota de Actions; el atraso de los `schedule` (D-18) es el problema. Cambiar de servicio exige ADR],
    [D-19], [Clave de API de CARTO y atribución visible en el mapa pequeño de «Publicar»], [Media], [4], [Los términos de CARTO conceden el uso gratuito a quien usa una clave @carto-basemap-terms y OSM exige la atribución @osm-tiles],
    [D-20], [Imágenes de Docker con un usuario sin privilegios (`USER`)], [Media], [2], [Los dos hallazgos altos de Semgrep (RNF-S-5); afecta la imagen de contingencia de R-10],
    [D-11], [Dirección propia para las fotos en lugar de `r2.dev`], [Media], [4], [Cloudflare recomienda `r2.dev` solo para desarrollo; un dominio propio tiene costo anual, contra la restricción de US\$ 0],
    [D-15], [Segundo y tercer release: RF-6, RF-8, RF-12, la baja de cuenta, «Mis publicaciones», el rediseño, el aviso de primera visita y la corrección del pin], [Baja], [4], [Publicados el 09 y el 10-12-2026 (PR \#45 y \#50). RF-8 se recorrió en local (10-12-2026); falta el recorrido con sesión en producción y en teléfonos],
    [D-12], [Límite de 60 consultas/min por IP en el mapa sin cuenta (RNF-S-6)], [Baja], [16], [Única protección de las lecturas anónimas tras ADR-006; no construido],
    [D-13], [Control de migraciones y migración automática antes de publicar la API], [Baja], [16], [Hoy se migra a mano],
    [D-14], [Sesión en cookie `HttpOnly` si la PWA y la API pasan a un mismo dominio], [Baja], [16], [El token en `localStorage` queda expuesto a un script inyectado],
    [D-16], [Contrato OpenAPI unificado y README del repositorio al día], [Baja], [4], [El contrato completo sigue pendiente y el README dice que la purga corre «cada hora»],
    [D-21], [Responder 503, y no 500, con `R2_ENDPOINT_URL` mal escrita], [Baja], [2], [El error ocurre al crear el cliente, fuera del bloque que lo traduce],
  )
] <tab-deuda>

== Documentación de traspaso <traspaso>

#guia(
  criterio: [C10 · 6 %: «documentación de traspaso completa: manuales de instalación y de usuario, licenciamiento declarado».],
  exige: [Manuales de instalación y de usuario, y condiciones de licenciamiento (enunciado §6, E4). Aquí se resume qué contiene cada uno y dónde está; los manuales van en los Anexos E y F, y las licencias en @licencias.],
  fuentes: [`README.md`; AGENTS.md, «Comandos»; `specs/006-despliegue-ci/quickstart.md`.],
)

El repositorio, privado y con acceso por invitación, contiene lo necesario para entender, instalar y cambiar el sistema.

#tabla([Documentos del repositorio: traspaso y respaldo de los datos del informe])[
  #data-table(
    columns: (34%, 66%),
    header: ([Documento], [Qué contiene]),
    [`README.md`], [Qué es el sistema, stack y estructura de carpetas],
    [`AGENTS.md`], [Restricciones no negociables, convenciones, comandos de instalación y prueba, direcciones de producción y variables],
    [`docs/prd/PRD.md`], [Fuente de verdad del producto: requisitos, reglas, modelo de datos, decisiones (§13), alcance final (§14.4) y registro de cambios (§15)],
    [`docs/adr/`], [ADR-001 a ADR-010, con disparador, alternativas y consecuencias],
    [`.specify/memory/constitution.md`], [Los seis principios que ninguna especificación puede contradecir],
    [`specs/001` a `specs/012`], [Especificación, decisiones, tareas y registro de validación por funcionalidad],
    [`specs/006-despliegue-ci/contracts/`], [`entornos.md` (matriz de variables por entorno) y `despliegue.md` (flujo, migraciones y vuelta atrás)],
    [`db/migrations/README.md`], [Procedimiento para aplicar migraciones y registro de lo aplicado en producción],
    [`specs/009-purga-respaldo/quickstart.md` y `db/respaldo/`], [Secretos de la purga y el respaldo, validación en producción y procedimiento de restauración de emergencia (`respaldar.sh`, `restaurar.sh`)],
    [`db/seeds/README.md`], [Carga de los datos sintéticos de demostración en la base local; prohíbe cargarlos en Supabase],
    [`docs/e1/`, `docs/e2/`, `docs/e3/`], [Entregas anteriores: la especificación de requisitos (SRS v1.0.0), la revisión preliminar de diseño con su guía y la revisión crítica de diseño],
    [`docs/poc/resultados.md` y `docs/poc/datos/`], [Resultados de la prueba de concepto de octubre de 2026 en teléfonos reales, con los datos crudos],
    [`docs/e5/mediciones-2026-12-09-local.md` y `docs/e5/scripts/`], [Registro de mediciones del sistema final del 09-12-2026 (pruebas, cobertura, carga, TLS, análisis estático) y los scripts para repetirlas],
    [`specs/README.md` y `docs/plan-desarrollo.md`], [Estado y backlog de las especificaciones al cierre; reparto del trabajo y contratos entre especificaciones],
  )
] <tab-traspaso>

Los manuales de instalación (#link(<anexo-instalacion>)[Anexo E]) y de usuario (#link(<anexo-usuario>)[Anexo F]) están en los anexos; ninguno se probó con una persona ajena al proyecto. Las licencias, con lo que falta resolver antes de distribuir (D-10, D-19), están en @tab-licencias.

== Plan de continuidad <continuidad>

#guia(
  criterio: [C10 · 6 %: «plan de continuidad coherente con los recursos supuestos en el escenario». R5-C6 pide además un «responsable identificado más allá del semestre».],
  exige: [Plan de continuidad para el escenario definido (enunciado §6, E4): quién mantiene el sistema después del semestre, con qué costo y qué pasa si se superan los niveles gratuitos.],
  fuentes: [@costo-operacion; SRS §7.3 y §7.4 (sustentabilidad); restricción _sustainability_ en @tab-restricciones.],
)

*Recursos supuestos.* Niveles gratuitos y, después del semestre, un mantenedor voluntario con unas 2 h por semana. Alcanzan para revisar cuotas y workflows (@tab-operacion), porque la purga y el respaldo no requieren intervención y la API no tiene estado, pero no para moderar en turnos: la moderación necesita personas en el horario del piloto.

*Responsable después del semestre.* El equipo decidió el 10-12-2026 transferir el sistema como proyecto de código abierto comunitario, como proponía el SRS. Al cierre no hay todavía una persona u organización que lo reciba ni que modere. La transferencia exige resolver antes D-10 (licencia) y la privacidad del repositorio, que hoy es privado.

*Cuentas y accesos.* El traspaso no es solo de código: las cuentas de los proveedores están a nombre de integrantes. La de Vercel es de J. San Martín (`specs/README.md`); el bucket de R2 lo creó D. Soto; las migraciones de producción las aplica M. Figueroa (`db/migrations/README.md`). La cuenta de Supabase y el repositorio de GitHub (`TheAmazingLife`) son de J. San Martín. Al traspasar, se invita a quien recibe como miembro o dueño en cada servicio, se generan claves nuevas (`JWT_SECRET`, `PURGA_TOKEN`, `CRON_SECRET`, los tokens de R2 de fotos y de respaldos y la contraseña de la base) y se retiran los accesos de quien sale.

*Si se superan los niveles gratuitos* (@costo-operacion), las salidas en orden son:

+ Bajar el consumo sin cambiar de proveedor: reducir el radio de búsqueda o la resolución de las fotos, o mantener el servicio solo en horario comercial.
+ Pasar al escenario de pago (Supabase Pro), y a un plan pagado de Vercel si el proyecto se monetiza.
+ Buscar patrocinio de un municipio o de una agrupación de comerciantes, o publicar el código para que otra comunidad lo aloje.
+ Migrar con `docker-compose.yml` a otro proveedor (R-10) o pasar al plan B, ALT-4.

*Riesgos de continuidad.* Además de los incidentes previstos (@tab-incidentes), la cuota de Actions depende del plan Pro de la cuenta de J. San Martín (@costo-operacion), y el subdominio `r2.dev` no está pensado para un piloto (D-11).

*Cierre del servicio.* Si la transferencia no encuentra a nadie que asuma la operación, el servicio se da de baja y se borran la base, el bucket de fotos y el de respaldos, en vez de dejarlo sin mantención con cuentas y correos guardados. Es la salida coherente con la minimización de datos, y el equipo la aceptó el 10-12-2026.
