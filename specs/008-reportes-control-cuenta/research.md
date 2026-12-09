# Research: Reportes, advertencias y límites por cuenta

**Fecha**: 2026-12-09 · **Especificación**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Decisiones de plan. Lo que el PRD ya decidió se cita y no se reabre: P-4, P-12, P-13, P-14, P-33 y P-34 (PRD §13.5) y la ventana de 10 min de RF-11 (PRD §13.4).

## D1. Migración `0004`: `oculta`, contador y marca de revisión

- **Decisión**: `0004_reportes_control_cuenta.sql` reemplaza el check de `oferta.estado` por uno con `oculta` (P-4) y agrega a `oferta` tres columnas: `n_reportes integer not null default 0`, `revision_pendiente boolean not null default false` e `inapropiado_desestimado boolean not null default false` (D5). Todo va en una transacción (`begin; … commit;`), para que el check viejo no quede borrado sin el nuevo. Sin tablas nuevas.
- **Razón**: P-4 exige la migración. `n_reportes` es el contador que el PRD pide actualizar con `UPDATE … SET n = n + 1 … RETURNING n` (§5.1; Guía E2 C2). `revision_pendiente` es lo mínimo para que el moderador sepa qué ocultamientos por contenido inapropiado esperan su decisión (P-34), e `inapropiado_desestimado` registra que los desestimó. Las tres columnas mueren con la oferta: la purga de la 009 no necesita saber de ellas.
- **Alternativas**: contar `reporte` con `count(*)` en cada reporte (correcto con el bloqueo de D3, pero el PRD nombra el contador atómico); una tabla de revisiones (más superficie para la purga y la seguridad por filas, sin ganancia).

## D2. Endpoint `POST /ofertas/{id}/reportes` en un router propio

- **Decisión**: `apps/api/app/routers/reportes.py`, con el cuerpo `{"motivo": "agotada" | "precio_falso" | "spam" | "contenido_inapropiado"}` (los valores del check de `reporte.motivo`, `0001`). Responde 201 `{"oculta": bool}`.
- **Errores**: 401 sin sesión; 404 "Esta oferta ya no está disponible." si no existe, no está `aprobada` o venció (mismo texto que la ficha, 007 D4); 409 "Ya reportaste esta oferta." (PK compuesta, RF-9 EX-1); 403 "No puedes reportar tu propia oferta." (D4); 422 motivo inválido.
- **Razón**: `consultas.py` es de la 005/007 y `moderacion.py` de la 004; un archivo propio evita conflictos. La ruta no choca con `GET /ofertas/{id}` porque es otro camino y otro método.
- **Quién puede reportar**: cualquier cuenta con sesión (`cuenta_actual`), incluso suspendida: la suspensión es de la capacidad de publicar (RF-13), no de reportar.

## D3. Atomicidad: bloqueo de la oferta y de la cuenta de quien publica

- **Decisión**: el reporte corre en una transacción que (1) bloquea la oferta con `select … for update`, (2) inserta en `reporte`, (3) en **un solo** `UPDATE … RETURNING` incrementa `n_reportes` y, si corresponde, la pasa a `oculta`, y (4) si suma advertencia, bloquea la fila `usuario` de quien publicó con `select … for no key update` antes de contar.
- **Razón**: el bloqueo de la oferta serializa los reportes concurrentes sobre ella: el tercero ve los otros dos y nadie oculta dos veces (FR-016; spec, casos borde). El bloqueo de la cuenta serializa las advertencias de varias ofertas de la misma persona, de modo que la tercera siempre ve las dos anteriores y suspende. Orden de bloqueo fijo (oferta → cuenta).
- **Interbloqueo corregido (revisión del PR #26)**: la primera versión hacía dos `UPDATE` de la misma oferta y bloqueaba la cuenta con `for update`. El segundo `UPDATE` vuelve a revisar la FK `oferta.user_id` (PostgreSQL no omite la revisión cuando la fila ya la modificó la misma transacción) y toma `for key share` sobre la fila `usuario` del autor. Dos reportes concurrentes de ofertas del mismo autor quedaban así: cada uno con `key share` sobre la cuenta y esperando el `for update` que el otro impedía. Falló en el CI (`DeadlockDetected` en `test_advertencias_concurrentes_no_se_saltan_la_suspension`). Ahora hay dos defensas, cada una suficiente por sí sola según la medición del revisor:
  - un solo `UPDATE` de la oferta, que no cambia la FK y no la revisa;
  - el bloqueo de la cuenta es `for no key update`, que no choca con `for key share`.

  La publicación (D6) toma el mismo `for no key update` y luego inserta la oferta (su `key share` sobre la propia fila no se bloquea a sí mismo).
- **La oferta vence entre reportes**: se exige `expires_at > now()` en la misma lectura bloqueada; una vencida responde 404 y no se toca (spec, caso borde).

## D4. Autorreporte: se rechaza

- **Decisión**: una cuenta no puede reportar su propia oferta (403).
- **Razón**: la spec lo deja al plan. Un autorreporte no ayuda a la comunidad y mezclaría la advertencia de RB-7 con una acción propia (por ejemplo, ocultar por "agotada" para borrar algo publicado por error). Ocultar lo propio no está pedido en el PRD.

## D5. Contenido inapropiado: oculta de inmediato y espera al moderador

- **Decisión**: el primer reporte `contenido_inapropiado` pasa la oferta a `oculta` y marca `revision_pendiente`. No suma advertencia automática. El moderador ve esas ofertas en `GET /moderacion/revisiones` y decide:
  - `POST /moderacion/revisiones/{id}/suspender`: suspende a quien publicó por 7 días (evento `suspension`, D7) y cierra la revisión.
  - `POST /moderacion/revisiones/{id}/restaurar`: **desestima** los reportes de contenido inapropiado de la oferta: marca `inapropiado_desestimado`, recalcula `n_reportes` sin ellos y cierra la revisión. Si quedan menos de 3 reportes que cuentan, vuelve a `aprobada`; si no, sigue `oculta` (RB-2). La cuenta sigue habilitada.
- **Reporte desestimado (decisión tras la revisión del PR #26)**: deja de contar para el umbral de 3 y para la advertencia de RB-7. La fila de `reporte` se conserva: así la misma cuenta no puede volver a reportar la oferta (PK) y ocultarla de nuevo. Razón: si el moderador juzgó que el reporte no correspondía, no debe acercar la oferta al ocultamiento ni a quien la publicó a una suspensión. Límite conocido: si ese reporte fue el tercero, la advertencia que se registró al ocultar no se revierte, porque `evento_emisor` no guarda a qué oferta corresponde (PRD §8: guarda el evento, no el contenido).
  - Si nadie decide, la oferta sigue oculta hasta su purga y la cuenta sigue habilitada (spec, caso borde).
- **Razón**: P-34 y RB-5 modificada. Contradicción del PRD: §5.1 (RF-9 FA-1) todavía dice que "si un segundo reporte independiente lo ratifica, se suspende a quien publicó", pero RB-5 y P-34 (§13.5) dicen que la suspensión espera al moderador, y el §13.5 declara que rige sobre el resto. Se sigue el §13.5 y se pide a la coordinación corregir §5.1.
- **Duración de la suspensión del moderador**: 7 días, igual que P-13. El PRD no fija otra; **por confirmar** si el equipo quiere una distinta.
- **Por qué no suma advertencia**: si sumara, tres ocultamientos por contenido inapropiado suspenderían automáticamente, que es justo lo que P-34 prohíbe.
- **Alternativa descartada**: que `restaurar` no exista (un solo reporte malicioso borraría cualquier oferta del mapa sin remedio).

## D6. RF-11: ventana deslizante con la cuenta bloqueada

- **Decisión**: el límite cuenta los eventos `publicacion` de `evento_emisor` con `created_at > now() - interval '10 minutes'`. Se comprueba dos veces:
  1. Antes de guardar la foto, sin bloqueo: una cuarta publicación obvia recibe 429 sin subir nada a R2.
  2. Dentro de la transacción que inserta la oferta, después de `select 1 from usuario where id = … for update`. Si ya hay 3, se revierte, se borra la foto recién guardada y se responde 429.
- **Tiempo restante**: la tercera publicación más reciente de la ventana sale de ella a los 10 min; la espera es `created_at + 10 min − now()`, redondeada hacia arriba a segundos (mínimo 1). Va en la cabecera `Retry-After` y en el mensaje: "Llegaste al límite de 3 publicaciones en 10 minutos. Podrás publicar de nuevo en N min."
- **Razón**: RNF-S-2/TC-08 exige 3 aceptadas y 17 rechazadas ante 20 POST concurrentes. Sin bloqueo, en READ COMMITTED las transacciones concurrentes no ven los eventos de las otras. Bloquear solo la fila de la cuenta no frena a las demás cuentas.
- **Reintentos**: un reintento con el mismo id (003 D9) responde antes del límite y no cuenta.
- **`created_at` del evento**: `clock_timestamp()` en vez de `now()`, para que dos eventos de la misma cuenta en transacciones que empezaron en el mismo microsegundo no choquen con la PK (`user_id`, `created_at`), que no se cambia.

## D7. Suspensión como evento con duración

- **Decisión**: una cuenta está suspendida si `usuario.estado = 'suspendido'` (suspensión manual, sin plazo) **o** si tiene un evento `suspension` en los últimos 7 días. `suspendida_hasta` = último evento `suspension` + 7 días. `identidad.cuenta_actual` calcula este estado efectivo en cada solicitud, así que `cuenta_activa` devuelve 403 aunque el JWT siga vigente (FR-010; PRD §6.3).
- **Razón**: se levanta sola sin tarea programada ni escritura en una lectura (P-13; SC-007). No agrega columnas a `usuario` (constitución II). `evento_emisor` se retiene 90 días (P-14), más que los 7 de la suspensión.
- **Alternativa**: `usuario.suspendida_hasta` (requiere escribir `usuario` y un estado que se desactualiza si nadie lo levanta).

## D8. Advertencias (RF-13)

- **Decisión**: cuando una oferta pasa a `oculta` por su tercer reporte y al menos uno de sus reportes no es "agotada", se registra un evento `advertencia` para quien publicó (RB-7; FR-007; un reporte "agotada" más uno "spam" sí advierte, spec caso borde). Luego, con la cuenta bloqueada (D3), si hay 3 o más advertencias en las últimas 24 h y la cuenta no está suspendida, se registra un evento `suspension` (P-12, P-13).
- **Ventana**: deslizante sobre marcas de tiempo (`now() - interval '24 hours'`), sin zona horaria ni reinicio a medianoche.
- **Tercer reporte por contenido inapropiado**: si el reporte que completa los tres es de contenido inapropiado, aplican las dos reglas: la oferta queda en revisión del moderador (D5) y, como hay reportes que no son "agotada", suma advertencia (FR-007; spec, caso borde "contenido inapropiado y agotada").
- **Rechazo del moderador**: no toca `evento_emisor`; no suma advertencia (P-33).
- **Una oferta oculta por contenido inapropiado** ya no recibe reportes (solo se reportan ofertas `aprobada`), así que no puede sumar una advertencia más tarde; su consecuencia la decide el moderador (D5).

## D9. Aviso en la app (P-33)

- **Decisión**: `CuentaPropia` (respuesta de `/auth/yo`, `/auth/sesion` y `/auth/registro`) suma `advertencias` (número en las últimas 24 h) y `suspendida_hasta` (fecha o `null`), y su `estado` pasa a ser el efectivo. La PWA vuelve a pedir `/auth/yo` al entrar a Publicar y después de publicar, y muestra:
  - Con 2 o más advertencias: "Tienes N advertencias en las últimas 24 h por ofertas ocultadas por reportes. Con una más, no podrás publicar durante 7 días."
  - Suspendida: "Tu cuenta no puede publicar hasta el {fecha y hora local}."
- **Razón**: P-33 pide el aviso al entrar, al publicar y al intentar publicar, sin vista "Mis ofertas" ni motivo de rechazo. Reusar `/auth/yo` evita un endpoint más y mantiene un solo origen del estado de la cuenta.

## D10. Interfaz

- **Ficha**: botón de poco peso "Reportar" (`BOTON_TEXTO`) bajo la tarjeta. Sin sesión, lleva a `/ingresar`. Con sesión abre un panel con los 4 motivos ("Agotada", "Precio falso", "Spam", "Contenido inapropiado") y "Enviar reporte". Después: "Gracias. Tu reporte quedó registrado." y, si la oferta quedó oculta, la ficha muestra "Esta oferta ya no está disponible." Los errores 403/404/409 se muestran con el texto de la API.
- **Publicar**: el 429 y el 403 llegan con el texto de la API, que el formulario ya muestra (003). Se agrega el aviso de D9.
- **Moderación**: una sección "Ocultas por contenido inapropiado" en la cola, con la foto, la descripción, los reportes por motivo y dos acciones: "Suspender a quien publicó" y "Restaurar".
- Estilos con las clases de `ui/estilos.ts` (ADR-008).
