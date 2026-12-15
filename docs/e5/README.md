# E5 · Defensa final con demostración en vivo

Quince minutos estrictos de exposición y diez de preguntas (enunciado §6, E5; rúbrica R5). La demo en vivo del flujo principal es condición para aprobar el proyecto (enunciado §7.2). Fecha de la defensa: **martes 15-12-2026**. El informe final E4 se cerró e integró a `main` el 10-12-2026 (PR #53 y #54); las láminas, el guion, la demo y las preguntas se actualizaron contra él, porque la comisión lo tiene y toda cifra dicha debe coincidir.

| Archivo | Contenido |
|---|---|
| `RadarOfertas_E5_Defensa.html` | Las 15 láminas en un solo archivo, con las notas del expositor bajo cada una. Se abre en el navegador |
| `RadarOfertas_E5_Defensa.pdf` | El mismo contenido para entregar: una lámina por página (1920 × 1080 px), sin notas ni márgenes. Se regenera; no se edita a mano |
| `presentacion/` | Fuente: `deck.json` (orden y bloques), `deck.css` (estilos de la E3 más las marcas de pendiente) y `slides/` (una lámina por archivo, con sus notas en `<aside>`) |
| `construir.py` | Arma el HTML único desde `presentacion/`; con `--pdf` genera además el PDF (necesita playwright con su Chromium) |
| [`guion.md`](guion.md) | Reparto por bloque y por integrante (2:14 de habla en promedio), tiempos (13:45 en total) y qué dice cada uno |
| [`demo.md`](demo.md) | Guion paso a paso de la demo, cuentas, datos sintéticos, plan de respaldo con el entorno local y checklist del video de contingencia |
| [`preguntas.md`](preguntas.md) | 56 preguntas probables de la comisión, con respuesta corta y fuente |

## Pendiente antes de exponer

Las marcas que quedan son datos que solo el equipo puede decidir:

```bash
rg -n "Por confirmar|por confirmar|Por asignar|por asignar" docs/e5 --glob '!mediciones-*'
```

- **Datos del equipo**: roles del curso de cinco integrantes, gestor de contraseñas, forma de proyectar, y quién graba el video de contingencia e imprime el cartel. La presentación tiene encargado: J. San Martín (ensayo, tiempos, HTML y PDF).
- **Antes de la demo** ([`demo.md`](demo.md)): elegir el entorno principal y ensayar ahí el guion completo; en producción, ensayar con sesión los reportes (pasos 10 y 11), que solo se recorrieron en local; cerrar el aviso de primera visita en todos los navegadores; elegir y ensayar el computador de respaldo (el entorno local corrió con Podman el 09 y el 10-12-2026, pero no se ha recorrido el guion completo); publicar las ofertas sintéticas esa mañana y grabar el video de contingencia.
- **Purga**: al cierre del informe corría con huecos (D-18). La mañana de la defensa, revisar en Actions que haya corrido y, si no, lanzarla a mano, para no mostrar ofertas vencidas guardadas.
- **Colores de las láminas**: desde el 14-12-2026 usan la paleta de la PWA (ADR-010, `apps/web/src/tema.css`): tinta `#0f1d14`, lima `#c6f135` y coral `#d6391a`, con Bricolage Grotesque en títulos y cifras. ADR-010 sigue en "Propuesta": si el equipo no la acepta, hay que volver a la identidad anterior.

`mediciones-2026-12-09.md` y `mediciones-2026-12-09-local.md` son registros históricos del 09-12-2026: no se editan; el informe E4 tiene las cifras vigentes.

La fuente se escribe a mano en estos archivos; si se edita en otra herramienta, hay que volver a copiarla aquí y reconstruir con `python docs/e5/construir.py --pdf`, que deja al día el HTML y el PDF. El PDF es una copia: no se edita, y si cambia una lámina hay que regenerarlo.

Para generar el PDF hace falta playwright y su Chromium (una vez):

```bash
python -m pip install playwright
python -m playwright install chromium
```
