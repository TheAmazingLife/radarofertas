# ADR-008 · Tailwind CSS para los estilos de la PWA, adoptado por pantalla

| Campo | Valor |
|---|---|
| Estado | **Propuesta** |
| Fecha | 2026-11-16 |
| Decide | Alonso Bustos (líder técnico). Propone D. Soto |
| Iteración | 8 (para E3, criterio C1). **Por confirmar** si cuenta como iteración de diseño |
| Alcance | Solo cómo se escriben los estilos de `apps/web`. No cambia requisitos, modelo de datos ni la API. No adopta el contenido de los mockups (ver "Consecuencias"). |

## Contexto

La PWA se escribe con CSS plano: `apps/web/src/index.css` para lo común y un archivo `.css` por carpeta (`mapa`, `lista`, `publicar`, `captura`, `moderacion`), según `docs/plan-desarrollo.md`. No hay un sistema de diseño: los colores y tamaños están escritos a mano en cada archivo.

El 16-11-2026 se agregaron a `docs/mockups/` cuatro vistas hechas en Google Stitch (mapa, lista, ficha y publicar), con su captura, su código y un archivo de tokens (`urban_alert_minimalist/DESIGN.md`). El código exportado está escrito con clases de Tailwind.

## Disparador

La llegada de los mockups. No es una medición ni un riesgo materializado: es una decisión de costo de implementación.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Tailwind instalado en el build, sin su reset global, adoptado pantalla por pantalla** | **Propuesta.** Las vistas de los mockups se portan casi directo y las pantallas actuales no cambian hasta que su dueño las migre. |
| B. Seguir con CSS plano y pasar los tokens a variables CSS | No agrega dependencias, pero cada vista de los mockups hay que traducirla a mano, clase por clase. |
| C. Tailwind con su reset global (Preflight) desde el primer día | Cambia de golpe el aspecto de todas las pantallas ya hechas y obliga a revisarlas antes de E3. |
| D. Tailwind por CDN, como en el código exportado | Descartada. Depende de un servidor externo en cada carga y no es apta para producción ni para una PWA. |

## Decisión

1. **Se instala Tailwind CSS 4 como dependencia de desarrollo**, con su plugin de Vite (`tailwindcss` y `@tailwindcss/vite`). Es software libre y corre en el build: no agrega servicios ni costo (restricción de US$ 0).
2. **Se importan solo el tema y las utilidades, sin Preflight** (`apps/web/src/tema.css`).
3. **Los tokens de `DESIGN.md` van al tema** con los mismos nombres del código exportado: colores, escala tipográfica y espaciados. Donde `DESIGN.md` se contradice (su prosa nombra `#F95738` como primario y su bloque de metadatos `#b12408`), se toma el bloque de metadatos, que es lo que usan el código y las capturas.
4. **La adopción es por pantalla.** Cada dueño migra la suya cuando le toque; al terminar, borra su `.css`. `index.css` no se edita mientras queden pantallas sin migrar.
5. **Quedan fuera de esta decisión**, para resolver con la primera pantalla migrada: la fuente (los mockups usan Inter, cargada desde Google) y los íconos (Material Symbols, también desde Google). No se cargan recursos de terceros en tiempo de ejecución sin decidirlo antes.

## Consecuencias

**Positivas**
- Una sola fuente para colores, tipografía y espaciados.
- El código de los mockups sirve como punto de partida de cada vista.

**Negativas o a vigilar**
- **Los mockups no son requisitos.** Muestran cosas que contradicen el PRD o que no están en el MVP: publicación anónima (ADR-003 y RF-14 exigen cuenta), publicación visible de inmediato (RF-15: nace `pendiente`), alias de usuario (minimización de datos), comentarios y contadores de visitas, ocho categorías distintas del catálogo provisional (P-25), y filtros, búsqueda y confirmación, que son Should (RF-6, RF-8, RF-12). Al portar una vista se toma su aspecto, no su contenido.
- **Conviven dos formas de escribir estilos** hasta que se migre la última pantalla.
- **El CSS sin capa le gana a las utilidades.** Las utilidades de Tailwind viven en una capa de CSS; las reglas de `index.css` y de cada carpeta no. Una regla global como `a { color: … }` pesa más que una utilidad de color puesta en un enlace. Al migrar una pantalla se quitan sus clases antiguas en vez de mezclarlas.
- **Sin Preflight, algunos elementos conservan los estilos del navegador** (márgenes de títulos y párrafos, bordes de botones). Hay que anularlos con utilidades (`m-0`, `border-0`) hasta que se decida activar el reset.
- **Compatibilidad.** Tailwind 4 requiere Safari 16.4, Chrome 111 y Firefox 128 o posteriores, según su documentación. RNF-C-1 pide las dos últimas versiones mayores de Chrome Android y Safari iOS y la última de Firefox Android, que son posteriores.
- **Contraste.** Los colores de los mockups no se han verificado contra RNF-U-1 (WCAG 2.1 AA, 4,5:1). Se revisa en cada pantalla migrada.
- **Calendario.** No se migra ninguna pantalla antes del hito del 17-11-2026. Si la migración amenaza E3, se posterga: no es un RF.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Las pantallas actuales no cambian al instalar Tailwind | El CSS generado no contiene Preflight y las reglas existentes salen intactas; revisión visual en un teléfono | Al integrar esta rama |
| Lint, tipos, pruebas y build siguen pasando | `npm run lint`, `npm test`, `npm run build` y el CI | Al integrar esta rama |
| El CSS que descarga el usuario no crece de forma apreciable | Tamaño del CSS en `npm run build`, antes y después | Al integrar esta rama y tras cada pantalla migrada |
| Las vistas migradas cumplen RNF-U-1 y RNF-U-3 | Lighthouse y revisión en un teléfono de 6" | Con cada pantalla migrada |

## Efecto verificado (completar en E3)

| Medición | Resultado | Veredicto |
|---|---|---|
| Lint, pruebas y build en local (16-11-2026, rama `tailwind-tokens`) | ESLint sin errores; Vitest 120 de 120; build correcto | Cumple |
| CSS generado, sin Preflight | El archivo no contiene el reset de Tailwind; `.app__barra` sale igual que antes | Cumple |
| Tamaño del CSS en `npm run build` (16-11-2026) | Antes: 24,30 kB (8,28 kB gzip). Después, con la página de muestra: 33,86 kB (10,14 kB gzip) | Sube 1,86 kB gzip |
| Revisión visual de las pantallas actuales en un teléfono | — | *Pendiente* |
| CI | — | *Pendiente* (al abrir el pull request) |
| Contraste y controles de las vistas migradas | — | *Pendiente* (con cada pantalla) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `apps/web/package.json`, `vite.config.ts`, `src/main.tsx`, `src/tema.css` | Instalación y tema | Hecho en la rama `tailwind-tokens` (16-11-2026) |
| `apps/web/src/App.tsx` y `src/tema/MuestraTema.tsx` | Ruta `/tema`, solo en desarrollo, para ver los tokens. Se quita con la primera pantalla migrada | Hecho en la rama `tailwind-tokens` (16-11-2026) |
| `docs/plan-desarrollo.md` | Regla de `index.css` y de los `.css` por carpeta: cómo se migra una pantalla | Pendiente (si se acepta) |
| `AGENTS.md` y PRD (componentes de la PWA) | Nombrar Tailwind junto a React y Leaflet | Pendiente (si se acepta) |

## Fuentes

- `docs/mockups/` (vistas y `urban_alert_minimalist/DESIGN.md`), agregados el 16-11-2026.
- `docs/plan-desarrollo.md`, reglas de `index.css`, `App.tsx` y `package.json`.
- PRD: RNF-C-1, RNF-U-1, RNF-U-3, RF-6, RF-8, RF-12, RF-14, RF-15, P-25; ADR-003.
- `AGENTS.md`, "Restricciones que no se negocian" (costo US$ 0, MVP en la semana 13).
- Documentación de Tailwind CSS 4 (compatibilidad de navegadores e instalación con Vite).
