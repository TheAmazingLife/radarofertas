# E5 · Defensa final con demostración en vivo

Quince minutos estrictos de exposición y diez de preguntas (enunciado §6, E5; rúbrica R5). La demo en vivo del flujo principal es condición para aprobar el proyecto (enunciado §7.2). Fecha de la defensa: **por confirmar** (alrededor del 10 al 12-12-2026; `docs/e4/README.md` fija la entrega del informe el 10-12-2026).

| Archivo | Contenido |
|---|---|
| `RadarOfertas_E5_Defensa.html` | Las 15 láminas en un solo archivo, con las notas del expositor bajo cada una. Se abre en el navegador; al imprimir sale una lámina por página, sin notas |
| `presentacion/` | Fuente: `deck.json` (orden y bloques), `deck.css` (estilos de la E3 más las marcas de pendiente) y `slides/` (una lámina por archivo, con sus notas en `<aside>`) |
| `construir.py` | Arma el HTML único desde `presentacion/` |
| [`guion.md`](guion.md) | Reparto de los seis integrantes por bloque, tiempos (13:45 en total) y qué dice cada uno |
| [`demo.md`](demo.md) | Guion paso a paso de la demo, cuentas, datos sintéticos, plan de respaldo con el entorno local y checklist del video de contingencia |
| [`preguntas.md`](preguntas.md) | 51 preguntas probables de la comisión, con respuesta corta y fuente |

## Pendiente antes de exponer

Buscar las marcas y reemplazarlas por el dato con su fuente, o decir en la exposición que no se midió:

```bash
rg -n "Por confirmar|por confirmar|Por asignar" docs/e5
```

- **Mediciones**: las del 09-12-2026 están en [`mediciones-2026-12-09.md`](mediciones-2026-12-09.md), copiadas tal como las entregó la sesión coordinadora, y ya están en las láminas 10, 11 y 14. Siguen sin medir: latencia p95 del mapa con k6, egress real, tiempo de despliegue, cobertura de la API con la base (Docker) y arranque del entorno local (RNF-P-1).
- **Release `main → production`**: el primero (PR #35) se integró el 09-12-2026 a las 05:32:33 UTC y llevó a producción la 007, la 008, la 009 y la PWA instalable; la `0004` se aplicó antes en Supabase y la primera purga, a mano, borró 7 ofertas vencidas y sus 7 fotos (`specs/006-despliegue-ci/quickstart.md`, registro; `specs/009-purga-respaldo/quickstart.md` §6; `db/migrations/README.md`). El respaldo horario corre desde el 10-12-2026 (bucket privado de R2 y retención de 7 días; `specs/009-purga-respaldo/quickstart.md` §6); siguen pendientes la primera purga programada (**por confirmar**) y la validación de una copia real. El segundo (PR #45, merge `a67df86`) se integró a las 08:15:16 UTC con los PR #37 a #44, sin migraciones. Vercel limitó los despliegues automáticos por el cupo diario de Hobby y producción siguió en `33d9bfa`; se relanzaron a mano con la API de Vercel cerca de las 20:51 UTC, y a las 20:52:20 UTC la API respondía con el código nuevo. La prueba de humo fue sin sesión: falta el recorrido con sesión en un navegador y en teléfonos (`specs/006-despliegue-ci/quickstart.md`, registro).
- **Rediseño de la PWA (PR #42, ADR-010 en "Propuesta")**: integrado a `main` el 09-12-2026, con RF-6, RF-12, `/cuenta`, `/mis-publicaciones`, "Sigue disponible" rediseñado y la identidad visual nueva. En producción desde el segundo release (PR #45, 09-12-2026): la PWA publicada tiene `theme-color` `#0f1d14`. Las capturas de E2 y `docs/mockups/` ya no muestran el aspecto actual; las nuevas están en `docs/capturas/2026-12-09-rebranding/`. Las láminas conservan el rojo de la identidad anterior (`#B12408`): **por confirmar (equipo)** si se cambian. Pendiente: la prueba del hook `useOfertasCercanas`, porque no hay jsdom.
- **Datos del equipo**: horas ejecutadas (bitácora), facturación de los paneles, responsable de la mantención después del semestre, roles del curso, fecha de la defensa, quién lleva el cronómetro.
- **Antes de la demo**: Docker instalado en el computador de respaldo (no está en la máquina del dueño del repositorio) y respaldo local ensayado; decidir el entorno principal según [`demo.md`](demo.md), cuentas de la demo, seed cargado unos 30 min antes (o, en producción, ofertas publicadas esa mañana), entorno local levantado y video de contingencia grabado ([`demo.md`](demo.md)).

La fuente se escribe a mano en estos archivos; si se edita en otra herramienta, hay que volver a copiarla aquí y reconstruir el HTML.
