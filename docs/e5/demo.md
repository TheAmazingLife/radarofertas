# Guion de la demostración en vivo (E5)

La demo vale el 25 % de la defensa y **un nivel 1 en ella reprueba el proyecto** (rúbrica R5-C4; enunciado §7.2). Las reglas del enunciado (§6, E5) que la gobiernan:

1. Se demuestra el sistema real en ejecución. Un video, una captura animada o una maqueta no cuentan, salvo una contingencia mayor ajena al equipo **autorizada por el docente antes de empezar la sesión**.
2. El flujo principal va de extremo a extremo, desde el ingreso del usuario hasta el resultado, con persistencia real.
3. Los datos son sintéticos y quedan **cargados y verificados antes** de la sesión.
4. Hay plan de respaldo: entorno local además del remoto, y un video de contingencia. El respaldo no exime de la demo en vivo.

Duración: **4:00** (bloque 3 del [guion](guion.md)).

## Flujo que se demuestra

Ingresar → fotografiar → ubicar → publicar (queda pendiente) → el moderador aprueba → aparece en el mapa → ficha y ruta al local → *(si va a tiempo)* reportar una oferta y que el moderador la revise.

Requisitos que recorre: RF-14, RF-1, RF-2, RF-3, RF-15, RF-4 y RF-7, y RF-9 en el tramo opcional (PRD §4.2). RF-5 (lista) se nombra sin abrirla para ganar tiempo. RF-10, RF-11 y RF-13 están en producción desde el primer release (PR #35, 09-12-2026) pero no caben en 4 minutos: van a las preguntas ([`preguntas.md`](preguntas.md), 23, 28 y 36).

## Qué entorno es el principal

| | Producción | Local |
|---|---|---|
| PWA | `https://radarofertas-web.vercel.app` | `http://localhost:5173` |
| API | `https://radarofertas-api.vercel.app` (`/health`) | `http://localhost:8000` (`/health`) |
| Base de datos | Supabase (São Paulo) | PostGIS en Docker (`docker compose up --build`) |
| Fotos | Cloudflare R2 | Disco del contenedor de la API |
| Datos de la demo | Cargados a mano por la PWA (el seed **no** se carga en producción) | `db/seeds/demo.sql` y `db/seeds/fotos/` |
| Fuente | `specs/006-despliegue-ci/quickstart.md`, registro del 17-11-2026 | `docker-compose.yml`, `db/seeds/README.md` |

**Producción tiene todo el código de `main` desde tres releases** (Informe E4 §1.3; `specs/006-despliegue-ci/quickstart.md`, registro), que integra el dueño de la cuenta de Vercel, J. San Martín (ADR-009, aceptado el 10-12-2026):

- **Primero** (PR #35, 09-12-2026): la 007, la 008, la 009 y la PWA instalable, con la `0004` aplicada antes en Supabase. La primera purga, a mano, borró 7 ofertas vencidas y sus 7 fotos.
- **Segundo** (PR #45, 09-12-2026): RF-8 «Sigue disponible», la baja de cuenta, Mis publicaciones y el rediseño con los filtros (RF-6) y la búsqueda (RF-12). Vercel lo limitó por el cupo diario de Hobby y se relanzó a mano.
- **Tercero** (PR #50, 10-12-2026): la política de privacidad (con nueve datos por completar), el **aviso de primera visita** en el mapa y la corrección del pin, que ya no se descentra al tocarlo.

Producción y local muestran el mismo aspecto, y el guion de abajo usa sus rótulos. En producción solo hubo una prueba de humo sin sesión: confirmar, la baja, Mis publicaciones, los reportes, el límite y la suspensión no se han recorrido con sesión allí (D-4 y D-15), así que hay que ensayarlos antes de mostrarlos. En local, la 008 y RF-8 se recorrieron el 10-12-2026 con un navegador automatizado que emula un teléfono: 13 de 13 pasos cumplen (`docs/e4/mediciones/recorridos-008-010/resultado.md`).

**El aviso de primera visita aparece en cualquier navegador que no lo haya cerrado antes**, encima del mapa. En los tres dispositivos de la demo se cierra antes de empezar marcando «No volver a mostrar»; si no se marca, vuelve en la siguiente visita. En una ventana privada nueva vuelve a aparecer.

Si un despliegue queda limitado por el cupo de Vercel Hobby ("Deployment rate limited"), se relanza desde el panel de Vercel o con su API, sin otro PR.

Regla para decidir, el día anterior:

- **Producción es el entorno principal solo si** el guion completo se ensayó ahí al menos una vez. Los tres releases ya están (ver arriba).
- **Si no**, la demo se hace en el entorno local con el seed, y se dice al empezar, sin rodeos: "El ensayo en producción no alcanzó a quedar hecho; les mostramos el mismo código de `main` corriendo en local, con PostgreSQL y PostGIS." Es el sistema real en ejecución, pero el equipo debe saber que la comisión puede valorar menos una demo sin producción; no se oculta.

En cualquiera de los dos casos el otro entorno queda listo como respaldo. Si el principal es el local, el respaldo es el local en un segundo computador (ver "Plan de respaldo").

## Cuentas de la demo

| Cuenta | Rol | Quién la usa | Dónde |
|---|---|---|---|
| `publicador@example.com` | `usuario` | J. San Martín | Teléfono proyectado (o computador, en local) |
| `moderador@example.com` | `moderador` | A. Ibacache | Computador del moderador |
| `explorador@example.com` | `usuario` | C. Figueroa | Tercer dispositivo, o ventana privada |

**En local** son las cuentas del seed. La contraseña de prueba está en `db/seeds/README.md`: no se copia a las láminas, al guion ni al chat de la sesión, y se escribe con el campo oculto (no activar "mostrar contraseña").

**En producción nunca se crean esas tres cuentas con la contraseña del seed**: está publicada en el repositorio y cualquiera podría entrar como moderador. Se crean cuentas equivalentes con contraseñas propias, guardadas en el gestor de contraseñas del equipo (**por confirmar** cuál), y el rol de moderador se asigna por SQL en el editor de Supabase (la PWA no tiene pantalla para esto; `specs/004-cola-aprobacion/quickstart.md`, paso 3):

```sql
update usuario set rol = 'moderador' where email = '<correo de la cuenta moderadora>';
```

El rol se lee al restablecer la sesión: recargar la PWA o cerrar sesión y volver a entrar.

Las tres cuentas se dejan con la sesión iniciada antes de empezar (la sesión dura 7 días, P-10), así que el paso 1 es solo mostrar que quien publica está identificado. La sesión se guarda en el navegador, por origen: dos cuentas en el mismo computador necesitan otro perfil del navegador o una ventana privada.

Todas las ofertas del seed son de `publicador@example.com`. Por eso el reporte del paso 10 lo hace `explorador@example.com`.

## Datos sintéticos

### En local: el seed

`db/seeds/demo.sql` trae 3 cuentas, 20 ofertas aprobadas en las 7 categorías y 3 pendientes; las fotos están en `db/seeds/fotos/` y hay que copiarlas al contenedor de la API (`db/seeds/README.md`). Los locales y los precios son inventados y las fotos, generadas sin personas ni marcas.

```bash
docker compose up -d db
```

```bash
docker compose exec -T db psql -U radar -d radarofertas -v ON_ERROR_STOP=1 < db/seeds/demo.sql
```

```bash
docker compose exec api mkdir -p /tmp/radarofertas-fotos
```

```bash
docker compose cp db/seeds/fotos/. api:/tmp/radarofertas-fotos/
```

Lo que hay que saber del seed para la demo:

| Hecho | Consecuencia en la demo |
|---|---|
| Las fechas son relativas a la carga: cada oferta "se publicó" entre 8 min y 23 h antes y vence 24 h después de publicada | Cargarlo **unos 30 minutos antes** de la demo. Recargarlo es volver a correr el mismo comando |
| La oferta de la Pastelería Rincón Dulce vence unos 50 min después de la carga, a propósito | Cargando 30 min antes, su ficha muestra que le quedan pocos minutos; si se carga antes de 50 min, ya no aparece. Sirve como ejemplo de vencimiento si preguntan |
| El mapa consulta 5 km a la redonda (`RADIO_POR_DEFECTO_KM`). Desde el rediseño (PR #42) hay selector de radio de 1, 3, 5 y 10 km y filtro por categoría, también en producción desde el segundo release (PR #45, 09-12-2026) | Desde Concepción centro o el campus se ven las 8 ofertas del centro y las 6 del Barrio Universitario. Las de Las Higueras y Talcahuano no aparecen: Talcahuano solo se ve consultando desde allá |
| Hay 3 ofertas pendientes (una ferretería, una verdulería y un minimarket) | La cola del moderador no está vacía: la oferta publicada en vivo queda al final, porque la cola va de la más antigua a la más nueva |
| Si el navegador del computador no da la ubicación, el mapa se centra en la Plaza de la Independencia (RF-2 EX-1) | Desde ahí se ven las mismas ofertas del centro y del Barrio Universitario |

### En producción: por la PWA

El seed no se carga en producción (`db/seeds/README.md`). Para que el mapa no esté vacío (R-3), el equipo publica y aprueba ofertas sintéticas con las cuentas de producción, **la mañana de la defensa**, porque viven 24 h:

| Qué | Cuánto | Cómo |
|---|---|---|
| Ofertas aprobadas cerca del lugar de la defensa | 8 a 10, a menos de 1 km, en al menos 4 categorías, 3 o más a menos de 50 m entre sí para que se vea un clúster (RF-4) | Publicar con la cuenta publicadora y aprobar con la moderadora |
| Fotos | Carteles **impresos por el equipo**, con productos y precios inventados; o las fotos de `db/seeds/fotos/` elegidas desde el selector de archivos | Nunca una góndola real: sin rostros, patentes, locales ni precios reales |
| 1 o 2 ofertas pendientes | Para que la cola no esté vacía | Publicarlas sin aprobar |

Con el límite de RF-11 ya en `main`, una cuenta publica como máximo 3 ofertas cada 10 min: en producción rige desde el release #35, así que la carga de 8 a 10 ofertas toma al menos 30 minutos con una sola cuenta.

### Cartel del paso en vivo

Un cartel impreso, distinto de los cargados, con un producto y precio inventados (por ejemplo "Protector solar 2x1 · $4.990"). Si la demo es en local, en un computador sin cámara, la foto se elige desde el selector de archivos (RF-1 FA-1): llevar la foto del cartel en el escritorio.

## Guion paso a paso

Tiempos acumulados desde que se muestra la lámina 9. Lo que va entre comillas es la idea a decir, no un libreto.

| # | Tiempo | Quién | Acción | Qué se dice | Qué debe verse |
|---|---|---|---|---|---|
| 0 | 0:00–0:10 | J. San Martín | Mostrar la PWA en el mapa, en el dispositivo de quien publica (el aviso de primera visita ya cerrado) | "Sin cuenta ya se ven las ofertas cercanas, con su foto y su categoría." | Mapa con las ofertas sintéticas |
| 1 | 0:10–0:20 | J. San Martín | Mostrar que la sesión de `publicador` está iniciada | "Para publicar sí se necesita cuenta; solo guardamos el correo y el hash de la contraseña." | Sesión iniciada |
| 2 | 0:20–0:50 | J. San Martín | "Publicar una oferta" → fotografiar el cartel impreso (o elegir su foto) | "La foto se comprime y se le borra la ubicación aquí, en el dispositivo, antes de subirla." | Vista previa: "¿Se lee bien la rebaja?" |
| 3 | 0:50–1:10 | J. San Martín | Paso de ubicación: el pin parte en el GPS; si la precisión es mala, arrastrarlo y "Confirmar ubicación" | "Si el GPS no es preciso, se ajusta el pin a mano." | Pin en el lugar |
| 4 | 1:10–1:35 | J. San Martín | Descripción, categoría y "Publicar" (tercer paso del rediseño; antes del PR #42 decía "Publicar la rebaja") | "No aparece todavía: queda pendiente hasta que un moderador la revise." | "Tu oferta está en revisión" |
| 5 | 1:35–1:45 | — | Cambiar la pantalla al computador del moderador | — | — |
| 6 | 1:45–2:20 | A. Ibacache | "Moderación": la cola tiene las pendientes del seed y, al final, la recién publicada. Aprobarla | "El moderador revisa la foto: si tiene rostros o patentes, la rechaza. Esta la apruebo." | La oferta sale de la cola |
| 7 | 2:20–2:30 | — | Cambiar a la pantalla de `explorador` | — | — |
| 8 | 2:30–2:55 | C. Figueroa | En el mapa, "Recargar": aparece la oferta; abrir un clúster | "Recién aprobada, aparece. Las respuestas no usan caché, por eso basta con recargar. La lista por cercanía muestra lo mismo, ordenado con Haversine." | Marcador nuevo; clúster que se abre |
| 9 | 2:55–3:15 | C. Figueroa | Tocar la oferta: ficha con "hace … min" y "quedan … h"; "Ir al local" | "La ficha dice cuánto le queda; 'Ir al local' abre la app de navegación." | Ficha y la app de mapas con el destino |
| 10 | 3:15–3:35 | C. Figueroa | *Opcional.* Volver, abrir la ficha de otra oferta del seed (por ejemplo la librería del centro), "Reportar esta oferta" → "Contenido inapropiado" → "Enviar reporte" | "Si alguien ve algo inapropiado, lo reporta y la oferta se oculta de inmediato." | "Gracias. Tu reporte quedó registrado y la oferta dejó de mostrarse." |
| 11 | 3:35–3:55 | A. Ibacache | *Opcional.* En la moderación, "Ocultas por contenido inapropiado" → "Restaurar" | "Ocultar es automático; suspender a quien publicó no: lo decide un moderador. Esta era falsa alarma: la restauro." | "Listo: la oferta volvió al mapa." |
| 12 | 3:55–4:00 | C. Figueroa | Cerrar | "Ese es el flujo completo, con los datos guardados en PostgreSQL." | — |

**Punto de control:** si a las 3:15 la ficha no terminó, se saltan los pasos 10 y 11 y se cierra con el paso 12.

**Los pasos 10 y 11 solo entran si se ensayaron en el entorno principal.** La 008 se recorrió en local el 10-12-2026 y sus pasos cumplen, pero en producción no se ha recorrido (D-4): si el principal es producción, hay que ensayarlos ahí. Si en el ensayo fallan, se sacan del guion. Después de restaurar, la oferta reportada vuelve a estar visible y el estado de los datos queda como antes.

## Antes de la sesión

| Cuándo | Qué | Responsable |
|---|---|---|
| Día anterior | Comprobar que producción responde (`/health`) y decidir el entorno principal con la regla de arriba. Si se quiere mostrar «Sigue disponible», ensayarlo antes con sesión en producción | J. San Martín (dueño de la cuenta de Vercel) |
| Día anterior | Docker instalado en el computador de respaldo y respaldo local ensayado de punta a punta (ver "Requisito previo") | M. Figueroa, o quien tenga Docker |
| Día anterior | Cuentas de producción creadas, con rol de moderador y credenciales en el gestor del equipo | A. Ibacache |
| Día anterior | Aviso de primera visita cerrado con «No volver a mostrar» en los tres navegadores de la demo y en los del respaldo | Quien maneja cada dispositivo |
| Día anterior | Ensayo de los pasos 10 y 11 en el entorno principal; si fallan, sacarlos | C. Figueroa y A. Ibacache |
| Día anterior | Video de contingencia grabado y copiado en dos dispositivos (checklist abajo) | **Por asignar** |
| Día anterior | Cartel del paso en vivo impreso, y su foto en el escritorio del computador de respaldo | **Por asignar** |
| Mañana de la defensa | Ofertas sintéticas publicadas y aprobadas en producción (si es el principal) | J. San Martín y A. Ibacache |
| 1 h antes | Entorno local arriba (`docker compose up --build`); `http://localhost:8000/health` responde 200 | M. Figueroa |
| 30 min antes | Seed cargado en local y fotos copiadas; el mapa local muestra las ofertas; las tres sesiones iniciadas | M. Figueroa |
| 30 min antes | `GET /health` de producción responde 200 y el mapa muestra las ofertas cargadas | C. Figueroa |
| 30 min antes | Dispositivo de quien publica: batería sobre 80 %, datos móviles (no depender del wifi de la sala), permisos de cámara y ubicación concedidos, brillo alto, notificaciones silenciadas | J. San Martín |
| 30 min antes | Proyección probada con el proyector de la sala (cable o aplicación; **por confirmar** cuál) | J. San Martín |
| 15 min antes | Una visita al mapa de producción para sacar del frío a la API (la primera respuesta tras inactividad puede tardar hasta 3 s, RNF-R-4) | C. Figueroa |

## Plan de respaldo

### Requisito previo: un computador con Docker y el respaldo ensayado

**Docker no está instalado en la máquina del dueño del repositorio** (`docker: command not found`; `mediciones-2026-12-09.md`). En cambio, el 09 y el 10-12-2026 el entorno local corrió en un computador con Fedora y Podman sin root, en lugar de Docker: la base con la imagen de PostGIS del `docker-compose.yml`, la API y la PWA, con el seed cargado (`mediciones-2026-12-09-local.md`; `docs/e4/mediciones/recorridos-008-010/`, que trae `reset.sh` para levantar la base, el seed y la API). Ese computador es el candidato natural al respaldo. Lo que no se ha hecho es levantarlo con `docker compose up --build` ni recorrer este guion completo con las tres cuentas. Antes de la defensa hay que elegir el computador de respaldo (ese, otro con Docker, o instalar Docker Desktop en la máquina del dueño).

En cualquier caso, **ensayar el respaldo completo antes de la defensa**: base, API y PWA arriba, `/health` en 200, la PWA abierta, el seed cargado con sus fotos y el guion de arriba recorrido de punta a punta con las tres cuentas. El tiempo de arranque en máquina limpia (RNF-P-1, ≤ 15 min) no se ha medido. Registro del ensayo:

| Computador | Fecha | Resultado | Quién |
|---|---|---|---|
| | | | |

### Cuándo se cambia de entorno

Se cambia sin discutirlo si ocurre cualquiera de estas cosas:

- La PWA o la API no responden en 10 s, o responden error dos veces seguidas en el mismo paso.
- La foto no sube por falta de red y el dispositivo no tiene otra conexión.
- Vercel o Supabase muestran una página de error o de proyecto pausado.

Quien detecta la falla lo dice en voz alta y M. Figueroa toma la palabra: "Producción no está respondiendo. Seguimos en el entorno local, que es el mismo código con PostgreSQL y PostGIS en este computador." La pausa no debe pasar de 15 s.

### Cómo se cambia

1. M. Figueroa ya tiene en su computador `http://localhost:5173` abierto con la sesión de `publicador`, una ventana privada con `moderador` y otro perfil del navegador con `explorador`. Proyecta la suya.
2. Se retoma **en el paso donde falló**, no desde el principio. Si la oferta ya estaba publicada en el otro entorno, se publica otra en local, eligiendo la foto del cartel desde el selector de archivos (RF-1 FA-1).
3. Si el navegador no da la ubicación, el mapa se centra en la Plaza de la Independencia y se ubica el pin a mano (RF-2 EX-1): decirlo, es un flujo previsto.
4. El resto del guion sigue igual con las mismas personas hablando; solo cambia quién maneja.

Levantar el entorno local desde cero (la mañana de la defensa, nunca en vivo):

```bash
docker compose down -v
```

```bash
docker compose up --build
```

`down -v` borra la base local, y con ella el seed: después hay que volver a cargarlo y copiar las fotos. El tiempo de arranque en una máquina limpia no se ha medido (`specs/006-despliegue-ci/quickstart.md`, 4.1): por eso se levanta con una hora de anticipación.

### Video de contingencia

Solo se usa si el docente lo autoriza **antes de que empiece la sesión**, ante una contingencia mayor ajena al equipo (enunciado §6, E5, regla 1). Una falla del equipo durante la demo se resuelve con el otro entorno, no con el video. La grabación la hace el equipo; este es el checklist:

- [ ] Recorre el flujo completo de este guion, en el mismo orden, en tiempo real y sin cortes ni aceleración.
- [ ] Se graba en el entorno principal elegido, con la barra de direcciones visible y la hora del dispositivo a la vista.
- [ ] Usa los mismos datos sintéticos y las mismas cuentas; ninguna contraseña legible en pantalla (no activar "mostrar contraseña").
- [ ] Sin rostros, patentes, notificaciones personales ni otras pestañas a la vista.
- [ ] Narrado por las mismas personas que hacen la demo, en español, y dura 4 minutos o menos.
- [ ] Muestra la oferta pendiente, la aprobación en la cola del moderador y la aparición en el mapa después de recargar.
- [ ] Llega hasta la app de navegación abierta por "Ir al local" (y el reporte, si quedó en el guion).
- [ ] Formato MP4 que se reproduzca sin internet; copiado en el computador de la presentación y en un pendrive.
- [ ] Nombre del archivo con la fecha de grabación; la fecha se dice al docente si se pide usarlo.
- [ ] No se sube al repositorio (tamaño y datos de la sesión).

## Después de la demo

- Producción: la purga corre allí desde el release #35, pero al cierre del informe las ejecuciones programadas eran irregulares (D-18). Al día siguiente, revisar en la pestaña Actions que haya corrido; si no, lanzarla a mano (`workflow_dispatch`), como se hizo el 11-12-2026 (`specs/009-purga-respaldo/quickstart.md`, registro).
- Local: `docker compose down -v` borra todo.
- Anotar en `specs/006-despliegue-ci/quickstart.md` o en el informe qué se mostró y en qué entorno, con fecha. No se registra como validación con usuarios: la comisión no es usuaria del escenario.
