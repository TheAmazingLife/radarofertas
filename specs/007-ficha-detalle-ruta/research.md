# Research: Ficha de detalle y ruta al local

**Fecha**: 2026-12-07 · **Especificación**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Decisiones que el plan necesitaba cerrar. Las que el PRD ya había resuelto se citan y no se reabren: P-2 (las 24 h corren desde la creación) y P-9 (foto por dirección pública con nombre no adivinable), en el PRD §13.3.

## D1. La ficha es una ruta propia: `/oferta/:id`

- **Decisión**: una pantalla completa en la ruta `/oferta/:id`, enlazada desde el mapa y la lista. No lleva botón de compartir.
- **Razón**: se puede abrir, recargar y volver atrás; funciona igual desde el mapa y desde la lista, y deja la foto y el botón "Ir al local" con espacio. La eligió D. Soto (PO) el 07-12-2026. La dirección existe porque una ruta de React Router siempre la tiene, pero no se promociona para compartir: el PRD no lo pide y la especificación lo dejaba **por confirmar** (spec.md, supuestos).
- **Alternativas**: panel sobre el mapa (no se puede recargar ni enlazar desde la lista) y ficha expandida en la lista (el mapa queda sin ficha y la foto se ve pequeña).

## D2. Endpoint propio `GET /ofertas/{id}`

- **Decisión**: una ruta nueva en `consultas.py` que devuelve el detalle de una oferta por su id.
- **Razón**: la ficha se abre por dirección propia y debe poder recargarse sin depender de la consulta del mapa. Reusar `/ofertas/cercanas` obligaría a enviar una posición que la ficha no necesita y a filtrar en el cliente. El endpoint también concentra el control de estado y vigencia en un solo lugar (FR-002).
- **Alternativas**: incluir el detalle en la respuesta de `/ofertas/cercanas` (no sirve al recargar ni al abrir desde la lista en otra sesión); una ruta en `ofertas.py` (ese archivo es de la 003 y ya tiene `/ofertas/categorias` y `/ofertas/fotos/{clave}`).
- **Orden de routers**: `main.py` registra `ofertas.router` antes que `consultas.router`, así que `/ofertas/categorias` y `/ofertas/fotos/{clave}` siguen teniendo prioridad sobre `/ofertas/{id}`. No hace falta tocar `main.py`.
- **Consecuencia en la 005**: un `GET /ofertas/cercanas` (con la posición en la URL) ya no responde 405: el camino cae en `/ofertas/{id}`, el id no es un UUID y la respuesta es el 404 genérico. La posición se sigue ignorando y no se lee. Se ajustó la prueba de la 005 que fijaba el 405.

## D3. Forma de la respuesta: plana, sin datos de la cuenta

- **Decisión**: JSON plano con `id`, `descripcion`, `categoria` (`id`, `nombre`, `icono_slug`), `foto_url`, `created_at`, `expires_at`, `lat` y `lon`.
- **Razón**: son los campos que la ficha muestra (FR-004) y la ubicación que necesita "Ir al local" (FR-005). No se incluye `user_id`, correo ni ningún dato de la cuenta (FR-008; RNF-S-1). Tampoco `distancia_m`: la ficha no muestra distancia y no hay posición que medir. El modelo no tiene nombre del local; la ficha identifica el lugar por categoría, descripción y coordenadas.
- **Sobre `precio_ref`**: la columna existe, pero su tipo y obligatoriedad siguen **por confirmar** (comentario de `0001_esquema_inicial.sql`). La ficha cumple "descripción o precio" mostrando la descripción; el precio se agrega cuando esa decisión se cierre, sin cambiar el contrato ahora.
- **Alternativas**: reusar el `Feature` GeoJSON de la 005 (agrega una geometría que la ficha no necesita y `distancia_m` sin punto de referencia); devolver `estado` (no aporta a la persona y expone información interna).

## D4. Fuera de estado o vencida: 404 genérico

- **Decisión**: si la oferta no existe, está pendiente, rechazada, oculta o vencida, la respuesta es 404 con el mismo texto: "Esta oferta ya no está disponible." Un id con formato inválido también recibe 404, no 422.
- **Razón**: FR-002 pide una respuesta genérica que no revele la existencia (RB-9, RB-1). Distinguir 410, 403 o 422 permitiría deducir si una oferta existió o fue rechazada. El 404 es el mismo que ya usa `/ofertas/fotos/{clave}` para no revelar claves.
- **Alternativas**: 410 para vencidas (revela que existió); 422 para ids inválidos (distingue formato de inexistencia y repite el valor recibido en el cuerpo).

## D5. Tiempos: "hace X" y "quedan Y"

- **Decisión**: `formatearTiempoTranscurrido(createdAt, ahora)` devuelve "hace un momento" bajo 1 min, "hace N min" bajo 1 h y "hace N h" desde ahí, con horas completas. El tiempo restante sigue con `formatearTiempoRestante` de la 005 ("Quedan 21 h", "Quedan 35 min", "Vencida").
- **Razón**: RF-7 pide "hace 3 h" y "quedan 21 h" (PRD §5). Reusar la función existente evita dos formatos distintos para el mismo dato. Con `created_at` y `expires_at` a 24 h exactas (P-2), los dos textos son coherentes.
- **Alternativas**: mostrar la hora absoluta (menos útil en una oferta de un día); duplicar la función en `ficha/` (dos lugares que mantener).
- **Ubicación**: la función nueva va en `apps/web/src/mapa/formato.ts`, que ya concentra los textos de tiempo de la oferta, con sus casos en `formato.test.ts`.

## D6. "Ir al local": URL universal de Google Maps

- **Decisión**: `https://www.google.com/maps/dir/?api=1&destination={lat},{lon}` en un enlace normal (`<a>`), sin detección de plataforma ni temporizador.
- **Razón**: en Android e iPhone abre la aplicación de Google Maps si está instalada y el navegador si no, lo que cubre RF-7 y RF-7 EX-2 con un solo enlace. No usa clave de API ni cuota (constitución I) y se puede probar en escritorio. La eligió D. Soto (PO) el 07-12-2026.
- **Alternativas**: `geo:` en Android y `maps:` en iPhone con un temporizador de respaldo (abre la aplicación predeterminada, pero suma detección de plataforma y un temporizador difícil de probar); abrir Apple Maps en iPhone y Google Maps en Android (más código y un enlace distinto por plataforma).
- **Detalle**: las coordenadas se escriben con punto decimal y sin redondear, tal como vienen de la API. Si la oferta no tuviera coordenadas, el botón no se muestra; no es un caso posible con el esquema actual.

## D7. Refresco y vencimiento en pantalla

- **Decisión**: la ficha consulta al montarse y vuelve a consultar cuando la pestaña vuelve a ser visible (`visibilitychange`), igual que el mapa (P-36, ADR-006). Si la respuesta es 404, muestra "Esta oferta ya no está disponible". Si el reloj del dispositivo supera `expires_at` con la ficha abierta, muestra el mismo aviso sin esperar a la consulta. Un 503 o un fallo de red muestran un error con botón de reintento.
- **Razón**: cumple FR-007 ("al recargar") y evita que alguien camine a un local por una oferta vencida. No se agrega un temporizador de cuenta regresiva: el texto se recalcula al renderizar y con el refresco.
- **Alcance del error**: el aviso con botón de reintento reemplaza la ficha cuando todavía no hay datos en pantalla. Si la ficha ya está visible y el refresco falla, se conservan los datos y el reloj del dispositivo sigue marcando el vencimiento; la siguiente vuelta a la pestaña reintenta.
- **Alternativas**: consultar cada minuto (gasta cuota y no aporta); no refrescar (la ficha quedaría con datos viejos).

## D8. Sin caché

- **Decisión**: la respuesta lleva `Cache-Control: no-store`, como `/ofertas/cercanas`.
- **Razón**: ADR-006 y el ocultamiento inmediato de RF-9. Una ficha cacheada seguiría visible después de vencer u ocultarse.
- **Alternativas**: caché corta de borde (rompe la vigencia y el ocultamiento, y el PRD ya la descartó en C-14).
