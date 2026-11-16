# Quickstart: validar la cola de aprobación

## Requisitos

- Base local con las migraciones (`docker compose up db`), la API (`apps/api`) y la PWA (`apps/web`) arriba según `AGENTS.md`. **Nunca contra Supabase**: las pruebas y este recorrido modifican datos.
- No hay migración nueva: basta con la `0001` a la `0003`.

## Pruebas automáticas

```bash
# apps/api, con el Python del entorno virtual y la base arriba (docker compose up db)
python -m pytest tests/test_moderacion.py
python -m flake8
python -m pytest --cov=app

# apps/web
npm run lint && npm run typecheck && npm test && npm run build
```

Sin la base local, Pytest omite las pruebas de integración ("skipped") y **eso no valida nada**: en el CI corren siempre. Para una validación real hay que verlas pasar con la base arriba.

## Preparar el recorrido manual

1. Levantar la base y la API (`docker compose up --build`) y la PWA (`npm run dev`).
2. En `http://localhost:5173/registro`, crear dos cuentas: `publicadora@example.com` y `moderadora@example.com`.
3. Dar el rol a la segunda (el rol se asigna directo en la base, ver 001):

   ```bash
   docker compose exec db psql -U radar radarofertas -c "update usuario set rol = 'moderador' where email = 'moderadora@example.com'"
   ```

   El rol se lee al restablecer la sesión: **recargar la página** (o cerrar sesión y volver a ingresar).
4. Crear tres ofertas pendientes de distinta antigüedad. Opción A: publicarlas desde `/publicar` con la cuenta `publicadora` (003). Opción B, sin cámara, directo en la base (las fotos de estas ofertas no existen, así que la imagen aparece rota; el resto del flujo se valida igual):

   ```bash
   docker compose exec db psql -U radar radarofertas -c "
   insert into oferta (descripcion, ubicacion, imagen_key, categoria_id, user_id, created_at, expires_at)
   select v.descripcion, ST_SetSRID(ST_MakePoint(-73.0503, -36.827), 4326)::geography, v.clave, 4, u.id,
          now() - v.antiguedad, now() - v.antiguedad + interval '24 hours'
   from usuario u,
        (values ('Pan amasado 2x1', 'AAAAAAAAAAAAAAAAAAAAAA.jpg', interval '30 minutes'),
                ('Tomates a \$500',  'BBBBBBBBBBBBBBBBBBBBBB.jpg', interval '10 minutes'),
                ('Detergente 30%',  'CCCCCCCCCCCCCCCCCCCCCC.jpg', interval '2 minutes')) as v(descripcion, clave, antiguedad)
   where u.email = 'publicadora@example.com'"
   ```

## Escenarios

| # | Pasos | Resultado esperado | Fuente |
|---|---|---|---|
| 1 | Sin sesión, abrir `/moderacion` | Lleva a `/ingresar` | Historia 3, escenario 1 |
| 2 | Con la cuenta `publicadora`: mirar la barra y abrir `/moderacion` | No hay enlace "Moderación"; la dirección te devuelve a `/` | Historia 3, escenario 2 |
| 3 | Con la cuenta `moderadora`, abrir "Moderación" | Aparecen las tres ofertas, la más antigua primero: Pan amasado, Tomates, Detergente, con "Hace 30 min", "Hace 10 min" y "Hace 2 min" (±1 min) | Historia 1, escenario 1; FR-002, FR-003 |
| 4 | Mirar el aviso sobre la lista | Menciona rostros o patentes, spam evidente y medicamentos con receta | FR-009 |
| 5 | Mirar cada tarjeta | Foto, categoría, descripción, espera y "Ver ubicación"; no aparece el correo de quien publicó | FR-003, FR-008 |
| 6 | Aprobar "Pan amasado 2x1" | Sale de la cola. En `/` pulsar "Recargar": aparece en el mapa y en `/lista` | Historia 1, escenarios 2 y 3 |
| 7 | Rechazar "Tomates a $500" | Sale de la cola. No aparece en `/` ni en `/lista`, ni tras recargar | Historia 2, escenario 1 |
| 8 | Abrir la cola en dos pestañas. En la primera aprobar "Detergente"; en la segunda rechazarlo | La segunda muestra "Otro moderador ya revisó esta oferta." y la oferta sale; en la base sigue `aprobada` | Historia 2, escenario 2; FR-007 |
| 9 | Con la cola vacía, pulsar "Recargar" | "No hay ofertas pendientes." | Historia 1, escenario 4 |
| 10 | Crear una oferta pendiente, dejarla abierta en la cola y vencerla en la base (`update oferta set expires_at = now() - interval '1 minute' where estado = 'pendiente'`); pulsar Aprobar | "Esta oferta venció y ya no se puede revisar."; la oferta sale. Tras "Recargar" no vuelve | Edge case |
| 11 | Suspender a la moderadora (`update usuario set estado = 'suspendido' where email = 'moderadora@example.com'`) y pulsar "Recargar" | Error: la cuenta está suspendida; no puede revisar. Sin recargar sesión | FR-001; edge case |
| 12 | Registro de la revisión (abajo) | Cada oferta revisada tiene quién y cuándo | FR-006, SC-004 |
| 13 | Revisar la salida de la API tras los pasos anteriores | No aparecen correos ni descripciones | Constitución II |

## Comprobar lo guardado (escenario 12)

```bash
docker compose exec db psql -U radar radarofertas -c "select o.descripcion, o.estado, u.email as revisado_por, o.revisado_at from oferta o left join usuario u on u.id = o.revisado_por order by o.created_at"
```

Espera de cada oferta antes de decidir (SC-005), con los datos guardados:

```bash
docker compose exec db psql -U radar radarofertas -c "select descripcion, revisado_at - created_at as espera from oferta where revisado_at is not null"
```

## Comprobar por la API (sin la PWA)

Con la API en `localhost:8000` y las cuentas del paso 2 (Git Bash o macOS/Linux):

```bash
TOKEN=$(curl -s -X POST localhost:8000/auth/sesion -H 'Content-Type: application/json' \
  -d '{"email":"moderadora@example.com","password":"<tu clave>"}' | python -c "import sys,json;print(json.load(sys.stdin)['token'])")

curl -s localhost:8000/moderacion/cola                               # 401: sin sesión
curl -s -H "Authorization: Bearer $TOKEN" localhost:8000/moderacion/cola
curl -s -X POST -H "Authorization: Bearer $TOKEN" localhost:8000/moderacion/ofertas/<id>/aprobar
curl -s -X POST -H "Authorization: Bearer $TOKEN" localhost:8000/moderacion/ofertas/<id>/aprobar   # 409 la segunda vez
```

También se puede explorar en `http://localhost:8000/docs` (botón "Authorize" con el token).

## Pendiente de validar en el despliegue

- **SC-002** (aprobada visible en el mapa de otro teléfono en 5 s o menos): se mide con el método que resuelva P-23. **Por confirmar**.
- La foto de una oferta pendiente con R2 real (006): **por confirmar**.

El contrato está en [contracts/moderacion.openapi.yaml](contracts/moderacion.openapi.yaml).
