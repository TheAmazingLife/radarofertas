# Research: Cola de aprobación

Decisiones de la especificación 004, tomadas el 15-11-2026. Las que precisan el PRD se envían a D. Soto (plan de desarrollo §4). No se citan mediciones: las metas de rendimiento quedan **por confirmar** (constitución V).

## D1. Una ruta por acción, sin cuerpo

- **Decisión**: `GET /moderacion/cola`, `POST /moderacion/ofertas/{id}/aprobar` y `POST /moderacion/ofertas/{id}/rechazar`.
- **Razón**: el cliente no elige el estado destino ni envía campo alguno, así que no hay nada que validar ni forma de pedir un `pendiente` o de tocar otra columna. Cada ruta hace una sola cosa y se prueba sola.
- **Alternativas**: `PATCH /moderacion/ofertas/{id}` con `{estado}` (obliga a validar el valor y deja abierta la puerta a estados que RF-15 no permite); `POST /moderacion/ofertas/{id}/revision` con `{decision}` (más flexible, pero ese espacio no se necesita mientras el rechazo no tenga motivo: FR-010, P-33).
- **Si P-33 se resuelve** con motivo de rechazo, `rechazar` recibe un cuerpo y el contrato cambia en un solo lugar.

## D2. Qué entrega la cola

- **Decisión**: ofertas con `estado = 'pendiente'` y `expires_at > now()`, ordenadas por `created_at` y, si empatan, por `id`. Cada una trae `id`, `descripcion`, `categoria {id, nombre}`, `foto_url`, `ubicacion {lat, lon}`, `created_at`, `expires_at` y `espera_segundos`. Va parametrizada y con `Cache-Control: no-store`.
- **`espera_segundos`** lo calcula la base (`now() - created_at`) y no el teléfono, para que un reloj desajustado no muestre esperas negativas o absurdas (FR-003). Sirve además para vigilar el disparador de R-15 (SC-005).
- **Tope de 100 ofertas por respuesta**: **valor propuesto**, no medido. Protege la función serverless si se acumulan pendientes; como la cola va de la más antigua a la más nueva, las que queden fuera aparecen al ir resolviendo. Por confirmar con el equipo.
- **Nunca** se entregan `user_id`, el correo ni `imagen_key` (FR-008). Tampoco `estado`: todas son pendientes.
- **Sin índice nuevo**: con las pocas filas que se esperan, ordenar por `created_at` no justifica un índice; medir queda para después de E3.

## D3. La revisión es un solo UPDATE condicionado

- **Decisión**: `update oferta set estado = $1, revisado_por = $2, revisado_at = now() where id = $3 and estado = 'pendiente' and expires_at > now() returning ...`. Si no actualiza ninguna fila, una segunda lectura distingue el motivo: la oferta no existe (404), ya estaba revisada (409, "Otro moderador ya revisó esta oferta.") o venció (409, "Esta oferta venció y ya no se puede revisar.").
- **Razón**: FR-007 y el caso límite de dos moderadores a la vez. PostgreSQL evalúa la condición `estado = 'pendiente'` al tomar el bloqueo de la fila, así que de dos `UPDATE` simultáneos solo uno la cumple. Es una sola ida a la base, lo que importa en una función serverless con conexión por solicitud (ADR-001).
- **Alternativas**: `SELECT ... FOR UPDATE` seguido de `UPDATE` (dos viajes y una transacción más larga); control de versión optimista con una columna nueva (exige migración y no aporta nada aquí).
- **Prueba**: ocho solicitudes simultáneas (aprobar y rechazar mezcladas) sobre la misma oferta: exactamente una responde 200 y el resto 409, y lo guardado coincide con la respuesta exitosa.

## D4. Una oferta vencida no se revisa

- **Decisión**: la condición `expires_at > now()` está en el `UPDATE` y en la cola.
- **Razón**: caso límite de la especificación. Aprobar algo vencido sería un cambio sin efecto, porque la consulta pública también excluye lo vencido (constitución IV); el moderador debe enterarse de que no pasó nada.

## D5. Un moderador puede revisar su propia oferta

- **Decisión**: se permite y queda registrado en `revisado_por`.
- **Razón**: el PRD no lo prohíbe (caso límite de la especificación). Con moderadores que son integrantes del equipo (P-1) y que también publican ofertas de prueba, prohibirlo bloquearía la demostración. Si el equipo decide lo contrario, es una condición más en el `UPDATE`. **Por confirmar**; avisar a D. Soto.

## D6. Sin migración

- **Decisión**: no se crea `0004`.
- **Razón**: `revisado_por` (con `on delete set null`) y `revisado_at` existen desde `0001`. Si se borra la cuenta del moderador, la oferta conserva su estado y `revisado_por` queda en `null` (con prueba).
- **Para quien integra**: anotar en `db/migrations/README.md` que `0004` quedó sin usar, como hizo la 006.

## D7. La foto de una oferta pendiente se muestra con `url_publica`

- **Decisión**: la cola usa `url_publica(imagen_key)`, como indica el contrato de la 003. La foto se muestra entera (`object-fit: contain`) y un toque la abre completa en otra pestaña, porque el moderador busca rostros y patentes (R-4).
- **Riesgo registrado, no resuelto aquí**: en R2 el bucket es público y la protección de una foto pendiente o rechazada es que su clave no se puede adivinar (P-9, 003 D5). Esa foto sigue accesible para quien conozca la clave hasta que la purga la borre, y la purga de pendientes y rechazadas es P-3, abierta. Avisar a D. Soto para el registro de riesgos.

## D8. Pantalla en la PWA

- **Decisión**: `/moderacion` dentro de `<RequiereSesion soloModerador>` (001). La cola se carga al abrir y con el botón "Recargar"; no se refresca sola.
- **Al decidir**, la oferta sale de la lista al volver la respuesta (no antes: así nunca se muestra como revisada una acción que falló). Si la API responde 409 o 404, la oferta también sale y se muestra el mensaje de la API. Con una acción en curso se bloquean los demás botones, para evitar dos toques seguidos.
- **Sin diálogo de confirmación al rechazar**: la revisión no se puede deshacer (FR-007), pero los dos botones van separados y con color distinto. Si la validación con moderadores muestra toques equivocados, se agrega confirmación. **Por confirmar**.
- **Sin aviso de ofertas nuevas** (P-32) ni actualización automática: el moderador pulsa "Recargar".
- **Ubicación**: coordenadas con un enlace "Ver ubicación" a OpenStreetMap en otra pestaña. Un mapa de Leaflet por tarjeta cargaría varios mapas a la vez en un teléfono; se descarta para E3.
- **Criterios de rechazo** (FR-009): un aviso fijo sobre la lista con rostros o patentes (R-4), spam evidente (R-2) y medicamentos con receta (RB-10).

## D9. Registro y datos personales

- **Decisión**: los logs de la 004 solo guardan el tipo de excepción de la base de datos. El id del moderador no se escribe y el contenido de la oferta tampoco. `RegistroSolicitudes` ya registra método, ruta (que incluye el id de la oferta, que no es un dato personal), código y latencia.
- **Prueba**: se ejecuta la cola y una aprobación con la captura de logs en `DEBUG` y se comprueba que no aparecen los correos, los ids de las cuentas ni la descripción.

## Para el PRD (enviar a D. Soto)

- **D5**: un moderador puede revisar sus propias ofertas (el PRD no lo prohíbe).
- **D7**: fotos pendientes y rechazadas accesibles por clave hasta la purga (relaciona P-3 y P-9).
- Que el aviso al moderador (P-32) y el registro de auditoría (P-42) siguen abiertos: sin aviso, la mediana de 15 min de R-15 depende de que el moderador abra la cola.
