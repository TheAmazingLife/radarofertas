# Research: Baja voluntaria de cuenta

**Fecha**: 2026-12-09 · **Especificación**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Decisiones de plan. Lo que el PRD ya decide se cita y no se reabre: la retención de las cuentas "hasta la baja voluntaria" (§8.4, SRS §5.3) y la baja como derecho del titular (§11). Lo que la spec dejó como supuesto del coordinador se precisa aquí.

## D1. Endpoint `DELETE /auth/cuenta` con la contraseña en el cuerpo

- **Decisión**: `DELETE /auth/cuenta`, con sesión (`Authorization: Bearer`) y cuerpo `{"password": "..."}`. Responde 204 sin cuerpo. Va en un router propio, `apps/api/app/routers/cuenta.py`, con el mismo prefijo `/auth` que `routers/auth.py`.
- **Razón**: la ruta sigue el estilo de `/auth/registro`, `/auth/sesion` y `/auth/yo` (001). Un router propio no edita `auth.py` (001/008) y deja el cambio en `main.py` en una línea. FastAPI acepta cuerpo en `DELETE`, y `fetch` también. La contraseña viaja en el cuerpo y nunca en la URL, que sí queda en los registros (`app/registro.py` registra la ruta).
- **Alternativas**: `POST /auth/cuenta/baja` (evita el cuerpo en `DELETE`, que RFC 9110 deja sin semántica definida, pero se aleja del supuesto del coordinador); contraseña en una cabecera (no tiene precedente en la API). Que Vercel entregue el cuerpo de un `DELETE` a la función queda **Por confirmar** en producción; si no lo hiciera, la API respondería 422 y no borraría nada.
- **Quién puede**: cualquier cuenta con sesión válida (`cuenta_actual`), incluso suspendida o moderadora (spec, FR-007 y FR-008). No usa `cuenta_activa`.

## D2. Contraseña errada: 401 con su propio texto

- **Decisión**: si la contraseña no coincide, 401 con `detail` "La contraseña no es correcta." y no se borra nada; el token sigue siendo válido. Sin sesión, con un token que no sirve o con una cuenta que ya no existe, 401 con "Inicia sesión para continuar." (el de `cuenta_actual`). 422 si falta la contraseña, viene vacía o supera 128 caracteres (el mismo tope que `SolicitudSesion`).
- **Razón**: es el contrato que ya consume la pantalla del rediseño (ADR-010), fijado por el coordinador el 09-12-2026, y coincide con el 401 de `/auth/sesion` ante credenciales incorrectas.
- **Riesgo para el cliente**: en la PWA, `pedirConSesion` (`apps/web/src/sesion/api.ts`) trata todo 401 como sesión perdida: borra el token y cierra la sesión. Si el cliente de la baja lo usa tal cual, un error de tipeo cerraría la sesión, contra FR-013. El cliente debe distinguir los dos 401 por el `detail` o no pasar por `pedirConSesion` para este caso (las cabeceras como `WWW-Authenticate` no son legibles por CORS). Se avisó al coordinador.
- **Alternativa descartada**: 403 para la contraseña errada (lo distingue sin leer el texto, pero no es lo que consume el cliente ya construido; una primera versión de esta rama lo usaba).
- **Fuerza bruta**: con un token robado se podría probar contraseñas en este endpoint, igual que hoy en `/auth/sesion` sin token. No hay límite de intentos en ninguno de los dos; el límite por IP (RNF-S-6) no está construido. Riesgo aceptado, igual al existente.

## D3. Orden: fotos primero, filas después, sin transacción abierta durante R2

- **Decisión**: en `apps/api/app/baja.py`, función `dar_de_baja(conn, almacen, cuenta_id)`:
  1. Lee las `imagen_key` de las ofertas de la cuenta y confirma (sin transacción abierta mientras se llama a R2, como la purga, 009).
  2. Borra esas fotos con `almacen.borrar_varias`. Si lanza una excepción (R2 caído, red, credenciales), todas cuentan como fallidas.
  3. En una transacción: `select 1 from usuario where id = … for update` (si no hay fila, otra solicitud ya la borró: devuelve `None`), `delete from oferta where user_id = … returning imagen_key` y `delete from usuario where id = …`. `reporte`, `confirmacion` y `evento_emisor` caen por `on delete cascade`; `oferta.revisado_por` de las ofertas que revisó queda en nulo (`on delete set null`), todo según la `0001`.
  4. Si el paso 3 borró ofertas cuya foto no estaba en la lista del paso 1 (se publicaron entre ambos pasos), intenta borrar esas fotos también.
- **Carrera con una publicación de la misma cuenta (revisión del PR #39)**: sin bloqueo, una publicación confirmada entre el `delete from oferta … returning` y el `delete from usuario` (o que esperaba con la cuenta bloqueada) caía por cascada sin que su foto apareciera en el `returning`, y la foto quedaba en el bucket público hasta el barrido de huérfanas. El `for update` del paso 3 choca con el `for no key update` de `bloquear_cuenta` (008, D3) y con el `key share` de la FK `oferta.user_id`: una publicación en curso termina antes y el `delete … returning` siguiente la ve (read committed); una posterior espera, ya no encuentra la cuenta y falla sin crear la oferta (`ofertas.py` borra su foto). Lo prueba `test_una_publicacion_en_curso_no_deja_su_foto` contra PostGIS.
- **Error de la base**: el router atrapa `psycopg.Error`, registra solo el tipo y responde 503 "No podemos eliminar tu cuenta en este momento. Inténtalo más tarde.", como los demás routers. Si falló después de borrar fotos, la cuenta sigue y se puede reintentar: borrar una foto que ya no existe no falla.
  5. Deja en el log una línea JSON con `evento`, cuántas ofertas y cuántas fotos fallidas, sin id ni correo (FR-010).
- **Si falla el borrado de una foto**: la baja sigue. La foto queda sin oferta y el barrido de huérfanas de la purga (009, D5: más de 24 h en el almacén y sin oferta) la borra en la primera ejecución después de cumplir 24 h desde su subida. Es la misma cota que la de una oferta vencida, así que no empeora la constitución IV. Mientras tanto nada la enlaza y su clave no es adivinable (003, D5). Se elige borrar igual porque negar la baja por una falla de R2 deja todos los datos personales de la cuenta (correo y hash) en la base, que es peor para la Ley 21.719 que una foto huérfana por horas. **Requiere que la purga corra en producción**, lo que depende de cargar sus secretos (009, T025; **Por confirmar**).
- **Almacén sin configurar**: si `FOTOS_BACKEND=r2` no tiene sus variables, o el disco local se usa en Vercel, `almacen()` responde 503. La baja también responde 503 ("No podemos eliminar tu cuenta en este momento. Inténtalo más tarde.") y no borra nada: es una falla de configuración que también impide publicar y purgar, y la persona puede reintentar.
- **Alternativas**: borrar las filas primero y las fotos después (si R2 falla, la foto queda igual de huérfana, pero sin haberlo intentado antes; el encargo pide fotos primero); negar la baja si una foto falla (deja la cuenta entera por una foto).

## D4. La sesión de una cuenta eliminada deja de servir sin cambios en `identidad.py`

- **Decisión**: no se toca `identidad.py`. `cuenta_actual` ya relee la cuenta de la base en cada solicitud (`estado_efectivo`, 008 D7) y responde 401 si no existe. Un JWT vigente de una cuenta eliminada queda sin efecto desde la solicitud siguiente.
- **Prueba**: `test_baja_cuenta.py` comprueba 401 en `/auth/yo`, `POST /ofertas` y una segunda baja con el token anterior.
- **Re-registro**: si alguien se registra con el mismo correo, la cuenta nueva tiene otro `id` (UUID aleatorio). El token viejo lleva el `id` antiguo en `sub` y sigue sin servir.

## D5. Lo que la baja no revierte

- **`n_reportes` de ofertas ajenas**: el reporte se borra por cascada, pero el contador de la oferta reportada no se recalcula y una oferta que ya quedó `oculta` no vuelve. Tampoco se revierte una advertencia ya registrada a quien publicó: `evento_emisor` no guarda a qué oferta corresponde (mismo límite que 008 D5). Recalcular exigiría bloquear ofertas ajenas en la baja; no vale la pena porque esas ofertas vencen y se purgan en ≤ 25 h.
- **Respaldos**: el respaldo horario guarda `usuario` y `evento_emisor` por 7 días (ADR-007). La cuenta eliminada sigue en las copias de hasta 7 días antes; si se restaura una, vuelve. Cómo reaplicar las bajas tras una restauración queda **Por confirmar** con el equipo; la retención residual de 7 días hay que declararla en la política de privacidad (PRD §11, "Conservación").

## D6. Última cuenta moderadora y re-registro tras una suspensión

- **Decisión**: ambos se permiten, como dicen los supuestos de la spec. No se agrega ninguna verificación.
- **Consecuencias**: sin moderadores, la cola de aprobación queda sin quien la atienda hasta que alguien asigne el rol directamente en la base (el MVP no tiene pantalla para asignar roles). Una cuenta suspendida puede darse de baja y volver con el mismo correo sin su historial; hoy basta otro correo para lo mismo (P-31). Ambos **Por confirmar** con el equipo.

## D7. PWA: nada en esta rama; cliente y pantalla son del rediseño (ADR-010)

- **Decisión**: esta rama no toca `apps/web`. El cliente de la baja (`apps/web/src/cuenta/baja.ts`) y la pantalla de cuenta (`/cuenta`, perfil) con "Eliminar mi cuenta", la confirmación por contraseña y el aviso al volver al mapa los construye la sesión del rediseño visual (ADR-010), por decisión del coordinador del 09-12-2026.
- **Para quien construye el cliente**: la respuesta exitosa es 204 sin cuerpo, y `pedir` (`sesion/api.ts`) intenta leer JSON en toda respuesta exitosa; el 401 de contraseña errada no debe cerrar la sesión (D2). Al terminar, conviene navegar al mapa antes de cerrar la sesión local, para que `RequiereSesion` no lleve a `/ingresar`: así funcionó una primera versión con pantalla propia, que se recorrió contra una API falsa local y se retiró de esta rama antes de integrar.

## D8. Sin migración

- **Decisión**: no se crea migración. Verificado en `db/migrations/0001_esquema_inicial.sql`: `oferta.user_id`, `reporte.user_id`, `confirmacion.user_id` y `evento_emisor.user_id` tienen `on delete cascade` a `usuario`, y `oferta.revisado_por` tiene `on delete set null`. La `0002` (seguridad por filas) y la `0004` no cambian esas claves. `reporte.oferta_id` y `confirmacion.oferta_id` tienen `on delete cascade` a `oferta`, así que los votos de otras personas sobre las ofertas de la cuenta también se borran.
