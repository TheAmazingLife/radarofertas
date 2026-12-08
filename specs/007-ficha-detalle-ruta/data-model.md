# Data Model: Ficha de detalle y ruta al local

La 007 no crea tablas, columnas ni migraciones: solo lee. El esquema es el de `db/migrations/0001_esquema_inicial.sql`, con las categorías de `0003_categorias_provisionales.sql`. El estado `oculta` llega con la 008 y la purga con la 009; esta especificación no las implementa.

El estado `oculta` todavía no existe en el esquema (la migración 0001 solo admite `pendiente`, `aprobada` y `rechazada`): la condición `estado = 'aprobada'` ya lo excluirá cuando la 008 lo agregue. `precio_ref` tampoco se entrega: su tipo y obligatoriedad siguen **por confirmar** (research D3), y la ficha muestra la descripción.

## Qué se lee

| Tabla | Columnas | Condición |
|---|---|---|
| `oferta` | `id`, `descripcion`, `ubicacion`, `imagen_key`, `categoria_id`, `created_at`, `expires_at` | `estado = 'aprobada'` y `expires_at > now()` (RB-9, RB-1) |
| `categoria` | `id`, `nombre`, `icono_slug` | unida por `categoria_id` |

Una sola fila, por clave primaria. No hay ordenamiento, distancia ni escritura.

## Respuesta: `DetalleOferta`

| Campo | Tipo | Origen |
|---|---|---|
| `id` | UUID | `oferta.id` |
| `descripcion` | texto | `oferta.descripcion` (1 a 140 caracteres, RF-3) |
| `categoria` | objeto `{id, nombre, icono_slug}` | `categoria` |
| `foto_url` | URL | `url_publica(oferta.imagen_key)` (contrato de fotos de la 003; P-9) |
| `created_at` | fecha y hora | `oferta.created_at` |
| `expires_at` | fecha y hora | `oferta.expires_at` (`created_at` + 24 h, P-2) |
| `lat`, `lon` | números | `ST_Y` y `ST_X` de `ubicacion` |

Nunca incluye `user_id`, correo, rol, `imagen_key`, `estado` ni datos de la revisión (FR-008; RNF-S-1).

## Reglas de entrega

| Situación | Respuesta |
|---|---|
| `estado = 'aprobada'` y `expires_at > now()` | 200 con `DetalleOferta` |
| Pendiente, rechazada, oculta, vencida o inexistente | 404 con `{"detail": "Esta oferta ya no está disponible."}` |
| Id con formato inválido | 404 con el mismo texto (research D4) |
| La base no responde | 503 con un mensaje que invita a reintentar |

No se distingue entre "no existe", "no está aprobada" y "venció": revelar la diferencia permitiría deducir información de ofertas que no deben mostrarse (FR-002).

## En la PWA

| Elemento | Contenido |
|---|---|
| `OfertaDetalle` | la respuesta aplanada: `id`, `descripcion`, `categoria`, `fotoUrl`, `createdAt`, `expiresAt`, `lat`, `lon` |
| `Ficha` | foto, categoría, descripción, "hace X", "quedan Y", la advertencia de disponibilidad y el botón "Ir al local" |
| Estado no disponible | "Esta oferta ya no está disponible" cuando el endpoint responde 404 o cuando el reloj supera `expiresAt` (FR-007) |

La ficha no guarda nada en el navegador ni envía la posición de la persona: "Ir al local" usa las coordenadas de la oferta (research D6).
