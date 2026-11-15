# Data Model: Mapa y lista de ofertas

La 005 no crea tablas ni filas: solo lee. El esquema es el de `db/migrations/0001_esquema_inicial.sql` y las categorías las fija `0003_categorias_provisionales.sql`.

## Qué se lee

| Tabla | Columnas | Condición |
|---|---|---|
| `oferta` | `id`, `descripcion`, `ubicacion`, `imagen_key`, `categoria_id`, `created_at`, `expires_at` | `estado = 'aprobada'`, `expires_at > now()`, dentro del radio (research D3) |
| `categoria` | `id`, `nombre`, `icono_slug` | unida por `categoria_id` |

## Solicitud: `ConsultaCercanas`

| Campo | Tipo | Regla |
|---|---|---|
| `lat` | número | finito, entre -90 y 90 |
| `lon` | número | finito, entre -180 y 180 |
| `radio_km` | entero | 1, 3, 5 o 10 (RB-8); 5 por defecto |

No se persiste ni se registra (constitución II).

## Respuesta: `OfertaPublicada` (una `Feature` GeoJSON)

| Campo | Origen |
|---|---|
| `geometry.coordinates` | `[ST_X, ST_Y]` de `ubicacion`: `[lon, lat]` |
| `properties.id` | `oferta.id` |
| `properties.descripcion` | `oferta.descripcion` |
| `properties.categoria` | `{id, nombre, icono_slug}` de `categoria` |
| `properties.foto_url` | `url_publica(oferta.imagen_key)` (contrato de fotos de la 003) |
| `properties.created_at`, `expires_at` | `oferta` |
| `properties.distancia_m` | `ST_Distance(ubicacion, punto)`, geodésica, en metros |

Nunca incluye datos de la cuenta, `imagen_key`, `estado` ni la revisión.

## En la PWA

- `OfertaCercana`: la `Feature` aplanada, con `lat`, `lon` y la distancia Haversine (`distanciaM`) calculada desde el origen de la persona.
- `origen`: la posición del dispositivo o `CENTRO_PREDEFINIDO`, con `esCentroPorDefecto`. Solo en memoria.
