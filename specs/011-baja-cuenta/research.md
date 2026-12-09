# Research: Baja voluntaria de cuenta

**Fecha**: 2026-12-09 · **Especificación**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Decisiones de plan. Lo que el PRD ya decide se cita y no se reabre: la retención de las cuentas "hasta la baja voluntaria" (§8.4, SRS §5.3) y la baja como derecho del titular (§11). Lo que la spec dejó como supuesto del coordinador se precisa aquí.

## D1. Endpoint `DELETE /auth/cuenta` con la contraseña en el cuerpo

- **Decisión**: `DELETE /auth/cuenta`, con sesión (`Authorization: Bearer`) y cuerpo `{"password": "..."}`. Responde 204 sin cuerpo. Va en un router propio, `apps/api/app/routers/cuenta.py`, con el mismo prefijo `/auth` que `routers/auth.py`.
- **Razón**: la ruta sigue el estilo de `/auth/registro`, `/auth/sesion` y `/auth/yo` (001). Un router propio no edita `auth.py` (001/008) y deja el cambio en `main.py` en una línea. FastAPI acepta cuerpo en `DELETE`, y `fetch` también. La contraseña viaja en el cuerpo y nunca en la URL, que sí queda en los registros (`app/registro.py` registra la ruta).
- **Alternativas**: `POST /auth/cuenta/baja` (evita el cuerpo en `DELETE`, que RFC 9110 deja sin semántica definida, pero se aleja del supuesto del coordinador); contraseña en una cabecera (no tiene precedente en la API). Que Vercel entregue el cuerpo de un `DELETE` a la función queda **Por confirmar** en producción; si no lo hiciera, la API respondería 422 y no borraría nada.
- **Quién puede**: cualquier cuenta con sesión válida (`cuenta_actual`), incluso suspendida o moderadora (spec, FR-007 y FR-008). No usa `cuenta_activa`.

## D2. Contraseña errada: 403, no 401

- **Decisión**: si la contraseña no coincide, 403 con `detail` "La contraseña no es correcta." y no se borra nada. 401 queda solo para "sin sesión o sesión no válida" (incluida una cuenta que ya no existe). 422 si falta la contraseña o supera 128 caracteres (el mismo tope que `SolicitudSesion`).
- **Razón**: el supuesto del coordinador decía 401, pero en la PWA `pedirConSesion` (`apps/web/src/sesion/api.ts`) trata todo 401 como sesión perdida: borra el token y cierra la sesión. Con 401 un error de tipeo cerraría la sesión, contra FR-002 y FR-013. Con 403 el cliente distingue los dos casos sin leer cabeceras (las de CORS no exponen `WWW-Authenticate`). La sesión está probada; lo que falla es la confirmación de una acción, que es lo que expresa 403.
- **Alternativas**: 401 con un cliente que no use `pedirConSesion` (duplica la lógica de sesión y no distingue un token vencido de una contraseña errada); 422 (es para datos mal formados).
- **Fuerza bruta**: con un token robado se podría probar contraseñas en este endpoint, igual que hoy en `/auth/sesion` sin token. No hay límite de intentos en ninguno de los dos; el límite por IP (RNF-S-6) no está construido. Riesgo aceptado, igual al existente.

## D3. Orden: fotos primero, filas después, sin transacción abierta durante R2

- **Decisión**: en `apps/api/app/baja.py`, función `dar_de_baja(conn, almacen, cuenta_id)`:
  1. Lee las `imagen_key` de las ofertas de la cuenta y confirma (sin transacción abierta mientras se llama a R2, como la purga, 009).
  2. Borra esas fotos con `almacen.borrar_varias`. Si lanza una excepción (R2 caído, red, credenciales), todas cuentan como fallidas.
  3. En una transacción: `delete from oferta where user_id = … returning imagen_key` y `delete from usuario where id = …`. `reporte`, `confirmacion` y `evento_emisor` caen por `on delete cascade`; `oferta.revisado_por` de las ofertas que revisó queda en nulo (`on delete set null`), todo según la `0001`.
  4. Si el paso 3 borró ofertas cuya foto no estaba en la lista del paso 1 (se publicaron entre ambos pasos), intenta borrar esas fotos también.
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

## D7. PWA: solo la función cliente; la pantalla es del rediseño (ADR-010)

- **Decisión**: esta rama entrega `apps/web/src/cuenta/api.ts` con `eliminarCuenta(contrasena)` y su prueba. Usa `pedirConSesion` con `DELETE /auth/cuenta`: un 401 cierra la sesión local como cualquier solicitud protegida; un 403 (contraseña errada) solo rechaza con un `ErrorApi` cuyo `message` es el texto de la API. Al resolver, quien llama debe cerrar la sesión local (`cerrar()` de `useSesion`) y volver al mapa con un aviso.
- **204 sin tocar `sesion/api.ts`**: `pedir` intenta leer JSON en toda respuesta exitosa y un 204 no trae cuerpo. `eliminarCuenta` descarta ese único error que no es `ErrorApi`, que solo puede ocurrir tras una respuesta exitosa (los errores de red y los códigos de error ya llegan como `ErrorApi`). Si el equipo prefiere, `pedir` puede aceptar 204 de forma general en un cambio aparte.
- **Pantalla**: la pantalla de cuenta (`/cuenta`, perfil) con "Eliminar mi cuenta", la confirmación por contraseña y el aviso al volver al mapa la construye la sesión del rediseño visual (ADR-010), por decisión del coordinador del 09-12-2026. Una primera versión con pantalla propia, enlace en la barra y aviso se hizo y se retiró de esta rama antes de integrar; su recorrido contra una API falsa confirmó el orden que la pantalla debe seguir: navegar al mapa primero y cerrar la sesión después, para que `RequiereSesion` no lleve a `/ingresar`.
- **Archivos existentes de `apps/web` que se tocan**: ninguno.

## D8. Sin migración

- **Decisión**: no se crea migración. Verificado en `db/migrations/0001_esquema_inicial.sql`: `oferta.user_id`, `reporte.user_id`, `confirmacion.user_id` y `evento_emisor.user_id` tienen `on delete cascade` a `usuario`, y `oferta.revisado_por` tiene `on delete set null`. La `0002` (seguridad por filas) y la `0004` no cambian esas claves. `reporte.oferta_id` y `confirmacion.oferta_id` tienen `on delete cascade` a `oferta`, así que los votos de otras personas sobre las ofertas de la cuenta también se borran.
