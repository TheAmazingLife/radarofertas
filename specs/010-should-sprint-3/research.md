# Research: Confirmación "Sigue disponible" (RF-8)

**Fecha**: 2026-12-09 · **Especificación**: [spec.md](spec.md), Historia 2 · **Plan**: [plan.md](plan.md)

Decisiones de plan. Lo que el PRD ya decidió se cita y no se reabre: RF-8 (§5), la relación `confirma` con PK (`user_id`, `oferta_id`) (§8.2, §8.3), la retención de 24 h (§8.4) y que la cuenta se pide para confirmar (ADR-003; PRD C-5). Los supuestos que el PRD no cubre están marcados como **supuesto**: los tomó la sesión que planificó la 010 el 09-12-2026, sin consulta al equipo, y están también en las Clarifications de la spec.

## D1. Sin migración: `confirmacion` de la `0001` y contador por `count(*)`

- **Decisión**: no se crea la `0005`. Se usa `confirmacion (user_id, oferta_id, created_at)` tal como está en `db/migrations/0001_esquema_inicial.sql`: PK compuesta (un voto por cuenta y oferta, FR-004), `on delete cascade` hacia `usuario` y `oferta`, y seguridad por filas activada en la `0002`. El contador no se guarda: es `count(*)` de `confirmacion` para la oferta, calculado en cada consulta.
- **Razón**: el PRD ya modeló la relación (§4.3, "crear la tabla en el MVP no obliga a construir la interfaz"). Con `count(*)` no hay contador que se desincronice ni actualización concurrente que perder: dos confirmaciones simultáneas de cuentas distintas son dos filas. La purga de la 009 ya borra las confirmaciones por cascada al borrar la oferta (`apps/api/app/purga.py`, paso 3; cubierto por `test_borra_la_vencida_con_su_foto_reportes_y_confirmaciones` en `apps/api/tests/test_purga.py`).
- **Costo**: la PK empieza por `user_id`, así que contar por `oferta_id` recorre la tabla. Como toda fila muere a las 24 h, la tabla es pequeña (P-11 menciona 600 confirmaciones como máximo, cifra sin origen). Si llegara a pesar, un índice por `oferta_id` sería una migración compatible hacia atrás. Latencia real **por confirmar**.
- **Alternativas**: una columna `oferta.n_confirmaciones` con `UPDATE … SET n = n + 1` (como `n_reportes` de la 008): exige migración y sincronizarla con la tabla; el PRD no la pide para RF-8.

## D2. Router propio y contador fuera del detalle de la ficha

- **Decisión**: `apps/api/app/routers/confirmaciones.py` con dos rutas:
  - `POST /ofertas/{id}/confirmaciones`, con sesión: registra el voto y responde 201 con `{"n_confirmaciones": int, "confirmada": true}`.
  - `GET /ofertas/{id}/confirmaciones`, sin cuenta: responde 200 con `{"n_confirmaciones": int, "confirmada": bool | null}`. `confirmada` es `null` sin sesión (o con un token que no sirve) y, con sesión, dice si esa cuenta ya confirmó.
- **Razón**: la ficha (`GET /ofertas/{id}`, 007) vive en `consultas.py`, de la 005/007, y la PWA la consume en `ficha/api.ts` y `Ficha.tsx`, que el rediseño de ADR-010 está cambiando en otra rama. Pedir el contador aparte deja intacto ese contrato y concentra RF-8 en archivos nuevos. Además, la ficha sigue sin leer el token: el detalle es igual para todos (ADR-003, 007 D3).
- **Diferencia con el supuesto inicial**: la coordinación propuso que el detalle de la ficha expusiera `n_confirmaciones`. Se descartó por el choque con ADR-010; el costo es una solicitud más por ficha abierta.
- **Mapa y lista**: no muestran el contador (PRD §4.3 deja la distinción visual de ofertas muy confirmadas como Could). `/ofertas/cercanas` no cambia.
- **Token inválido en el GET**: se trata como sin sesión, no como 401: la consulta es pública y un token vencido no debe ocultar el contador. Al confirmar (POST), el mismo token sí da 401.

## D3. Qué ofertas se confirman y qué responde cada caso

- **Decisión**: solo ofertas `aprobada` con `expires_at > now()`, como el reporte (008 D2). Errores del POST:
  - 401 sin sesión ("Inicia sesión para continuar.", de `identidad.py`).
  - 404 "Esta oferta ya no está disponible." si el id no es válido, no existe, no está `aprobada` (pendiente, rechazada u `oculta`) o venció. Es el texto de la ficha (007 D4): no revela si la oferta existió. El GET responde igual en los mismos casos.
  - 403 "No puedes confirmar tu propia oferta." (D4).
  - 409 "Ya confirmaste esta oferta." si la PK ya tiene el par (FR-004, SC-002). El contador no cambia.
- **Vence, se oculta o se borra en ese momento** (spec, caso borde): la oferta se lee con `select … for share` en la misma transacción que inserta. Ese bloqueo choca con el `UPDATE` que la pasa a `oculta` (reporte o moderador, 008) y con el `DELETE` de la purga, pero no con otros votos (`for share` es compatible consigo mismo). Si la oferta cambia mientras el voto espera el bloqueo, PostgreSQL vuelve a evaluar el `WHERE` con la fila nueva y responde 404; si cambia antes, la lectura ya no la encuentra. En ambos casos no se guarda nada. Corrección de la revisión del PR #38: la primera versión leía sin bloqueo, y la FK solo impedía el borrado, no el cambio de estado.
- **Concurrencia**: dos POST simultáneos de la misma cuenta: la PK deja pasar uno (201) y el otro recibe 409. De cuentas distintas: dos filas, ninguna se pierde, y los `for share` no se traban entre sí. No hay contador que actualizar (D1).
- **Razón**: 409 es la convención del voto repetido en la 008; 404 con el texto de la ficha es la convención de "ya no está". Repetirlas evita casos nuevos en la PWA.

## D4. Quién puede confirmar

- **Autoconfirmación** (**supuesto**): quien publicó no puede confirmar su oferta (403). El PRD no lo dice; se sigue el criterio del autorreporte (008 D4): RF-8 es una señal de la comunidad, y un voto propio inflaría el contador de una oferta que su autor ya da por vigente.
- **Cuenta suspendida** (**supuesto**): sí puede confirmar. La suspensión de RF-13 es de la capacidad de publicar (PRD RF-11, RF-13), y la 008 deja reportar a una cuenta suspendida (008 D2). Se usa `cuenta_actual`, no `cuenta_activa`.
- **Moderador**: confirma como cualquier cuenta.

## D5. Interfaz en la ficha

- **Decisión**: un componente nuevo, `apps/web/src/ficha/Confirmar.tsx`, que `Ficha.tsx` monta bajo la tarjeta, antes de "Reportar". `Ficha.tsx` solo cambia en el import y en la línea que lo monta.
  - Al abrirse pide `GET /ofertas/{id}/confirmaciones`, con el token si hay sesión.
  - Muestra el botón "Sigue disponible" (`BOTON_POSITIVO`, la clase de "aprobar o confirmar algo de la comunidad" en `ui/estilos.ts`) y debajo el contador: "Nadie ha confirmado todavía.", "1 persona dice que sigue disponible." o "N personas dicen que sigue disponible."
  - Sin sesión, tocar el botón muestra "Para confirmar necesitas una cuenta." con el enlace "Inicia sesión", que lleva a `/ingresar` y vuelve a la ficha (como `Reportar.tsx`, 008 D10).
  - Con sesión, el contador sube con la respuesta del POST y el botón queda deshabilitado con "Confirmaste que sigue disponible". Si la cuenta ya había confirmado (GET con `confirmada: true` o un 409), se muestra igual.
  - Los errores 403 y 404 se muestran con el texto de la API. Si el GET falla, el componente no se muestra: RF-8 es Should y la ficha (RF-7) sigue funcionando sin él.
- **Advertencia**: "La disponibilidad no está garantizada" sigue en la tarjeta, sin cambios (FR-010; SRS §7.1). El texto del contador dice lo que dicen las personas, no que la oferta esté disponible.
- **Estilos**: clases de `ui/estilos.ts` (ADR-008). Si el rediseño de ADR-010 cambia esas clases, el componente las hereda.
- **Alternativa descartada**: un contador en la tarjeta del mapa o de la lista (Could del PRD §4.3, y archivos del rediseño).

## D6. Privacidad y logs

- **Decisión**: ninguna respuesta dice quién confirmó; `confirmada` solo se calcula para la cuenta que hace la solicitud. Los errores de la base se registran solo con su tipo, como en `reportes.py`. No se agrega nada a `usuario` (constitución II; RNF-S-1).
