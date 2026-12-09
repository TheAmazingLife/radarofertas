# ADR-010 · Identidad visual nueva y rediseño del flujo de la PWA

| Campo | Valor |
|---|---|
| Estado | **Propuesta** |
| Fecha | 2026-12-09 |
| Decide | Por confirmar (equipo) |
| Iteración | Por confirmar si cuenta como iteración de diseño |
| Alcance | Aspecto y flujo de `apps/web`. No cambia la API, el modelo de datos ni las reglas de negocio. Construye en el cliente dos requisitos Should, RF-6 (filtros) y RF-12 (búsqueda), sin tocar la API. |

## Contexto

La PWA tomó su aspecto de los mockups de Google Stitch (ADR-008): primario rojo ladrillo (`#b12408`), Inter para todo y el glifo "Radar" de Lucide como marca. Las pantallas funcionaban como piezas sueltas: el flujo de publicar no mostraba en qué paso iba la persona, el mapa apilaba avisos largos sobre la vista y el registro siempre volvía al mapa, aunque la persona hubiera llegado desde Publicar.

## Disparador

Pedido del equipo (09-12-2026) de renovar la identidad y mejorar el flujo. No hay una medición con usuarios detrás: la validación con 3 a 5 personas sigue pendiente y debe hacerse con esta versión.

## Alternativas consideradas

| Opción | Evaluación |
|---|---|
| **A. Cambiar solo los tokens y retocar cada pantalla** | **Propuesta.** El tema de Tailwind (`tema.css`) ya concentra los colores: cambiarlos re-tiñe toda la PWA sin cambiar los nombres de los tokens, y el rediseño de cada pantalla se hace encima. |
| B. Cambiar también el nombre del producto | Descartada por ahora: "RadarOfertas" aparece en todos los documentos del curso, en los dominios de Vercel y en las entregas. |
| C. Dejar el aspecto y arreglar solo los defectos del flujo | Más barata, pero no responde al pedido. |

## Decisión

1. **Paleta nueva** en `apps/web/src/tema.css`, con los mismos nombres de token: tinta verde casi negra (`primary`, `#0f1d14`) para las acciones principales y el encabezado, lima de pantalla de radar (`primary-container`, `#c6f135`) para la acción destacada (Publicar) y un token nuevo, `oferta` (coral `#d6391a`), para los pines y los precios.
2. **Tipografía de marca**: Bricolage Grotesque (`@fontsource-variable/bricolage-grotesque`, licencia OFL, empaquetada con la app como Inter) para títulos y cifras; Inter sigue para el texto.
3. **Marca propia** (`src/ui/Marca.tsx`): pantalla de radar en tinta sobre lima con un punto coral. Los íconos de la PWA se generan desde el mismo dibujo (`scripts/generar-iconos.sh`).
4. **Flujo**:
   - Publicar se presenta como un asistente de tres pasos (Foto, Ubicación, Detalles) con indicador de progreso y la acción fija abajo.
   - Ingresar y registrarse conservan la pantalla de origen y vuelven a ella.
   - La flecha del encabezado vuelve a la pantalla anterior y no siempre al mapa.
   - El mapa reemplaza los avisos largos por chips compactos.
5. **RF-6 y RF-12 en el cliente**: el radio (1, 3, 5 o 10 km, RB-8) va en la consulta existente. La categoría y el texto se filtran sobre lo que devuelve la API.

## Consecuencias

**Positivas**
- Identidad reconocible y distinta de los mockups genéricos.
- Dos requisitos Should quedan disponibles sin trabajo en la API.

**Negativas o a vigilar**
- **Peso.** La segunda fuente suma a lo que descarga el usuario (ver "Efecto verificado").
- **Filtros en el cliente.** La categoría y el texto filtran solo lo que ya llegó dentro del radio; si la API algún día pagina, habrá que llevarlos al servidor.
- **Capturas y mockups.** Las capturas de E2 y `docs/mockups/` ya no muestran el aspecto actual.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Lint, tipos, pruebas y build siguen pasando | `npm run lint`, `npm run typecheck`, `npm test`, `npm run build` y el CI | Al integrar |
| Los colores cumplen RNF-U-1 (WCAG 2.1 AA, 4,5:1) | Cálculo de contraste de los pares de texto y Lighthouse | Antes de integrar |
| El flujo de publicar se entiende sin ayuda | Validación con 3 a 5 usuarios | Antes de E3 |

## Efecto verificado

| Medición | Resultado | Veredicto |
|---|---|---|
| Contraste de los pares de texto, calculado con la fórmula de WCAG 2.1 (09-12-2026) | Lima sobre tinta 14,35:1; tinta sobre lima 13,29:1; blanco sobre coral 4,71:1; texto secundario sobre la superficie 7,5:1; blanco sobre el verde de validación 6,28:1 | Cumple 4,5:1 |
| Lint, tipos, pruebas y build en local (09-12-2026) | ESLint y `tsc` sin errores; Vitest 233 de 233 (eran 168; se agregaron pruebas de filtros, búsqueda, vigencia, destino de ingreso y compartir); build correcto | Cumple |
| Tamaño del CSS en `npm run build` (09-12-2026) | `main` antes del cambio: 41,31 kB (12,29 kB gzip). Después: 70,47 kB (16,59 kB gzip) | Sube 4,30 kB gzip |
| Tamaño del JavaScript en `npm run build` (09-12-2026) | Antes: 429,63 kB (129,61 kB gzip). Después: 477,03 kB (141,23 kB gzip) | Sube 11,62 kB gzip |
| Fuente Bricolage Grotesque | Subconjunto latino: 41,34 kB. Los demás subconjuntos solo se piden si la página usa esos caracteres | Suma 41,34 kB |
| Con el perfil (`/cuenta`, baja de cuenta), Mis publicaciones y "Sigue disponible" montado, sobre `main` con #38 a #41 (09-12-2026) | ESLint y `tsc` sin errores; Vitest 258 de 258; build correcto. CSS 72,63 kB (16,95 kB gzip); JavaScript 499,00 kB (146,20 kB gzip) | Cumple |
| Recorrido contra la API local, a 375 px (09-12-2026) | Mis publicaciones con las ofertas del seed (4 pendientes, 19 en el mapa, 1 vencida); "Sigue disponible" sin sesión → ingresar → vuelta a la ficha → contador en 1; baja de una cuenta creada para la prueba: con contraseña errada muestra el error y conserva la sesión, con la correcta muestra "Tu cuenta fue eliminada" y la cuenta ya no está en la base. Sin R2 (fotos en disco), no se probó el 503 | Cumple, con ese alcance |
| CI | Por correr al abrir el pull request | — |
| Validación con usuarios | Por hacer | — |

## Documentos afectados

| Documento | Cambio |
|---|---|
| `apps/web/src/tema.css`, `src/ui/*`, `src/shell/*`, `public/` | Tokens, marca, encabezado, navegación, pines e íconos |
| Pantallas de `apps/web/src` | Rediseño del mapa, la lista, la ficha, publicar, ingreso y moderación |
| ADR-008 | Sigue vigente: Tailwind y `tema.css` no cambian. Lo que cambia es el contenido de los tokens |
| PRD §15 | Registrar el cambio si el equipo lo acepta |

## Fuentes

- ADR-008 (tema y clases compartidas).
- PRD §5 (RF-6, RF-12), RB-8 y RNF-U-1, RNF-U-3.
