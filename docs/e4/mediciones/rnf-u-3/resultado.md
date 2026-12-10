# Medición de RNF-U-3: tamaño de los controles en la PWA de producción

| Dato | Valor |
|---|---|
| Fecha y hora (UTC) | 2026-12-10T15:59:58+00:00 a 2026-12-10T16:00:30+00:00 |
| Navegador | Chromium 158.0.8127.107 (`/usr/bin/chromium-browser`, headless, Playwright) |
| URL | <https://radarofertas-web.vercel.app> |
| Dispositivo emulado | 390 × 844, deviceScaleFactor 3, isMobile, hasTouch (teléfono de ~6") |
| Datos en el mapa al medir (estado inicial) | 4 marcadores: 1 pin(es) individual(es) y 3 grupos que suman 11 ofertas; la lista mostraba 14 ofertas (los pines dependen del encuadre del mapa) |
| Peticiones de escritura abortadas | 0 |

Requisito: RNF-U-3, «Controles ≥ 48 × 48 px CSS» (PRD §6.4 Usabilidad y accesibilidad; quickstart de la 002, fila 18).

## Método

- Script `medir.py` (Python + Playwright) contra producción, **sin sesión y en solo lectura**: toda petición que no sea GET, HEAD u OPTIONS se aborta y se registra, salvo `POST /ofertas/cercanas`, que el mapa envía solo para consultar las ofertas cercanas. No se escribió en ningún campo ni se tocaron Confirmar, Reportar, Compartir ni Cómo llegar.
- Pantallas: mapa (inicio), mapa con el panel de radio abierto, mapa con el chip de ubicación expandido, mapa con la tarjeta de una oferta (tocando un pin individual), lista, ficha de una oferta, destino de «Publicar» sin sesión, ingresar, registro, cuenta sin sesión, términos y privacidad.
- Elementos medidos: `button`, `a[href]`, `input` no oculto, `select`, `textarea`, `[role=button]`, `[role=link]`, `[role=tab]`, `[tabindex="0"]`, controles de Leaflet (`.leaflet-control a`) y pines (`.leaflet-marker-icon`).
- Se cuenta un elemento si `checkVisibility()` es verdadero y su `getBoundingClientRect()` no es nulo, aunque esté fuera de la pantalla (por ejemplo, filtros del carrusel horizontal o controles más abajo en la página): su tamaño no depende de la posición. Se excluyen los de 1 px o menos (texto solo para lectores de pantalla).
- Cumple si ancho ≥ 48 y alto ≥ 48 px CSS, comparando los valores sin redondear.
- El contenedor del mapa de Leaflet (`tabindex=0`, ocupa casi toda la pantalla) no es un control y se excluye del conteo. Los enlaces dentro de una línea de texto (por ejemplo, la atribución del mapa) se cuentan como controles y se marcan aparte, porque WCAG 2.2 (criterio 2.5.8) los exime.
- Área táctil efectiva: para los que no cumplen se anota el ancestro que sí recibe el toque (`label`, `a`, `button`, `[role=button]` o el `label` del `input`). Es solo informativo y no se cuenta como cumplimiento. Un `div` contenedor no cuenta, porque su relleno no activa el control.
- Veredicto: Cumple si ningún control falla; No cumple si falla más de la mitad; si no, Cumple parcialmente.
- El PRD indica como verificación la auditoría «tap targets» de Lighthouse y una revisión en un teléfono de 6". Esta medición no es esa auditoría ni una prueba con usuarios: mide las cajas con `getBoundingClientRect` en un navegador emulado.

## Resumen por pantalla

| # | Pantalla | URL | Controles | Cumplen | No cumplen | De ellos, enlaces en línea |
|---|---|---|---|---|---|---|
| 1 | Mapa (inicio), estado inicial sin sesión ni permiso de ubicación | `/` | 24 | 19 | 5 | 2 |
| 2 | Mapa con el panel «Radio de búsqueda» abierto | `/` | 28 | 23 | 5 | 2 |
| 3 | Mapa con el chip de ubicación expandido | `/` | 25 | 20 | 5 | 2 |
| 4 | Mapa con la tarjeta de una oferta abierta (tocando un pin) | `/` | 28 | 23 | 5 | 2 |
| 5 | Lista de ofertas | `/lista` | 32 | 31 | 1 | 0 |
| 6 | Ficha de una oferta (/oferta/8281ef2e-f632-42e3-904d-722e6bddc1d0) | `/oferta/8281ef2e-f632-42e3-904d-722e6bddc1d0` | 7 | 6 | 1 | 0 |
| 7 | Destino de «Publicar» sin sesión (https://radarofertas-web.vercel.app/ingresar) | `/ingresar` | 7 | 7 | 0 | 0 |
| 8 | Crear cuenta | `/registro` | 10 | 7 | 3 | 2 |
| 9 | cuenta-sin-sesion | — | No medida: «Mi cuenta» sin sesión: redirige a /ingresar, la misma pantalla que la #7; no se vuelve a contar | | | |
| 10 | Términos de uso | `/terminos` | 4 | 3 | 1 | 0 |
| 11 | Política de privacidad | `/privacidad` | 4 | 3 | 1 | 0 |
| | **Total (con repeticiones del encabezado y la barra en cada pantalla)** | | **169** | **142** | **27** | |

## Controles que no cumplen

### 1. Mapa (inicio), estado inicial sin sesión ni permiso de ubicación

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |
| Zoom in | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-in` | 44 × 44 | control | sí | — |
| Zoom out | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-out` | 44 × 44 | control | sí | — |
| Leaflet | `div.leaflet-control-attribution.leaflet-control > a[href="https://leafletjs.com"]` | 54.3 × 15 | enlace-en-linea | sí | — |
| OpenStreetMap | `div.leaflet-control-attribution.leaflet-control > a[href="https://www.openstreetmap.org/copyright"]` | 89.4 × 15 | enlace-en-linea | sí | — |

### 2. Mapa con el panel «Radio de búsqueda» abierto

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |
| Zoom in | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-in` | 44 × 44 | control | sí | — |
| Zoom out | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-out` | 44 × 44 | control | sí | — |
| Leaflet | `div.leaflet-control-attribution.leaflet-control > a[href="https://leafletjs.com"]` | 54.3 × 15 | enlace-en-linea | sí | — |
| OpenStreetMap | `div.leaflet-control-attribution.leaflet-control > a[href="https://www.openstreetmap.org/copyright"]` | 89.4 × 15 | enlace-en-linea | sí | — |

### 3. Mapa con el chip de ubicación expandido

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |
| Zoom in | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-in` | 44 × 44 | control | sí | — |
| Zoom out | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-out` | 44 × 44 | control | sí | — |
| Leaflet | `div.leaflet-control-attribution.leaflet-control > a[href="https://leafletjs.com"]` | 54.3 × 15 | enlace-en-linea | sí | — |
| OpenStreetMap | `div.leaflet-control-attribution.leaflet-control > a[href="https://www.openstreetmap.org/copyright"]` | 89.4 × 15 | enlace-en-linea | sí | — |

### 4. Mapa con la tarjeta de una oferta abierta (tocando un pin)

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |
| Zoom in | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-in` | 44 × 44 | control | sí; tapado por `article.rounded-3xl.bg-surface-container-lowest > div.grid.grid-cols-2.gap-space-sm` | — |
| Zoom out | `div.leaflet-control-zoom.leaflet-bar > a[href="#"].leaflet-control-zoom-out` | 44 × 44 | control | sí; tapado por `div.grid.grid-cols-2 > a[href="/oferta/8281ef2e-f632-42e3-904d-722e6bdd"].inline-flex.min-h-12.min-w-12` | — |
| Leaflet | `div.leaflet-control-attribution.leaflet-control > a[href="https://leafletjs.com"]` | 54.3 × 15 | enlace-en-linea | sí | — |
| OpenStreetMap | `div.leaflet-control-attribution.leaflet-control > a[href="https://www.openstreetmap.org/copyright"]` | 89.4 × 15 | enlace-en-linea | sí | — |

### 5. Lista de ofertas

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |

### 6. Ficha de una oferta (/oferta/8281ef2e-f632-42e3-904d-722e6bddc1d0)

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |

### 8. Crear cuenta

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Acepto los términos y la política de privacidad. | `label.flex.min-h-12 > input[type=checkbox].size-6.shrink-0.accent-primary` | 24 × 24 | control | sí | `form.flex.flex-col > label.flex.min-h-12.cursor-pointer` 358 × 64 |
| términos | `span > a[href="/terminos"].font-semibold.text-on-surface.underline` | 59.8 × 17 | enlace-en-linea | sí | — |
| política de privacidad | `span > a[href="/privacidad"].font-semibold.text-on-surface.underline` | 235.1 × 37 | enlace-en-linea | sí | — |

### 10. Términos de uso

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |

### 11. Política de privacidad

| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |
|---|---|---|---|---|---|
| Ingresar | `div.flex.shrink-0 > a[href="/ingresar"].ml-1.inline-flex.min-h-10` | 114 × 40 | control | sí | — |

### Lista consolidada (sin repetir entre pantallas)

| Etiqueta o texto | Ancho × alto (px CSS) | Tipo | Pantallas |
|---|---|---|---|
| Ingresar | 114 × 40 | control | mapa, mapa-panel-radio, mapa-chip-ubicacion, mapa-tarjeta-oferta, lista, ficha, terminos, privacidad |
| Zoom in | 44 × 44 | control | mapa, mapa-panel-radio, mapa-chip-ubicacion, mapa-tarjeta-oferta |
| Zoom out | 44 × 44 | control | mapa, mapa-panel-radio, mapa-chip-ubicacion, mapa-tarjeta-oferta |
| Leaflet | 54.3 × 15 | enlace-en-linea | mapa, mapa-panel-radio, mapa-chip-ubicacion, mapa-tarjeta-oferta |
| OpenStreetMap | 89.4 × 15 | enlace-en-linea | mapa, mapa-panel-radio, mapa-chip-ubicacion, mapa-tarjeta-oferta |
| Acepto los términos y la política de privacidad. | 24 × 24 | control | registro |
| términos | 59.8 × 17 | enlace-en-linea | registro |
| política de privacidad | 235.1 × 37 | enlace-en-linea | registro |

## Notas

- Controles que cumplen con su caja táctil, pero cuyo dibujo visible (la píldora o el círculo, tomado como el primer hijo con color de fondo; no se calcula para los pines) es menor de 48 px. El toque se recibe en toda la caja del botón, así que no afecta el cumplimiento:
  - Radio de búsqueda: 5 km. Cambiar (mapa): caja 83.9 × 48, dibujo 83.9 × 40.
  - Todas (mapa): caja 91.8 × 48, dibujo 91.8 × 40.
  - Alimentos y abarrotes (mapa): caja 201.4 × 48, dibujo 201.4 × 40.
  - Carnes, lácteos y congelados (mapa): caja 253.6 × 48, dibujo 253.6 × 40.
  - Farmacias y cuidado personal (mapa): caja 256.1 × 48, dibujo 256.1 × 40.
  - Frutas y verduras (mapa): caja 170.4 × 48, dibujo 170.4 × 40.
  - Hogar y limpieza (mapa): caja 165.2 × 48, dibujo 165.2 × 40.
  - Otros (mapa): caja 87.9 × 48, dibujo 87.9 × 40.
  - Panadería y pastelería (mapa): caja 203.3 × 48, dibujo 203.3 × 40.
  - Desde Plaza de la Independencia (mapa): caja 242.7 × 48, dibujo 242.7 × 36.
  - Mapa (mapa): caja 80 × 52, dibujo 56 × 32.
  - Lista (lista): caja 80 × 52, dibujo 56 × 32.
- Controles cuyo centro queda tapado por otro elemento al medir (campo `cubierto` en resultados.json; es por paneles abiertos sobre el mapa): 3 (mapa-chip-ubicacion); Desde Plaza de la Independencia (mapa-panel-radio); Zoom in (mapa-tarjeta-oferta); Zoom out (mapa-tarjeta-oferta).
- Elementos excluidos por medir 1 px o menos (solo para lectores de pantalla): 0.
- «Borrar la búsqueda» (lista) no se midió: solo aparece al escribir en el buscador.
- Los datos son del momento de la medición: la cantidad de ofertas cambia cada hora, y con ella los pines y las pantallas de lista y ficha.
- Datos crudos en `resultados.json`; capturas en `capturas/`.

## Conclusión

**Cumple parcialmente**: 142 de 169 controles medidos (contando las repeticiones por pantalla) miden al menos 48 × 48 px CSS; 8 controles distintos no llegan, 4 si se descuentan los enlaces en línea de texto.
