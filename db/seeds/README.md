# Datos sintéticos (seeds)

Datos de prueba para el entorno local y para la demo en vivo de la defensa.

> **Nunca se cargan en producción.** Ni en Supabase ni en el CI (`db/migrations/README.md`; plan de desarrollo §7). `demo.sql` se detiene con un error si detecta los roles que crea Supabase, pero esa es una red de seguridad, no un permiso: córrelo solo contra la base de `docker compose`.

## Qué trae `demo.sql`

- **3 cuentas sintéticas**, con correos del dominio reservado `example.com`:

  | Correo | Rol | Para qué |
  |---|---|---|
  | `explorador@example.com` | `usuario` | Consultar el mapa, la lista y la ficha |
  | `publicador@example.com` | `usuario` | Publicar. Es la autora de todas las ofertas de la demo |
  | `moderador@example.com` | `moderador` | Aprobar o rechazar desde la cola |

  Las tres usan la contraseña de prueba **`radar-demo-2026`**. Son cuentas locales y ficticias: esta contraseña no sirve en ningún otro lado y no se reutiliza en producción. El hash es Argon2id, generado con `app.seguridad.hash_password`.

- **20 ofertas aprobadas** en las 7 categorías de la migración `0003`: 8 en Concepción centro, 6 en el Barrio Universitario, 4 en Talcahuano centro y 2 en Las Higueras (Talcahuano). Los locales y los precios son inventados.
- **3 ofertas pendientes**, una por zona, para mostrar la cola de moderación.
- Un evento `publicacion` en `evento_emisor` por cada oferta, como el que registra la API.

Ningún dato es de una persona real (Ley 21.719).

### Fechas

Todas las fechas son relativas a `now()`: cada oferta "se publicó" entre 8 minutos y 23 horas antes de la carga, y vence 24 horas después de su publicación, como las que crea la API. Por eso hay que **cargar el seed poco antes de la demo**. La oferta de la Pastelería Rincón Dulce vence unos 50 minutos después de la carga, a propósito: sirve para mostrar el aviso de "por vencer" y, más tarde, que lo vencido desaparece.

### Qué se ve desde Concepción centro

Con el radio máximo (10 km) desde la Plaza de la Independencia se ven las ofertas de Concepción centro, del Barrio Universitario y de Las Higueras. Las de Talcahuano centro quedan a unos 12 km: para verlas hay que consultar desde Talcahuano. Sirve para mostrar el filtro por radio (RB-8).

## Cómo cargarlo

Requiere la base de `docker compose`, con las migraciones `0001` a `0003` aplicadas.

```bash
docker compose up -d db
docker compose exec -T db psql -U radar -d radarofertas -v ON_ERROR_STOP=1 < db/seeds/demo.sql
```

Al final imprime cuántas ofertas quedaron por estado y categoría.

**Recargar** es correr el mismo comando: primero borra las cuentas de la demo y, en cascada, sus ofertas, votos y eventos, y luego las vuelve a crear con fechas frescas. No toca las cuentas ni las ofertas que hayas creado a mano. Para partir de cero: `docker compose down -v` y `docker compose up`.

## Fotos

La API guarda las fotos con `FOTOS_BACKEND=local` en un directorio del disco (`FOTOS_DIR`) y las sirve en `/ofertas/fotos/{clave}`. La base solo guarda la clave (`oferta.imagen_key`). Por eso, además del `.sql`, hay que copiar las fotos de `db/seeds/fotos/` a ese directorio.

Hay una foto por categoría, con nombre de clave válida para la API, y todas las ofertas de una categoría la comparten. Son imágenes generadas con IA para la demo, sin personas, marcas ni texto: no son fotos de locales reales. Están en WebP de 960 × 720 px, pesan entre 36 y 106 KB (el tope de la API es 500 KB) y no tienen metadatos EXIF, XMP ni ICC.

**Con la API en `docker compose`** (el directorio por defecto es `/tmp/radarofertas-fotos` dentro del contenedor):

```bash
docker compose exec api mkdir -p /tmp/radarofertas-fotos
docker compose cp db/seeds/fotos/. api:/tmp/radarofertas-fotos/
```

El directorio está dentro del contenedor: si el contenedor se recrea, hay que volver a copiarlas.

**Con la API corriendo fuera de Docker**, cópialas al `FOTOS_DIR` de tu `.env`, o al directorio por defecto:

```bash
cd apps/api
DIR=$(.venv/bin/python -c "from app.config import get_settings; print(get_settings().fotos_dir)")
mkdir -p "$DIR" && cp ../../db/seeds/fotos/*.webp "$DIR"/
```

En Windows, con `.venv/Scripts/python`.

**Si no copias las fotos**, todo lo demás funciona: el mapa, la lista y la cola muestran las ofertas, y `/ofertas/fotos/{clave}` responde 404. La ficha oculta la imagen que no carga y muestra el resto (categoría, tiempos, descripción y ruta).

Cuando exista la purga (RF-10), al borrar la primera oferta de una categoría borrará también la foto compartida. Se arregla volviendo a copiar las fotos.
