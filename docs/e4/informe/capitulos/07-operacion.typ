#import "../e4.typ": *

= Operación, mantención y continuidad <operacion>

Este capítulo es para quien reciba el sistema: qué hay que hacer para mantenerlo en marcha, qué deuda deja el proyecto, dónde está la documentación para instalarlo y usarlo, y qué pasa después del semestre. Parte del estado de `main` al cierre: 8 de 12 RF Must construidos, y la purga, el respaldo y el control comunitario (specs 008 y 009) en construcción el día de la entrega (PRD §14.4; @implementacion).

== Plan de operación <plan-operacion>

#guia(
  criterio: [C10 · 6 % (KPI 2.2, 4.3). Destacado: «plan de operación con responsables, monitoreo, respaldos y manejo de incidentes». En desarrollo si es «una declaración de intenciones sin responsables ni procedimientos».],
  exige: [Plan de operación (enunciado §6, E4).],
  fuentes: [ADR-007 (respaldo de lo que persiste: `pg_dump` horario a R2); ADR-001 (riesgo residual: GitHub desactiva los workflows programados tras 60 días sin actividad en un repositorio público); PRD §15, C-3 (Supabase pausa el proyecto tras 7 días de baja actividad); PRD §13.3 (turnos de moderación); `.github/workflows/`.],
)

La operación está pensada para que casi todo corra solo: la purga y el respaldo desde GitHub Actions, la API sin estado en Vercel y la base sin administración en Supabase (PRD §9.2). Lo que necesita personas es la moderación, la revisión de cuotas y la respuesta a incidentes. Los responsables que el repositorio registra son los del semestre; los del piloto y los posteriores los define el equipo.

#tabla([Tareas de operación])[
  #data-table(
    columns: (22%, 18%, 16%, 44%),
    header: ([Tarea], [Responsable], [Frecuencia], [Procedimiento y señal de alerta]),
    [Moderación de la cola], [Integrantes del equipo, por turnos (PRD §13.3, P-1). Calendario: #pend(body: [Por confirmar (equipo)])], [Continua durante los turnos], [Abrir «Moderación» y revisar de la más antigua a la más nueva; rechazar fotos con rostros o patentes, spam evidente y medicamentos con receta (RB-10; spec 004). No hay aviso de ofertas pendientes (P-32): la espera depende de que alguien abra la cola. *Alerta*: mediana de espera mayor que 15 min en una semana (disparador de R-15; umbral propuesto, P-16)],
    [Monitoreo de cuotas (egress, almacenamiento)], [#pend(body: [Por confirmar (equipo)])], [Semanal; tamaño de la base, diario (RNF-R-3)], [Revisar los paneles de uso de Supabase (egress, tamaño de la base), Vercel (funciones) y Cloudflare (almacenamiento y operaciones de R2). *Alertas*: egress mayor que 3 GB al día 20 del mes (R-13); base sobre 100 MB (RNF-R-3); R2 sobre el 80 % del nivel gratuito (R-8); cualquier cobro distinto de US\$ 0 (R-10)],
    [Disponibilidad de la API], [#pend(body: [Por confirmar (equipo)])], [Cada 5 min (RNF-D-1)], [Vigilar `GET /health`, que responde sin consultar la base (spec 006, research D8). El monitor externo (UptimeRobot, RNF-D-1) no está configurado: quedó fuera de E3. *Alerta*: `/health` distinto de 200 entre 08:00 y 22:00],
    [Respaldo y prueba de restauración], [#pend(body: [Por confirmar (equipo)])], [Respaldo cada hora; restauración de prueba: #pend(body: [Por confirmar (equipo)])], [El workflow hace `pg_dump` de `usuario`, `evento_emisor` y `categoria` a un bucket privado de R2 con retención de 7 días (ADR-007; spec 009, FR-009 y FR-010). Revisar en GitHub Actions que las ejecuciones terminen bien y restaurar una copia en una base limpia para cronometrarla contra el RTO de 30 min (RNF-D-2). *Alerta*: dos fallos seguidos (propuesta, P-16). Estado: #pend(body: [Por confirmar (estado final 008/009)])],
    [Purga de ofertas vencidas], [Automática (GitHub Actions); revisión: #pend(body: [Por confirmar (equipo)])], [Cada 30 min (P-39)], [El workflow invoca el endpoint de purga, que borra las ofertas vencidas en cualquier estado con sus reportes, confirmaciones y foto, y los eventos de más de 90 días (spec 009). *Alerta*: tres fallos seguidos al borrar una misma foto (RF-10 EX-1). Mientras la purga no esté desplegada, las ofertas reales se borran a mano (PRD §15, C-15). Estado: #pend(body: [Por confirmar (estado final 008/009)])],
    [Migraciones en producción], [M. Figueroa (`db/migrations/README.md`)], [Con cada migración nueva], [Aplicar el `.sql` completo en el editor SQL de Supabase después de integrarlo, verificar la tabla o columna y registrar la fila en `db/migrations/README.md` (spec 006, contracts/despliegue.md)],
    [Despliegue y vuelta atrás], [J. San Martín, dueño de la cuenta de Vercel (`specs/README.md`)], [Con cada integración a `main`], [Comprobar `/health` y la carga de la PWA después de cada despliegue. Si producción queda inutilizable, promover el despliegue anterior en el panel de Vercel y revertir el cambio en `main` (spec 006, research D7)],
    [Solicitudes de los titulares de datos], [#pend(body: [Por confirmar (equipo)])], [A pedido; respuesta en 30 días corridos o menos], [Acuse y respuesta por el correo de contacto del proyecto; baja de cuenta y retiro inmediato de una foto a pedido (PRD §11; SRS §5.3). El correo de contacto no está definido (P-27): #pend(body: [Por confirmar (equipo)])],
  )
] <tab-operacion>

=== Manejo de incidentes

El procedimiento general es: detectar, contener, restaurar el servicio, corregir en el repositorio por un pull request y anotar lo ocurrido con su fecha en el `quickstart` de la especificación afectada, como se hizo con el registro del despliegue (spec 006, quickstart). Los incidentes previstos y su respuesta:

#tabla([Incidentes previstos y respuesta])[
  #data-table(
    columns: (22%, 22%, 40%, 16%),
    header: ([Incidente], [Cómo se detecta], [Respuesta], [Fuente]),
    [Despliegue defectuoso], [`/health` o la PWA dejan de responder tras integrar], [Promover el despliegue anterior en Vercel (PWA y API son independientes), verificar `/health` y revertir en `main` con un pull request. Sin entorno de staging, los cambios riesgosos se prueban antes en local], [Spec 006, research D6 y D7; contracts/despliegue.md],
    [Supabase pausa el proyecto], [Correo de aviso de Supabase; la API responde error al consultar], [Reactivar el proyecto desde el panel de Supabase (la restauración es manual). Prevención: el job horario de respaldo genera actividad real en la base (ADR-001; PRD §15, C-3)], [ADR-001, consecuencia 3],
    [Cuota gratuita excedida], [Panel del proveedor o aviso por correo], [En Vercel Hobby la función se pausa hasta 30 días; en Supabase hay un período de gracia y luego restricción. Reducir el uso o pasar a Supabase Pro (US\$ 25/mes) o migrar con el contenedor de `docker-compose.yml` (R-10)], [PRD §10.1, §12.1; ADR-001, fuentes],
    [Pérdida o corrupción de la base], [Errores de la API o datos inconsistentes], [Restaurar la copia más reciente en una base limpia, partiendo de `db/migrations/`. Las ofertas, reportes y confirmaciones no se recuperan: no se respaldan para cumplir la purga de 25 h (ADR-007). Procedimiento exacto: #pend(body: [Por confirmar (estado final 008/009)])], [ADR-007; spec 009, historia 2],
    [La purga no borra una foto], [Registro de la ejecución del workflow], [La oferta ya es invisible por el filtro de `expires_at`; el borrado se reintenta en la ejecución siguiente y al tercer fallo se alerta], [RF-10 EX-1; spec 009, FR-005],
    [Contenido indebido publicado (rostros, patentes, contenido ilegal)], [Revisión del moderador o aviso de una persona], [Si está pendiente, el moderador la rechaza. Si ya está aprobada, con la 008 un reporte por contenido inapropiado la oculta de inmediato (RB-5); sin la 008, la única vía es cambiar su estado en la base. Estado: #pend(body: [Por confirmar (estado final 008/009)])], [PRD §11, §13.5 (P-34); spec 008, FR-005],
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

La prioridad sigue un criterio fijo. *Alta*: incumple una restricción que la constitución declara no negociable o una ley vigente. *Media*: impide verificar el sistema u operarlo con seguridad. *Baja*: mejora sin riesgo inmediato. Entre las especificaciones de backlog, el orden por riesgo es 009, 008 y 010 (`specs/README.md`). El PRD §14.4 enumera las consecuencias que el informe debe declarar; todas están en la tabla. El esfuerzo en horas no se ha estimado: lo estima el equipo al planificar cada elemento.

#tabla([Deuda técnica y mejoras priorizadas])[
  #data-table(
    columns: (6%, 40%, 12%, 14%, 28%),
    header: ([\#], [Elemento], [Prioridad], [Esfuerzo (h)], [Motivo]),
    [D-1], [Purga física de ofertas, reportes, confirmaciones y fotos cada 30 min (RF-10; spec 009). #pend(body: [Por confirmar (estado final 008/009)])], [Alta], [#pend(body: [Por confirmar])], [Sin ella el límite de 25 h no se cumple: lo vencido se oculta, pero sus filas y fotos siguen (PRD §14.4; C-15; constitución IV)],
    [D-2], [Respaldo `pg_dump` horario a R2 y restauración cronometrada (RNF-D-2; spec 009). #pend(body: [Por confirmar (estado final 008/009)])], [Alta], [#pend(body: [Por confirmar])], [Supabase Free no respalda; sin copia, una falla pierde las cuentas (ADR-001; R-14)],
    [D-3], [Texto de la política de privacidad y de los términos], [Alta], [#pend(body: [Por confirmar])], [`apps/web/src/paginas/Privacidad.tsx` y `Terminos.tsx` muestran «Texto por redactar.» y la Ley 21.719 rige desde el 01-12-2026 (PRD §14.4, §11)],
    [D-4], [Reportes y ocultamiento, límite de publicaciones, advertencias y suspensión (RF-9, RF-11, RF-13; spec 008). #pend(body: [Por confirmar (estado final 008/009)])], [Alta], [#pend(body: [Por confirmar])], [Son Must del SRS (C-17). Sin RF-11 una cuenta puede publicar sin tope (@ciencia-2)],
    [D-5], [Protección de `main` con los dos trabajos del CI y comprobación de que Vercel despliega toda integración (T015, T016, T032 de la 006)], [Media], [#pend(body: [Por confirmar])], [Hoy se puede integrar con el CI en rojo; con el repositorio privado, Vercel Hobby puede no desplegar las integraciones de quien no es dueño de la cuenta (AGENTS.md; spec 006, research D12 y D13)],
    [D-6], [Datos sintéticos en `db/seeds/` y validación con 3 a 5 usuarios], [Media], [#pend(body: [Por confirmar])], [`db/seeds/` solo tiene `.gitkeep`; sin datos no se miden CI-1 ni RNF-R-1, y sin la validación no hay evidencia de RNF-U-2 ni RNF-U-4 (PRD §14.4)],
    [D-7], [Mediciones pendientes: cobertura de la API con base de datos, carga k6 (RNF-R-1), tiempo de despliegue (RNF-P-3), arranque local en máquina limpia (RNF-P-1) y CI-1 con y sin índice], [Media], [#pend(body: [Por confirmar])], [La medición del 09-12-2026 corrió sin base de datos: 99 de 158 pruebas de la API quedaron omitidas y su cobertura no representa la del CI (@medicion-rnf)],
    [D-8], [Instalabilidad de la PWA: íconos en el manifiesto y service worker], [Media], [#pend(body: [Por confirmar])], [Por inspección del 09-12-2026, no verificada en un navegador: el manifiesto tiene `"icons": []` y `/sw.js` devuelve el HTML de la aplicación, sin service worker registrado. Probablemente no se puede instalar en la pantalla de inicio],
    [D-9], [Monitor externo de `/health` (UptimeRobot)], [Media], [#pend(body: [Por confirmar])], [RNF-D-1 no se puede verificar sin él (spec 006, research D8)],
    [D-10], [Archivo `LICENSE` en el repositorio y revisión de la licencia de react-leaflet], [Media], [#pend(body: [Por confirmar])], [El PRD §11 declara el código bajo MIT, pero el repositorio no tiene archivo de licencia; react-leaflet usa Hippocratic 2.1, que no está en el inventario del PRD (@licencias-dependencias)],
    [D-11], [Dirección propia para las fotos en lugar de `r2.dev`], [Media], [#pend(body: [Por confirmar])], [Cloudflare recomienda `r2.dev` solo para desarrollo y le aplica un límite de tasa (spec 006, research D5; contracts/despliegue.md)],
    [D-12], [Límite de 60 consultas/min por IP en el mapa sin cuenta (RNF-S-6)], [Baja], [#pend(body: [Por confirmar])], [Adoptado en ADR-003 para después de E3; no construido (P-15)],
    [D-13], [Tabla de control de migraciones y migración automática antes de publicar la API], [Baja], [#pend(body: [Por confirmar])], [Hoy se migra a mano y el orden «migrar, verificar, publicar» no está garantizado (`db/migrations/README.md`; spec 006, research D4)],
    [D-14], [Sesión en cookie `HttpOnly` si la PWA y la API pasan a un mismo dominio], [Baja], [#pend(body: [Por confirmar])], [El token en `localStorage` queda expuesto a un script inyectado (spec 001, research D3)],
    [D-15], [Filtros, confirmación «Sigue disponible» y búsqueda por texto (RF-6, RF-8, RF-12; spec 010)], [Baja], [#pend(body: [Por confirmar])], [Should; el sprint 3 no se ejecutó (PRD §4.3, §14.4)],
    [D-16], [Contrato OpenAPI completo y README del repositorio al día], [Baja], [#pend(body: [Por confirmar])], [El contrato completo sigue pendiente (PRD §9.3). El `README.md` dice que no hay requisitos implementados y que la purga corre «cada hora», cuando lo decidido es cada 30 min (P-39)],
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
    [`docs/adr/`], [ADR-001 a ADR-008, con disparador, alternativas y consecuencias],
    [`.specify/memory/constitution.md`], [Los seis principios que ninguna especificación puede contradecir],
    [`specs/001` a `specs/010`], [Especificación, decisiones (`research.md`), tareas y registro de validación (`quickstart.md`) por funcionalidad],
    [`specs/006-despliegue-ci/contracts/`], [`entornos.md` (matriz de variables por entorno) y `despliegue.md` (flujo, migraciones y vuelta atrás)],
    [`db/migrations/README.md`], [Procedimiento para aplicar migraciones y registro de lo aplicado en producción],
  )
] <tab-traspaso>

Los manuales están en los anexos y se escribieron con los comandos de AGENTS.md y los textos reales de la PWA:

- *Manual de instalación* (@anexo-instalacion): requisitos (Python 3.12, Node 22 y Docker); entorno local completo con `docker compose up --build`; API y PWA para desarrollo, con lint y pruebas; asignación del rol de moderador con una sentencia SQL, porque no hay pantalla para hacerlo; y despliegue en producción en el orden base de datos, bucket de fotos, API y PWA, con las variables de cada entorno (@tab-variables) y la verificación del `quickstart` de la 006. Lo que falta para completarlo es el paso de la purga y el respaldo: secretos de GitHub Actions y workflow de la 009, #pend(body: [Por confirmar (estado final 008/009)]).
- *Manual de usuario* (@anexo-usuario): uso por perfil, con los nombres de botones y pantallas de la PWA: explorar el mapa, la lista y la ficha sin cuenta; crear cuenta e ingresar; publicar en tres pasos (foto, ubicación y datos) hasta «Tu oferta está en revisión»; y moderar la cola. Reportar depende de la 008.

Ninguno se ha probado con una persona que no participó en el proyecto, como pide el `quickstart` de la 006 (pasos 3.4 y 4.1): #pend(body: [Por confirmar (equipo): prueba del manual de instalación por una persona ajena al equipo]). El tiempo del primer arranque local en una máquina limpia, frente a la meta de 15 min de RNF-P-1, no se midió: la medición del 09-12-2026 se hizo en una máquina sin Docker, #pend(body: [Por confirmar (medición)]).

=== Licencias de dependencias y datos <licencias-dependencias>

La @licencias trata las condiciones de servicio de los proveedores. Esta sección inventaria las licencias de las bibliotecas y de los datos del mapa. Las de la PWA salen del campo `license` de `apps/web/package-lock.json`; las de la API, de los metadatos de los paquetes instalados en el entorno virtual de desarrollo el 09-12-2026, porque `requirements.txt` fija rangos y no versiones. En producción la PWA usa 17 paquetes (directos y transitivos, sin los de desarrollo): 12 con MIT, 2 con Hippocratic 2.1 (react-leaflet y su núcleo), 1 con BSD-2-Clause, 1 con ISC y 1 con OFL-1.1.

#tabla([Licencias de las dependencias directas y de los datos])[
  #data-table(
    columns: (27%, 13%, 18%, 42%),
    header: ([Componente], [Versión], [Licencia], [Obligación y cómo se cumple]),
    [React, React DOM, React Router], [18.3.1; 6.30.6], [MIT], [Conservar el aviso de copyright y la licencia al distribuir; el paquete de la PWA se distribuye a cada navegador. Cómo se conservan los avisos en el build: #pend(body: [Por confirmar (equipo)])],
    [Leaflet], [1.9.4], [BSD-2-Clause], [Igual que MIT; el mapa muestra el crédito de Leaflet],
    [Leaflet.markercluster], [1.5.3], [MIT], [Igual que MIT],
    [react-leaflet], [4.2.1], [Hippocratic 2.1], [Permite el uso con condiciones ligadas al respeto de los derechos humanos; no es una licencia de código abierto aprobada por la OSI y el PRD §11 no la lista. Revisión de compatibilidad con la licencia del proyecto: #pend(body: [Por confirmar (equipo)])],
    [lucide-react], [1.73.0], [ISC], [Igual que MIT],
    [Inter (`@fontsource-variable/inter`)], [5.3.0], [OFL-1.1], [La fuente se puede incrustar y distribuir; no se puede vender sola],
    [Tailwind CSS, Vite, Vitest, ESLint], [4.3.5; 5.4.21; 2.1.9; 9.39.5], [MIT], [Herramientas de desarrollo y build],
    [TypeScript], [5.9.3], [Apache-2.0], [Herramienta de desarrollo; no se distribuye],
    [FastAPI, Pydantic Settings, PyJWT, argon2-cffi], [0.163.1; 2.16.3; 2.15.1; 25.1.0], [MIT], [La API corre como servicio y no se distribuye],
    [psycopg (`psycopg[binary]`)], [3.3.9], [LGPL-3.0], [Se usa sin modificar, como biblioteca. Las obligaciones de la LGPL se activan al distribuir el programa o una versión modificada de la biblioteca; la API no se distribuye],
    [boto3, python-multipart], [1.44.4; 0.0.34], [Apache-2.0], [Conservar la licencia y los avisos si se distribuye],
    [email-validator], [2.4.0], [Unlicense], [Dominio público; sin obligaciones],
    [uvicorn (solo local y contenedor)], [0.54.0], [BSD-3-Clause], [Igual que BSD-2, más no usar el nombre de los autores para promocionar],
    [PostgreSQL y PostGIS], [17; 3.3.7 y 3.5], [PostgreSQL; GPL-2.0 (PRD §11)], [Corren como servicio (Supabase o contenedor); el proyecto no los modifica ni los distribuye],
    [Datos de OpenStreetMap], [—], [ODbL 1.0 @osm-odbl], [Atribuir a los colaboradores de OpenStreetMap: el mapa muestra «© colaboradores de OpenStreetMap» con enlace a la página de derechos (`apps/web/src/mapa/proveedorTeselas.ts`). Las teselas del servidor de OSM se usan según su política de uso @osm-tiles, con CARTO como respaldo (R-6)],
    [Teselas de CARTO], [—], [Condiciones de CARTO], [Se muestra la atribución de OSM y de CARTO. Condiciones de uso gratuito para el piloto: por confirmar (spec 005, research D9)],
    [Código de RadarOfertas], [—], [MIT (PRD §11)], [El repositorio no tiene archivo `LICENSE` (D-10 en @tab-deuda)],
  )
] <tab-licencias-dependencias>

== Plan de continuidad <continuidad>

#guia(
  criterio: [C10 · 6 %: «plan de continuidad coherente con los recursos supuestos en el escenario». R5-C6 pide además un «responsable identificado más allá del semestre».],
  exige: [Plan de continuidad para el escenario definido (enunciado §6, E4): quién mantiene el sistema después del semestre, con qué costo y qué pasa si se superan los niveles gratuitos.],
  fuentes: [@costo-operacion; SRS §7.3 y §7.4 (sustentabilidad); restricción _sustainability_ en @tab-restricciones.],
)

*Recursos supuestos.* El escenario supone infraestructura en niveles gratuitos y, después del semestre, un mantenedor voluntario con unas 2 h por semana (SRS §2.3; PRD §2.1 y §13.1). El diseño está hecho para ese supuesto: la purga y el respaldo no requieren intervención (restricción de sustentabilidad, @tab-restricciones), la API no tiene estado y el entorno local se levanta sin cuentas en la nube (RNF-P-1). Con 2 h semanales alcanza para revisar cuotas y ejecuciones de los workflows (@tab-operacion); no alcanza para moderar en turnos. La moderación necesita personas disponibles en el horario del piloto, y el PRD la deja en manos del equipo (P-1).

*Responsable después del semestre.* #pend(body: [Por confirmar (equipo): persona u organización que mantiene el sistema después del semestre, y quién modera]). El SRS proponía transferirlo como proyecto de código abierto comunitario (SRS §7.3), lo que exige resolver antes D-10 (licencia) y la privacidad del repositorio (P-21).

*Cuentas y accesos.* El traspaso no es solo de código: las cuentas de los proveedores están a nombre de integrantes. La de Vercel es de J. San Martín (`specs/README.md`); el bucket de R2 lo creó D. Soto (spec 006, T009); las migraciones de producción las aplica M. Figueroa (`db/migrations/README.md`). Dueños de la cuenta de Supabase y del repositorio, y procedimiento de traspaso: #pend(body: [Por confirmar (equipo)]). Al traspasar, se invita a quien recibe como miembro o dueño en cada servicio, se generan claves nuevas (`JWT_SECRET`, token de R2, contraseña de la base) y se retiran los accesos de quien sale.

*Costo y qué pasa si se superan los niveles gratuitos.* Mientras el uso quede bajo las cuotas, el costo de operación es US\$ 0 al mes (@costo-operacion). El dimensionamiento deja holgura: egress medido en 13 % de la cuota de Supabase y fotos vivas del orden de 75 MB frente a 10 GB de R2 (@dimensionamiento). Si una cuota se supera, las salidas en orden son:

+ Bajar el consumo sin cambiar de proveedor: reducir el radio de búsqueda o la resolución de las fotos, o mantener el servicio solo en horario comercial (SRS §7.4).
+ Pasar a Supabase Pro, US\$ 25 al mes, que además trae respaldos diarios de 7 días y quita la pausa por inactividad (PRD §12.1 y §15, nota de cifras). Vercel Hobby es solo para uso no comercial: si el proyecto se monetiza, necesita un plan pagado (PRD §10.1).
+ Buscar patrocinio de un municipio o de una agrupación de comerciantes, o publicar el código para que otra comunidad lo aloje (SRS §7.4).
+ Migrar con el contenedor de `docker-compose.yml` a otro proveedor, sin cambiar el código de la API (R-10), o pasar a la alternativa de respaldo ALT-4, un monolito en Oracle Always Free (PRD §9.1).

*Riesgos de continuidad propios de los niveles gratuitos.* Supabase pausa el proyecto tras 7 días de baja actividad; lo evita el job horario de respaldo, que depende de la 009 (ADR-001; C-3). Si el repositorio se hace público, GitHub desactiva los workflows programados tras 60 días sin actividad y la purga dejaría de correr (ADR-001). El subdominio `r2.dev` no está pensado para un piloto (D-11). Y la Ley 21.719, vigente desde el 01-12-2026, exige publicar la política de privacidad antes de seguir operando con usuarios reales (D-3; PRD §11).

*Cierre del servicio.* Si nadie asume la operación, la salida coherente con la minimización de datos es dar de baja el servicio y borrar la base, el bucket de fotos y el de respaldos, en vez de dejarlo sin mantención con cuentas y correos guardados. Es una propuesta de este informe; la decisión es del equipo: #pend(body: [Por confirmar (equipo)]).
