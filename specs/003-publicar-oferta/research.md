# Research: Publicar una oferta

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md)

Decisiones técnicas del plan y sus alternativas. Las tres primeras de la tabla las tomó A. Bustos el 15-11-2026; las demás son del plan. Lo que depende de algo que todavía no existe (el bucket de R2) o de una comprobación pendiente queda escrito "Por confirmar".

| Tema | Decisión del 15-11-2026 |
|---|---|
| Categorías (P-25) | Catálogo **provisional** de 7 filas en la migración `0003` (D8) |
| Fotos en el entorno local (plan de desarrollo §6) | Disco local en desarrollo y CI; R2 en producción (D2) |
| Área de servicio (P-24) | Rectángulo Tomé–Lota, **aproximado** (D7) |

## D1. La foto viaja por la API, en un formulario multipart

**Decisión**: `POST /ofertas` recibe en una sola solicitud `multipart/form-data` la foto y los campos. La API valida, sube la foto al almacenamiento y crea la oferta.

**Razón**: es la secuencia del PRD §9.3 (paso 4: `PutObject` en R2 desde la API, luego `INSERT`). Una sola solicitud deja la validación entera en el servidor (FR-007), y la API puede comprobar el tipo real de la foto antes de guardarla (FR-006). La foto pesa 500 KB o menos (constitución III), muy por debajo del límite de 4,5 MB para el cuerpo de una solicitud a una función de Vercel (documentación de Vercel, "Functions limitations", consultada el 15-11-2026).

**Alternativas consideradas**:

- *URL prefirmada para subir directo a R2*: ahorra pasar la foto por la API, pero son dos solicitudes, la API no ve los bytes (no puede rechazar un PNG o una foto de 5 MB) y aparecen fotos subidas sin oferta si la segunda solicitud no llega. No está en ningún diagrama de E2.
- *JSON con la foto en base64*: un tercio más de peso y sin ventaja.

## D2. Dos backends de almacenamiento, elegidos por variable de entorno

**Decisión**: `app/fotos.py` define `AlmacenLocal` (un directorio del disco) y `AlmacenR2` (Cloudflare R2 por su API compatible con S3), con la misma interfaz: `guardar(clave, datos, tipo)` y `borrar(clave)`. `FOTOS_BACKEND` elige cuál; por defecto, `local`. Las rutas lo reciben como dependencia de FastAPI (`Depends(almacen)`), y las pruebas lo reemplazan.

**Razón**: la constitución exige un entorno local sin cuentas en la nube (RNF-P-1) y el CI no tiene credenciales de R2. Con el disco, quien desarrolla y el CI prueban el flujo completo; producción usa R2 como manda la constitución (principio I). El directorio por defecto está en la carpeta temporal del sistema: las ofertas viven 24 h, y así no hay que tocar `.gitignore`.

Con el backend local, la API sirve las fotos en `GET /ofertas/fotos/{clave}`, para que la 004 y la 005 las vean en desarrollo con la misma `url_publica()` que en producción.

**Riesgo cubierto**: en Vercel el disco es temporal. Si alguien despliega sin `FOTOS_BACKEND=r2`, las fotos se perderían sin aviso. La API detecta Vercel por la variable de sistema `VERCEL` (vale `1` en compilación y en ejecución según la documentación de Vercel, "System environment variables", consultada el 15-11-2026) y en ese caso responde 503 en vez de guardar. **Ojo**: Vercel solo entrega esa variable si el proyecto tiene marcada la opción "Enable access to System Environment Variables"; sin ella, la guardia no actúa. Se agregó en la implementación; no estaba en el plan del 15-11-2026.

**Alternativas consideradas**:

- *Un bucket de R2 de desarrollo*: exige cuenta y credenciales en cada computador y en el CI; contradice RNF-P-1.
- *MinIO u otro servidor compatible con S3 en un contenedor*: probaría el mismo código que producción, pero obliga a cambiar `docker-compose.yml` (de la 006) y el CI, y suma un servicio a cuatro días de E3.

## D3. `boto3`, importado solo cuando se usa R2

**Decisión**: `AlmacenR2` usa `boto3` con `endpoint_url` de R2 y `region_name="auto"`, como el ejemplo de Cloudflare ("R2 · boto3", consultado el 15-11-2026). Se importa dentro de la función que crea el cliente, no al cargar el módulo, y el cliente se reutiliza entre solicitudes de una misma instancia.

**Razón**: `boto3` es pesado de importar; las consultas públicas (005) comparten el proceso y no deben pagar ese arranque en frío (RNF-R-4).

**Por confirmar**: el cliente se crea con `request_checksum_calculation="when_required"` y `response_checksum_validation="when_required"`, para que `boto3` solo calcule sumas de verificación cuando la operación las exige. Se hizo de memoria, porque versiones recientes de `boto3` cambiaron ese comportamiento por defecto y hubo reportes de incompatibilidad con R2; la página de Cloudflare para `boto3` no lo menciona. Esas opciones existen desde `boto3` 1.36 (por eso `requirements.txt` pide `boto3>=1.36`). Si hacen falta o sobran se confirma cuando exista el bucket (006). Hasta entonces, el backend R2 solo está probado con un cliente falso.

**Alternativas consideradas**: *firmar las solicitudes a mano con `httpx`*: menos peso, pero implementar SigV4 es código de seguridad propio sin necesidad.

## D4. Orden: guardar la foto, insertar, y compensar si falla

**Decisión**:

1. Validar todo (campos, área, foto, categoría) antes de tocar el almacenamiento.
2. Guardar la foto. Si falla, 503 y no se crea nada.
3. En una sola transacción: `insert` en `oferta` e `insert` en `evento_emisor`.
4. Si la transacción falla, borrar la foto (compensación) y responder 503.

**Razón**: FR-012 pide que no quede una oferta sin foto ni una foto sin oferta. Una oferta nunca apunta a una foto que no existe, porque la foto se guarda primero. La oferta y su evento van juntos en la transacción: o están los dos o ninguno.

**Límite conocido**: si falla la base de datos y además falla el borrado compensatorio, queda una foto sin oferta. Se registra en el log solo la clave (sin datos personales). La purga (RF-10, después de E3) debería barrer las claves del almacenamiento que no estén en `oferta`.

**Alternativas consideradas**: *insertar primero y subir después*: si la subida falla hay que borrar la fila, y entre medio la cola de la 004 podría mostrar una oferta sin foto.

## D5. Clave de la foto no adivinable

**Decisión**: `secrets.token_urlsafe(16)` (128 bits aleatorios, 22 caracteres) más la extensión del tipo real. Sin relación con el id de la oferta ni de la cuenta.

**Razón**: P-9 decidió servir las fotos por dirección pública con nombre no adivinable (PRD §13.3, provisional para E3). Las fotos pendientes o rechazadas no se pueden encontrar probando nombres.

## D6. Validar la foto por su contenido

**Decisión**: la API lee como máximo 500 KB + 1 byte de la foto recibida; si hay más, 413. (El servidor ya recibió el archivo completo; lo que se evita es cargarlo entero en memoria.) El tipo se decide por los bytes iniciales (JPEG: `FF D8 FF`; WebP: `RIFF....WEBP`), no por el `Content-Type` que manda el cliente; cualquier otra cosa, 415.

**Razón**: FR-006 y RNF-S-5. El cliente (002) ya garantiza ambas cosas, pero el servidor no puede confiar en él. El límite es el mismo `PESO_MAXIMO` de `apps/web/src/captura/comprimir.ts`.

**Fuera de alcance**: comprobar en el servidor que la foto no trae EXIF de GPS. La constitución (principio III) deja esa limpieza en el cliente y prohíbe moverla al servidor.

## D7. Área de servicio: rectángulo Tomé–Lota (provisional)

**Decisión**: latitud de −37,15 a −36,50 y longitud de −73,25 a −72,85, bordes incluidos. Una sola constante por lado: `AREA_SERVICIO` en `apps/api/app/routers/ofertas.py` y en `apps/web/src/publicar/areaServicio.ts`. La API rechaza con 422 y un mensaje que pide mover el pin (RF-3 EX-2); la PWA hace la misma comprobación antes de enviar.

**Razón**: P-24 se decidió como un rectángulo que cubra el Gran Concepción, con los límites fijados en este plan (PRD §13.3). La intención es cubrir de Tomé por el norte a Lota por el sur.

**Por confirmar**: los cuatro límites son **aproximados**. Hay que comprobarlos sobre OpenStreetMap antes de integrar, y si cambian, cambiar las dos constantes. La comprobación se escribe como "en el borde o dentro", y una coordenada no numérica o `NaN` queda fuera.

**Alternativas consideradas**: *polígono con PostGIS (`ST_Covers`)*: es lo que el SRS sugiere a futuro (P-24 hablaba de polígono), pero nadie ha dibujado el polígono y un rectángulo basta para E3.

## D8. Catálogo provisional de categorías en la migración `0003`

**Decisión**: siete filas con ids 1 a 7 en `db/migrations/0003_categorias_provisionales.sql` (número reservado para la 003, plan de desarrollo §7):

| id | Nombre | `icono_slug` | Origen |
|---|---|---|---|
| 1 | Alimentos y abarrotes | `abarrotes` | Propuesta, **provisional** |
| 2 | Frutas y verduras | `frutas-verduras` | Propuesta, **provisional** |
| 3 | Carnes, lácteos y congelados | `carnes-lacteos` | Propuesta, **provisional** |
| 4 | Panadería y pastelería | `panaderia` | Propuesta, **provisional** |
| 5 | Farmacias y cuidado personal | `farmacia` | SRS RF-3 (PRD §8.1) |
| 6 | Hogar y limpieza | `hogar` | Propuesta, **provisional** |
| 7 | Otros | `otros` | Propuesta, **provisional** |

**Razón**: sin categorías no se guarda ninguna oferta. Los datos de prueba (`db/seeds/`) no llegan a Supabase ni al CI (plan de desarrollo §7), así que una categoría que solo esté en los seeds no sirve para la demostración. Los ids quedan fijos: si el equipo cambia los nombres, va en una migración nueva con `update`.

**Sigue por confirmar** (P-25): los seis nombres propuestos, con A. Ibacache y D. Soto, y cómo se excluyen los medicamentos con receta (RB-10). Este catálogo no lo resuelve; por ahora queda en manos del moderador (004).

## D9. Idempotencia con un id generado por el cliente

**Decisión**: el cliente genera un UUID por borrador y lo manda como campo `id`. Si esa misma cuenta ya publicó ese `id`, la API responde 200 con la oferta existente, sin guardar otra foto ni otro evento. Si el `id` es de otra cuenta, 409. Si dos solicitudes con el mismo `id` llegan a la vez, la segunda choca con la llave primaria, borra su foto y responde la existente. El campo es opcional: sin `id`, la API genera uno.

**Razón**: el caso borde "doble toque en Publicar" y FR-013 (reintentar tras una falla de conexión). Si la respuesta se perdió pero la oferta sí se creó, el reintento no la duplica. El botón deshabilitado mientras se envía cubre el doble toque en la misma pantalla, pero no el reintento.

## D10. Borrador en memoria, a nivel de módulo

**Decisión**: `apps/web/src/publicar/borrador.ts` guarda en una variable del módulo la captura (foto y pin), la descripción, la categoría, el `id` del borrador y el id de la cuenta. Se actualiza en cada cambio y se descarta al publicar. Si inicia sesión otra cuenta, el borrador anterior se descarta.

**Razón**: cuando vence la sesión, `RequiereSesion` desmonta `/publicar` y lleva a `/ingresar`; al volver, la foto y el pin siguen ahí (historia 3, FR-013). Un `Blob` no cabe en `localStorage` (contrato 002 → 003), y guardar la foto en IndexedDB sería el borrador sin conexión (RF-3 EX-3), que está fuera del MVP. Si se recarga la página, el borrador se pierde.

## D11. Mensajes de error como texto

**Decisión**: la API valida los campos a mano y responde `detail` como texto ("La descripción puede tener hasta 140 caracteres."), no con la validación automática de FastAPI, cuyo `detail` es una lista técnica. `apps/web/src/sesion/api.ts` ya muestra el texto tal cual.

**Razón**: historia 2. Los textos van en español de Chile. La descripción se cuenta en caracteres (puntos de código) en los tres lados: la PWA (`[...texto].length`), Python (`len`) y la restricción de la base (`char_length`).

## D12. Precio solo como texto

**Decisión**: "descripción o precio" es un único texto de 1 a 140 caracteres; `oferta.precio_ref` queda nulo.

**Razón**: la especificación lo deja a criterio del plan y el tipo de `precio_ref` sigue por confirmar en el esquema (`0001`). Extraer un número del texto no lo pide ningún requisito de E3.

## D13. Nada de contenido en los logs

**Decisión**: el código de la 003 no escribe en el log la descripción, las coordenadas ni el id de la cuenta. Solo queda la línea de `RegistroSolicitudes` (ruta, código, latencia) y, si falla la compensación, la clave de la foto. Una prueba lo comprueba.

**Razón**: constitución II y contrato de identidad de la 001.
