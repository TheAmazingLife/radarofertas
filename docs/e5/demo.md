# Guion de la demostración en vivo (E5)

La demo vale el 25 % de la defensa y **un nivel 1 en ella reprueba el proyecto** (rúbrica R5-C4; enunciado §7.2). Las reglas del enunciado (§6, E5) que la gobiernan:

1. Se demuestra el sistema real en ejecución. Un video, una captura animada o una maqueta no cuentan, salvo una contingencia mayor ajena al equipo **autorizada por el docente antes de empezar la sesión**.
2. El flujo principal va de extremo a extremo, desde el ingreso del usuario hasta el resultado, con persistencia real.
3. Los datos son sintéticos y quedan **cargados y verificados antes** de la sesión.
4. Hay plan de respaldo: entorno local además del remoto, y un video de contingencia. El respaldo no exime de la demo en vivo.

Duración: **4:00** (bloque 3 del [guion](guion.md)).

## Flujo que se demuestra

Ingresar → fotografiar → ubicar → publicar (queda pendiente) → el moderador aprueba → aparece en el mapa → ficha y ruta al local.

Requisitos que recorre: RF-14, RF-1, RF-2, RF-3, RF-15, RF-4, RF-5 y RF-7 (PRD §4.2). RF-9, RF-10, RF-11 y RF-13 no entran a la demo: su estado es **Por confirmar (estado final 008/009)**; si quedan integrados y publicados, no se agregan a los 4 minutos, se mencionan en las preguntas.

## Entornos

| | Producción (principal) | Local (respaldo) |
|---|---|---|
| PWA | `https://radarofertas-web.vercel.app` | `http://localhost:5173` |
| API | `https://radarofertas-api.vercel.app` (`/health`) | `http://localhost:8000` (`/health`) |
| Base de datos | Supabase (São Paulo) | PostGIS en Docker (`docker compose up --build`) |
| Fotos | Cloudflare R2 | Disco local del contenedor de la API |
| Fuente de las direcciones | `specs/006-despliegue-ci/quickstart.md`, registro del 17-11-2026 (rama `006-despliegue-produccion`, PR #18) | `docker-compose.yml`, `AGENTS.md` |

**Antes de la defensa hay que publicar `main` en producción.** Desde ADR-009 (propuesta, PR #24) producción se publica desde la rama `production` con un pull request `main → production` que integra el dueño de la cuenta de Vercel. Al 09-12-2026 la ficha y la ruta (RF-7, especificación 007) están en `main` pero no publicadas (PRD §14.4). Sin ese release, el último paso de la demo no existe en producción. Si el release incluye migraciones (la 008 y la 009 traen `0004` y `0005`), se aplican en Supabase antes de integrarlo (`db/migrations/README.md`).

## Cuentas de la demo

Ninguna contraseña ni correo de las cuentas de la demo se escribe en el repositorio, en las láminas ni en este archivo. Se guardan en el gestor de contraseñas del equipo (**por confirmar** cuál) y solo las conocen quienes manejan la demo.

| Cuenta | Rol | Quién la usa | Dónde | Cómo se prepara |
|---|---|---|---|---|
| Publicadora | `usuario` | J. San Martín | Teléfono proyectado | Se crea en vivo en el paso 1 (opción A) o el día anterior (opción B) |
| Moderadora | `moderador` | A. Ibacache | Computador del moderador | Se crea desde la PWA y se le asigna el rol por SQL (abajo) |
| Respaldo local: publicadora y moderadora | las mismas dos | los mismos | Computador de M. Figueroa | Igual, contra la base local |

Correos: alias de una casilla del equipo o direcciones `@example.com`, que la API acepta (la 004 las usa en su `quickstart`). Nunca el correo personal o institucional de un integrante: la demo se proyecta.

Asignar el rol de moderador (la PWA no tiene pantalla para esto; `specs/004-cola-aprobacion/quickstart.md`, paso 3):

```sql
-- Producción: editor SQL de Supabase. Local: docker compose exec db psql -U radar radarofertas
update usuario set rol = 'moderador' where email = '<correo de la cuenta moderadora>';
```

El rol se lee al restablecer la sesión: recargar la PWA o cerrar sesión y volver a entrar.

La sesión se guarda en el navegador, por origen. Para tener las dos cuentas abiertas a la vez en el mismo computador hace falta otro perfil del navegador o una ventana privada; por eso el moderador usa su propio equipo.

**Decisión pendiente del equipo**: opción A, crear la cuenta en vivo (suma unos 20 s y muestra RF-14 completo, incluida la aceptación de términos), u opción B, entrar con una cuenta creada antes (más corto y con menos riesgo). El guion de abajo usa la opción A; con la B, el paso 1 dura 0:10 y lo que sobra va al mapa.

## Datos sintéticos

`db/seeds/` está vacío y no hay datos de prueba cargados (PRD §14.4). Para que el mapa no esté vacío (R-3), el equipo carga ofertas sintéticas antes de la sesión, **por la misma PWA**:

| Qué | Cuánto | Cómo |
|---|---|---|
| Ofertas aprobadas alrededor del lugar de la defensa | 8 a 10, a menos de 1 km, en al menos 4 categorías, con 3 o más a menos de 50 m entre sí para que se vea un clúster (RF-4) | Publicarlas con la cuenta publicadora y aprobarlas con la moderadora |
| Fotos | Carteles de rebaja **impresos por el equipo**, con productos y precios inventados | Fotografiar el cartel impreso, no una góndola real: sin rostros, patentes, marcas de locales reales ni precios reales |
| Cartel para el paso en vivo | 1 cartel distinto de los cargados, por ejemplo "Protector solar 2x1 · $4.990" (inventado) | Llevarlo impreso a la sala |
| Ofertas en el local (respaldo) | Las mismas 8 a 10 | Igual, contra `localhost` |

Las ofertas viven 24 h desde su creación (RB-1): **se cargan la mañana de la defensa**, no la noche anterior, y se verifican en el mapa una hora antes.

Después de la defensa, si la purga (009) no está integrada, las ofertas y sus fotos de producción se borran a mano (PRD §15, C-15): es el compromiso de no dejar datos vencidos más de 25 h.

## Guion paso a paso

Tiempos acumulados desde que se muestra la lámina 9. Lo que va entre comillas es la idea a decir, no un libreto.

| # | Tiempo | Quién | Acción | Qué se dice | Qué debe verse |
|---|---|---|---|---|---|
| 0 | 0:00–0:10 | J. San Martín | Mostrar el teléfono proyectado con la PWA abierta en el mapa, sin sesión | "Esto es producción, en este teléfono. Sin cuenta ya se ven las ofertas cercanas." | Mapa con las ofertas sintéticas |
| 1 | 0:10–0:35 | J. San Martín | "Crear cuenta": correo y contraseña de la publicadora, aceptar términos | "Para publicar sí se necesita cuenta. Solo pedimos correo y contraseña; nada más se guarda." | Sesión iniciada |
| 2 | 0:35–1:05 | J. San Martín | "Publicar una oferta" → fotografiar el cartel impreso | "La foto se comprime y se le borra la ubicación aquí, en el teléfono, antes de subirla." | Vista previa: "¿Se lee bien la rebaja?" |
| 3 | 1:05–1:25 | J. San Martín | Paso de ubicación: el pin parte en el GPS; si la precisión es mala, arrastrarlo al punto y "Confirmar ubicación" | "Si el GPS no es preciso, se ajusta el pin a mano." | Pin en el lugar |
| 4 | 1:25–1:50 | J. San Martín | Escribir la descripción, elegir la categoría y "Publicar la rebaja" | "La oferta no aparece todavía: queda pendiente hasta que un moderador la revise." | "Tu oferta está en revisión" |
| 5 | 1:50–2:00 | — | Cambiar la pantalla al computador del moderador | — | — |
| 6 | 2:00–2:40 | A. Ibacache | Abrir "Moderación": la cola va de la más antigua a la más nueva; la recién publicada está al final. Aprobarla | "El moderador revisa la foto: si tiene rostros o patentes, la rechaza. Esta la apruebo." | La oferta sale de la cola |
| 7 | 2:40–2:50 | — | Volver al teléfono o a la pantalla del mapa | — | — |
| 8 | 2:50–3:15 | C. Figueroa | En el mapa, "Recargar": la oferta aparece; acercar el clúster | "Recién aprobada, aparece en el mapa. Las respuestas no usan caché, por eso basta con recargar." | Marcador nuevo; clúster que se abre |
| 9 | 3:15–3:30 | C. Figueroa | Abrir la lista por cercanía | "La lista ordena por distancia, calculada con Haversine en el teléfono." | La oferta nueva arriba, con su distancia |
| 10 | 3:30–3:50 | C. Figueroa | Tocar la oferta: ficha con "hace … min" y "quedan … h"; tocar "Ir al local" | "La ficha dice cuándo se publicó y cuánto le queda; 'Ir al local' abre la app de navegación." | Ficha y luego la app de mapas con el destino |
| 11 | 3:50–4:00 | C. Figueroa | Volver a la PWA | "Ese es el flujo completo, con datos guardados en PostgreSQL y la foto en R2." | — |

Si el paso 9 pone en riesgo el tiempo, se salta (punto de control del [guion](guion.md)).

## Antes de la sesión

| Cuándo | Qué | Responsable |
|---|---|---|
| Día anterior | Release `main → production` hecho y verificado; migraciones aplicadas si corresponde | J. San Martín (dueño de la cuenta de Vercel; **por confirmar**) |
| Día anterior | Cuentas publicadora y moderadora creadas en producción y en local; rol asignado; credenciales en el gestor del equipo | A. Ibacache |
| Día anterior | Video de contingencia grabado y copiado en dos dispositivos (checklist abajo) | **Por asignar** |
| Día anterior | Carteles impresos: los de la carga y el del paso en vivo | **Por asignar** |
| Mañana de la defensa | Ofertas sintéticas cargadas y aprobadas en producción y en local | J. San Martín y A. Ibacache |
| 1 h antes | `GET /health` de producción responde 200; el mapa muestra las ofertas sintéticas; la cola de moderación está vacía de ofertas ajenas | C. Figueroa |
| Día anterior | Respaldo local ensayado de punta a punta en el computador que se llevará (ver "Requisito previo" en el plan de respaldo); Docker instalado | M. Figueroa, o quien tenga Docker |
| 1 h antes | Entorno local arriba en el computador de respaldo con `docker compose up --build`; `http://localhost:8000/health` responde 200 y `http://localhost:5173` muestra las ofertas | M. Figueroa |
| 30 min antes | Teléfono: batería sobre 80 %, datos móviles activos (no depender del wifi de la sala), permisos de cámara y ubicación concedidos al sitio, sesión cerrada, brillo alto, notificaciones silenciadas | J. San Martín |
| 30 min antes | Proyección del teléfono probada con el proyector de la sala (cable o aplicación; **por confirmar** cuál) | J. San Martín |
| 15 min antes | Una visita al mapa de producción para sacar del frío a la API (la primera respuesta tras inactividad puede tardar hasta 3 s, RNF-R-4) | C. Figueroa |

## Plan de respaldo

### Requisito previo: un computador con Docker y el respaldo ensayado

**Al 09-12-2026 el entorno local no está probado en la máquina del dueño del repositorio: Docker no está instalado en ella** (`docker: command not found`; tampoco Colima, Podman ni OrbStack; `mediciones-2026-12-09.md`, entorno y §3). Mientras eso siga así, el plan de respaldo no existe en la práctica. Antes de la defensa hay que hacer una de estas dos cosas:

- Instalar Docker Desktop en esa máquina y levantar el entorno completo, o
- Usar como computador de respaldo el de otro integrante que ya tenga Docker y haya levantado el entorno.

En cualquiera de los dos casos, **ensayar el respaldo completo antes de la defensa**: `docker compose up --build`, `/health` en 200, la PWA en `localhost:5173`, cuentas creadas, rol de moderador asignado y una oferta publicada, aprobada y vista en el mapa. El tiempo de arranque en máquina limpia (RNF-P-1, ≤ 15 min) tampoco se ha medido. Registro del ensayo:

| Computador | Fecha | Resultado | Quién |
|---|---|---|---|
| | | | |


### Cuándo se cambia al entorno local

Se cambia sin discutirlo si ocurre cualquiera de estas cosas:

- La PWA o la API de producción no responden en 10 s, o responden error dos veces seguidas en el mismo paso.
- La foto no sube por falta de red y el teléfono no tiene otra conexión.
- Vercel o Supabase muestran una página de error o de proyecto pausado.

Quien detecta la falla lo dice en voz alta y M. Figueroa toma la palabra: "Producción no está respondiendo. Seguimos en el entorno local, que es el mismo código con PostgreSQL y PostGIS en este computador." La pausa no debe pasar de 15 s.

### Cómo se cambia

1. M. Figueroa ya tiene, en su computador, dos ventanas abiertas: `http://localhost:5173` con la sesión de la publicadora y una ventana privada con la sesión de la moderadora. Proyecta la suya.
2. Se retoma **en el paso donde falló**, no desde el principio. Si la oferta ya estaba publicada en producción, se publica otra en local (la foto se elige desde el selector de archivos: el computador no tiene la cámara del teléfono; es el flujo alterno RF-1 FA-1).
3. Si el navegador del computador no da la ubicación, el mapa se centra en la Plaza de la Independencia y se ubica el pin a mano (RF-2 EX-1): decirlo, es un flujo previsto.
4. El resto del guion sigue igual con las mismas personas hablando; solo cambia quién maneja.

Levantar el entorno local desde cero (la mañana de la defensa, nunca en vivo):

```bash
docker compose down -v
```

```bash
docker compose up --build
```

`down -v` borra la base local; usarlo solo si se quiere partir de cero y antes de cargar las ofertas sintéticas. El tiempo de arranque en una máquina limpia no se ha medido (`specs/006-despliegue-ci/quickstart.md`, 4.1): por eso se levanta con una hora de anticipación.

### Video de contingencia

Solo se usa si el docente lo autoriza **antes de que empiece la sesión**, ante una contingencia mayor ajena al equipo (enunciado §6, E5, regla 1). Una falla del equipo durante la demo se resuelve con el entorno local, no con el video. La grabación la hace el equipo; este es el checklist:

- [ ] Recorre el flujo completo de este guion, en el mismo orden, en tiempo real y sin cortes ni aceleración.
- [ ] Se graba en producción, con la barra de direcciones visible (`radarofertas-web.vercel.app`) y la hora del teléfono o del computador a la vista.
- [ ] Usa el mismo tipo de datos sintéticos. El registro se muestra con una cuenta desechable `@example.com`; ninguna contraseña legible en pantalla (el campo la oculta: no activar "mostrar contraseña").
- [ ] Sin rostros, patentes, notificaciones personales ni otras pestañas a la vista.
- [ ] Narrado por las mismas personas que hacen la demo, en español, y dura 4 minutos o menos.
- [ ] Muestra la oferta pendiente, la aprobación en la cola del moderador y la aparición en el mapa después de recargar.
- [ ] Termina en la app de navegación abierta por "Ir al local".
- [ ] Formato MP4 que se reproduzca sin internet; copiado en el computador de la presentación y en un pendrive.
- [ ] Nombre del archivo con la fecha de grabación; la fecha se dice al docente si se pide usarlo.
- [ ] No se sube al repositorio (tamaño y datos de la sesión).

## Después de la demo

- Borrar de producción las ofertas y fotos sintéticas si la purga no está integrada (C-15).
- Anotar en `specs/006-despliegue-ci/quickstart.md` o en el informe qué se mostró y en qué entorno, con fecha. No se registra como validación con usuarios: la comisión no es usuaria del escenario.
