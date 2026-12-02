# ADR-008 · Tailwind CSS para los estilos de la PWA

| Campo | Valor |
|---|---|
| Estado | **Aceptada** (02-12-2026) |
| Fecha | 2026-11-16 |
| Decide | Alonso Bustos (líder técnico). Propone D. Soto |
| Iteración | No cuenta como iteración de diseño (decisión del equipo, 02-12-2026): el disparador fue la llegada de los mockups, no evidencia que obligara a revisar el diseño |
| Alcance | Solo cómo se escriben los estilos de `apps/web`. No cambia requisitos, modelo de datos ni la API. No adopta el contenido de los mockups (ver "Consecuencias"). |

## Contexto

La PWA se escribe con CSS plano: `apps/web/src/index.css` para lo común y un archivo `.css` por carpeta (`mapa`, `lista`, `publicar`, `captura`, `moderacion`), según `docs/plan-desarrollo.md`. No hay un sistema de diseño: los colores y tamaños están escritos a mano en cada archivo.

El 16-11-2026 se agregaron a `docs/mockups/` cuatro vistas hechas en Google Stitch (mapa, lista, ficha y publicar), con su captura, su código y un archivo de tokens (`urban_alert_minimalist/DESIGN.md`). El código exportado está escrito con clases de Tailwind.

## Disparador

La llegada de los mockups. No es una medición ni un riesgo materializado: es una decisión de costo de implementación.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Tailwind instalado en el build, con todas las pantallas migradas de una vez** | **Propuesta.** El aspecto de los mockups se aplica a toda la PWA y queda una sola forma de escribir estilos. Obliga a revisar todas las pantallas antes de E3. |
| B. Seguir con CSS plano y pasar los tokens a variables CSS | No agrega dependencias, pero cada vista de los mockups hay que traducirla a mano, clase por clase. |
| C. Tailwind sin su reset global (Preflight), adoptado pantalla por pantalla | Fue el primer paso (rama `tailwind-tokens`): las pantallas no cambian hasta que su dueño las migra. Deja dos formas de escribir estilos conviviendo, y el CSS antiguo le gana a las utilidades donde coinciden. |
| D. Tailwind por CDN, como en el código exportado | Descartada. Depende de un servidor externo en cada carga y no es apta para producción ni para una PWA. |

## Decisión

1. **Se instala Tailwind CSS 4 como dependencia de desarrollo**, con su plugin de Vite (`tailwindcss` y `@tailwindcss/vite`). Es software libre y corre en el build: no agrega servicios ni costo (restricción de US$ 0).
2. **Se importa Tailwind completo, con su reset (Preflight)**, desde `apps/web/src/tema.css`, que pasa a ser la única hoja de estilos propia. El CSS de Leaflet no está en ninguna capa y le gana al reset.
3. **Los tokens de `DESIGN.md` van al tema** con los mismos nombres del código exportado: colores, escala tipográfica y espaciados. Donde `DESIGN.md` se contradice (su prosa nombra `#F95738` como primario y su bloque de metadatos `#b12408`), se toma el bloque de metadatos, que es lo que usan el código y las capturas.
4. **Se migran todas las pantallas de una vez** (rama `mockups-pwa`): barra y navegación, mapa, lista, publicar (foto, ubicación y formulario), cuentas, páginas legales y cola de moderación. Se eliminan `index.css` y los `.css` de cada carpeta. Las clases que se repiten viven en `apps/web/src/ui/estilos.ts`.
5. **La fuente y los íconos se empaquetan con la aplicación**, sin pedir nada a terceros en tiempo de ejecución: Inter con `@fontsource-variable/inter` y los íconos con `lucide-react`, en lugar de Material Symbols. Ambos son software libre y sin costo.
6. **De los mockups se toma el aspecto, no las funciones.** No se agregan la ficha (RF-7), los filtros (RF-6), la confirmación (RF-8) ni la búsqueda (RF-12). La única interacción nueva es de presentación: al tocar un pin, la oferta se muestra en una tarjeta sobre el mapa en vez de un globo de Leaflet, ahora con su foto, la distancia y la vigencia.

## Consecuencias

**Positivas**
- Una sola fuente para colores, tipografía y espaciados.
- El código de los mockups sirve como punto de partida de cada vista.

**Negativas o a vigilar**
- **Los mockups no son requisitos.** Muestran cosas que contradicen el PRD o que no están en el MVP: publicación anónima (ADR-003 y RF-14 exigen cuenta), publicación visible de inmediato (RF-15: nace `pendiente`), alias de usuario (minimización de datos), comentarios y contadores de visitas, ocho categorías distintas del catálogo provisional (P-25), y filtros, búsqueda y confirmación, que son Should (RF-6, RF-8, RF-12). Al portar una vista se toma su aspecto, no su contenido.
- **Se tocan archivos de todas las especificaciones a la vez**, contra la regla de `docs/plan-desarrollo.md` (cada carpeta con su `.css`, `index.css` y `App.tsx` casi sin tocar). Las ramas abiertas que editen esas pantallas van a tener conflictos al integrar.
- **Con el reset, los elementos parten sin estilo**: los enlaces no se subrayan ni toman color y los títulos no tienen tamaño propio. Todo lo que deba verse como enlace o título lleva sus clases (`ENLACE`, `TITULO`).
- **Peso.** La fuente y los íconos suman a lo que descarga el usuario (ver "Efecto verificado").
- **Compatibilidad.** Tailwind 4 requiere Safari 16.4, Chrome 111 y Firefox 128 o posteriores, según su documentación. RNF-C-1 pide las dos últimas versiones mayores de Chrome Android y Safari iOS y la última de Firefox Android, que son posteriores.
- **Contraste.** Los colores de los mockups no se han verificado contra RNF-U-1 (WCAG 2.1 AA, 4,5:1). Queda por revisar antes de E3.
- **Calendario.** La migración se preparó el 16-11-2026, un día antes del hito del 17-11. No es un RF: si integrarla amenaza el hito o E3, se posterga y la rama espera.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Todas las pantallas conservan su función con el aspecto nuevo | Recorrido del flujo principal contra la API real, en un Android y un iPhone | Antes de integrar |
| Lint, tipos, pruebas y build siguen pasando | `npm run lint`, `npm test`, `npm run build` y el CI | Al integrar |
| Lo que descarga el usuario no crece de forma apreciable | Tamaños en `npm run build`, antes y después | Al integrar |
| Las vistas cumplen RNF-U-1 y RNF-U-3 | Lighthouse y revisión en un teléfono de 6" | Antes de E3 |

## Efecto verificado (completar en E3)

| Medición | Resultado | Veredicto |
|---|---|---|
| Lint, tipos, pruebas y build en local (16-11-2026, rama `mockups-pwa`) | ESLint y `tsc` sin errores; Vitest 120 de 120; build correcto. Las pruebas cubren la lógica, no el aspecto | Cumple |
| Tamaño del CSS en `npm run build` (16-11-2026) | Antes de Tailwind: 24,30 kB (8,28 kB gzip). Con todo migrado: 40,43 kB (12,14 kB gzip) | Sube 3,86 kB gzip |
| Tamaño del JavaScript en `npm run build` (16-11-2026) | Antes: 387,62 kB (118,32 kB gzip). Después, con los íconos: 416,18 kB (125,93 kB gzip) | Sube 7,61 kB gzip |
| Fuente Inter | Archivo del subconjunto latino: 48,26 kB. El build genera otros seis subconjuntos, que el navegador solo pide si la página usa esos caracteres | Suma 48,26 kB |
| Revisión visual en un navegador de escritorio (16-11-2026) | Capturas de cada pantalla a 390 px y del mapa a 320 px, en Edge, con la API simulada y datos de ejemplo. Se corrigieron dos defectos: la marca cortada en la barra y el botón Publicar sobre la atribución del mapa | Cumple, con ese alcance |
| Flujo principal contra la API real, en un Android y un iPhone | Verificado por el equipo, sin resultado registrado | Repetir con el código final y registrar aquí |
| Contraste y controles (RNF-U-1, RNF-U-3) con Lighthouse | Verificado por el equipo, sin resultado registrado | Repetir con el código final y registrar aquí |
| CI | Verificado por el equipo, sin resultado registrado | Repetir con el código final y registrar aquí |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `apps/web/package.json`, `vite.config.ts`, `src/main.tsx`, `src/tema.css` | Instalación y tema | Hecho en la rama `tailwind-tokens` (16-11-2026) |
| `apps/web/src/App.tsx` y `src/tema/MuestraTema.tsx` | Ruta `/tema`, solo en desarrollo, para ver los tokens | Hecho en la rama `tailwind-tokens`; quitada en `mockups-pwa` |
| Todas las pantallas de `apps/web/src`, `src/ui/`, `src/shell/`, `index.html` y `manifest.webmanifest` | Migración completa; se eliminan `index.css` y los `.css` por carpeta | Integrado en `main` (PR #17, 16-11-2026) |
| `docs/plan-desarrollo.md` | Reglas de `index.css`, de los `.css` por carpeta y de `App.tsx`: ya no describen cómo se escriben los estilos | Hecho (02-12-2026): §4 describe `tema.css` y `ui/estilos.ts`. La regla de `App.tsx` (una ruta por especificación) no trata de estilos y se mantiene |
| `AGENTS.md` y PRD (componentes de la PWA) | Nombrar Tailwind junto a React y Leaflet | `AGENTS.md`: hecho (02-12-2026). PRD: pendiente (lo edita D. Soto) |

## Fuentes

- `docs/mockups/` (vistas y `urban_alert_minimalist/DESIGN.md`), agregados el 16-11-2026.
- `docs/plan-desarrollo.md`, reglas de `index.css`, `App.tsx` y `package.json`.
- PRD: RNF-C-1, RNF-U-1, RNF-U-3, RF-6, RF-8, RF-12, RF-14, RF-15, P-25; ADR-003.
- `AGENTS.md`, "Restricciones que no se negocian" (costo US$ 0, MVP en la semana 13).
- Documentación de Tailwind CSS 4 (compatibilidad de navegadores e instalación con Vite).
