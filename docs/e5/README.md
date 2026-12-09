# E5 · Defensa final con demostración en vivo

Quince minutos estrictos de exposición y diez de preguntas (enunciado §6, E5; rúbrica R5). La demo en vivo del flujo principal es condición para aprobar el proyecto (enunciado §7.2). Fecha de la defensa: **por confirmar** (alrededor del 10 al 12-12-2026; `docs/e4/README.md` fija la entrega del informe el 10-12-2026).

| Archivo | Contenido |
|---|---|
| `RadarOfertas_E5_Defensa.html` | Las 15 láminas en un solo archivo, con las notas del expositor bajo cada una. Se abre en el navegador; al imprimir sale una lámina por página, sin notas |
| `presentacion/` | Fuente: `deck.json` (orden y bloques), `deck.css` (estilos de la E3 más las marcas de pendiente) y `slides/` (una lámina por archivo, con sus notas en `<aside>`) |
| `construir.py` | Arma el HTML único desde `presentacion/` |
| [`guion.md`](guion.md) | Reparto de los seis integrantes por bloque, tiempos (13:45 en total) y qué dice cada uno |
| [`demo.md`](demo.md) | Guion paso a paso de la demo, cuentas, datos sintéticos, plan de respaldo con el entorno local y checklist del video de contingencia |
| [`preguntas.md`](preguntas.md) | 48 preguntas probables de la comisión, con respuesta corta y fuente |

## Variante de la lámina de estado

La 008 (reportes y límites) y la 009 (purga y respaldo) se construían el 09-12-2026, en paralelo a esta presentación. La lámina 14 tiene dos versiones:

| Variante | Archivo | Cuándo se usa |
|---|---|---|
| B (predeterminada) | `slides/estado-backlog.html` | Si la 008 o la 009 no quedan integradas a `main` **y** publicadas en producción |
| A | `slides/estado-integradas.html` | Si las dos quedan integradas, publicadas y con su verificación anotada |

```bash
python docs/e5/construir.py              # variante B
```

```bash
python docs/e5/construir.py integradas   # variante A
```

Con la variante A hay que revisar también las láminas 7, 8, 10, 13 y 15 y las preguntas 23, 28 y 36, que nombran la 008 y la 009 como pendientes.

## Pendiente antes de exponer

Buscar las marcas y reemplazarlas por el dato con su fuente, o decir en la exposición que no se midió:

```bash
rg -n "Por confirmar|por confirmar|Por asignar" docs/e5
```

- **Mediciones**: las del 09-12-2026 están en [`mediciones-2026-12-09.md`](mediciones-2026-12-09.md), copiadas tal como las entregó la sesión coordinadora, y ya están en las láminas 10, 11 y 14. Siguen sin medir: latencia p95 del mapa con k6, egress real, tiempo de despliegue, cobertura de la API con la base (Docker) y arranque del entorno local (RNF-P-1).
- **Estado final de la 008 y la 009**: elegir la variante y ajustar las láminas que las mencionan.
- **Datos del equipo**: horas ejecutadas (bitácora), facturación de los paneles, responsable de la mantención después del semestre, roles del curso, fecha de la defensa, quién lleva el cronómetro.
- **Antes de la demo**: Docker instalado en el computador de respaldo (no está en la máquina del dueño del repositorio) y respaldo local ensayado; release `main → production` (RF-7 no está publicado), cuentas de la demo, ofertas sintéticas cargadas la misma mañana, entorno local levantado y video de contingencia grabado ([`demo.md`](demo.md)).

La fuente se escribe a mano en estos archivos; si se edita en otra herramienta, hay que volver a copiarla aquí y reconstruir el HTML.
