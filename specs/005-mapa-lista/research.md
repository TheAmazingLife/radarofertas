# Research: Mapa y lista de ofertas

Decisiones de la especificación 005, tomadas el 15-11-2026 por C. Figueroa. Las que precisan el PRD se envían a D. Soto (plan de desarrollo §4).

## D1. La posición viaja en el cuerpo de un POST

- **Decisión**: `POST /ofertas/cercanas` con cuerpo JSON `{lat, lon, radio_km}`.
- **Razón**: FR-008 y la constitución II prohíben que la posición viaje en la URL. `RegistroSolicitudes` (`apps/api/app/registro.py`) ya registra la ruta sin la cadena de consulta, pero los registros de Vercel guardan la URL completa. Como ADR-006 prohíbe la caché de borde en las respuestas con ofertas, usar POST en vez de GET no tiene costo.
- **Alternativas**: GET con `?lat=&lon=` (deja la posición en los registros de Vercel); una cabecera propia (no es estándar y se registra en algunos proxies); enviar un rectángulo del mapa redondeado (sigue revelando la zona y complica el radio de RB-8).
- **Para el PRD**: responde P-37 (§13.2). Enviar a D. Soto.

## D2. Respuesta en GeoJSON con la distancia de referencia

- **Decisión**: un `FeatureCollection` (RFC 7946) con `Point [lon, lat]`. Cada `properties` trae `id`, `descripcion`, `categoria {id, nombre, icono_slug}`, `foto_url`, `created_at`, `expires_at` y `distancia_m`.
- **Razón**: FR-013 (RNF-C-2). `distancia_m` es `ST_Distance` sobre `geography`, la distancia geodésica de PostGIS: es la referencia con la que se valida el Haversine del cliente (P-40, CI-1). La categoría viaja ya resuelta para no hacer una segunda consulta.
- **Nunca** se entregan `user_id`, `revisado_por`, `revisado_at`, `imagen_key` ni `estado`, porque todas son aprobadas (Key Entities de la especificación).

## D3. Consulta

- **Decisión**: `estado = 'aprobada' and expires_at > now() and ST_DWithin(ubicacion, punto, radio_m)`, ordenada por `ST_Distance` y limitada a 500 filas. Va parametrizada.
- **Razón**: FR-002 y FR-003. `ST_DWithin` sobre `geography` usa el índice GIST existente. El tope protege la función serverless si se siembran más ofertas de las previstas; el pico esperado es 150 (PRD §2.3).
- **Sin migración `0005`**: los índices ya existen; medir con y sin índice queda para después de E3 (especificación, Assumptions).

## D4. Validación de la solicitud

- **Decisión**: `lat` en [-90, 90] y `lon` en [-180, 180], finitos; `radio_km` en {1, 3, 5, 10} (RB-8), 5 por defecto. Cualquier otro valor da 422.
- El rango de `lat` y `lon` se valida en el endpoint y no en el modelo de Pydantic: el 422 por defecto de FastAPI repite el valor recibido, y un `NaN` o un infinito no se puede escribir en JSON, así que la API respondía 500. El 422 propio responde "La ubicación no es válida." sin repetir la posición.
- **No** se filtra por área de servicio: alguien fuera del Gran Concepción recibe una colección vacía y ve "No hay ofertas cerca" (Edge Cases).

## D5. Haversine en el cliente

- **Decisión**: `haversine.ts` con radio terrestre medio de 6 371 008,8 m (radio medio R1 de la IUGG). La lista ordena y muestra con ese valor.
- **Razón**: P-40 (definitiva). La prueba compara contra `distancia_m` de PostGIS con tolerancia de 0,5 % (FR-007, SC-005). Los valores de referencia de la prueba se obtienen de PostGIS y se anota su origen: no se inventan.
- **Formato**: menos de 1 km en metros enteros ("300 m"); desde 1 km, con un decimal y coma ("1,2 km").

## D6. Agrupación de marcadores

- **Decisión**: un componente propio que crea `L.markerClusterGroup()` con `useMap()` y lo vacía y rellena cuando cambian las ofertas.
- **Razón**: Leaflet.markercluster es parte del stack (constitución) y ya está instalado; react-leaflet 4 no trae agrupación y los envoltorios de terceros tienen versiones atadas.

## D7. Refresco

- **Decisión**: se consulta al montar, con el botón "Recargar", en `visibilitychange` cuando la app vuelve a quedar visible y en `moveend` cuando el centro del mapa sale del círculo ya cargado (distancia Haversine al origen cargado mayor que el radio).
- **Razón**: P-36 y ADR-006 (FR-012) y RF-4 FA-1 (FR-005). Sin sondeo periódico, para cuidar las cuotas.
- La consulta por `moveend` usa el centro del mapa, no la posición de la persona; la distancia de la lista se sigue midiendo desde la persona o desde el centro predefinido.

## D8. Ubicación y centro predefinido

- **Decisión**: se reutiliza `pedirPosicion()` de `apps/web/src/captura/geolocalizar.ts` (002), importándola sin editarla. Si falla o se deniega, se usa `CENTRO_PREDEFINIDO` (`lib/config.ts`) y la lista lo indica (FR-003, historia 3).
- La posición queda solo en el estado de React: no va a `localStorage` ni a la API más allá del cuerpo de la consulta.

## D9. Respaldo del mapa base

- **Decisión**: si OSM falla en 3 teselas seguidas (evento `tileerror`), se cambia a las teselas de CARTO (`basemaps.cartocdn.com`, estilo *voyager*), con la atribución de OSM y de CARTO (FR-010, FR-014).
- **Por confirmar**: las condiciones de uso gratuito de CARTO para el piloto (constitución I).
