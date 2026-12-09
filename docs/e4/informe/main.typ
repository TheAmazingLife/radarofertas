#import "e4.typ": *

#show: pinf.with(
  title: "Informe Final del Proyecto",
  subtitle: "RadarOfertas · Entregable E4 (informe final del proyecto de ingeniería)",
  header-left: "Proyecto Informático · RadarOfertas · E4 Informe final",
)
#show: figuras

#callout[
  *Estructura base para el equipo (borrar al entregar).* Cada capítulo vive en su propio archivo en `capitulos/`, así que dos personas pueden editar a la vez sin chocar. Cada sección empieza con una guía gris: qué criterio de la rúbrica R4 cubre, qué exige el enunciado (§6, E4) y de dónde sacar el contenido. Antes de entregar: `mostrar-guias = false` en `e4.typ`, borrar este recuadro y revisar que no quede ningún #pend(). Compilar con `typst compile --font-path font main.typ`.
]

#gap(after: 10pt)

#fields(
  widths: (28%, 72%),
  [Proyecto], [RadarOfertas: Plataforma Comunitaria de Promociones Presenciales],
  [Equipo], [Daniel Soto, Cristóbal Figueroa, Alan Ibacache, Alonso Bustos, Martín Figueroa, Joaquín San Martín Vargas],
  [Entregable], [E4 · Informe final del proyecto (entrega el 10-12-2026, junto con la defensa E5 y el código final)],
  [Versión del documento], [0.2 (borrador completo con pendientes marcados, 09-12-2026)],
  [Fecha], [Diciembre de 2026],
  [Audiencia y uso previsto], [Comisión evaluadora y un ingeniero que no participó en el proyecto: debe poder reconstruir la fundamentación del diseño y asumir la operación y la mantención del sistema (enunciado §6, E4)],
  [Documentos base], [SRS v1.0.0 (E1), informe de revisión de diseño (E2), revisión crítica (E3), PRD y ADR del repositorio],
)

#gap(after: 8pt)

#heading(level: 2, numbering: none, outlined: false)[Índice de secciones]

#data-table(
  columns: (8%, 50%, 26%, 16%),
  header: ([§], [Capítulo], [Criterio R4], [Estado]),
  [—], [#link(<resumen>)[Resumen ejecutivo]], [C12 · 3 %], [],
  secnum(<introduccion>), [Introducción], [C1, C12], [],
  secnum(<problema>), [El problema y su contexto], [C1 · 10 %], [],
  secnum(<diseno>), [Requisitos, restricciones y diseño], [C2 · 8 %, C3 · 12 %, C4 · 10 %, C6], [],
  secnum(<construccion>), [Ciencias aplicadas y construcción], [C5 · 10 %, C6 · 10 %], [],
  secnum(<vyv>), [Verificación y validación], [C7 · 12 %], [],
  secnum(<economia>), [Análisis económico e implicancias], [C8 · 8 %, C9 · 6 %], [],
  secnum(<operacion>), [Operación, mantención y continuidad], [C10 · 6 %], [],
  secnum(<conclusiones>), [Conclusiones y aprendizaje], [C11 · 5 %], [],
  [—], [#link(<referencias>)[Referencias]], [C12], [],
  [—], [#link(<anexos>)[Anexos A a I]], [C4, C7, C10, C12], [],
)

#gap(after: 6pt)

#guia(exige: [Condiciones que reprueban el proyecto aunque el promedio alcance (Rúbricas, «Nota del proyecto»; enunciado §7.2): los siete artefactos de diseño del enunciado §4.1 deben poder localizarse en este informe (ver @localizacion) y el informe debe obtener nota 4,0 o más.])

#pagebreak()

#include "capitulos/00-resumen.typ"
#include "capitulos/01-introduccion.typ"
#include "capitulos/02-problema.typ"
#include "capitulos/03-diseno.typ"
#include "capitulos/04-construccion.typ"
#include "capitulos/05-verificacion.typ"
#include "capitulos/06-economia.typ"
#include "capitulos/07-operacion.typ"
#include "capitulos/08-conclusiones.typ"

#heading(level: 1, numbering: none)[Referencias] <referencias>

#guia(
  criterio: [C12 · 3 % (KPI 3.1): «referencias en estilo uniforme».],
  exige: [Un solo estilo para todo el documento. Toda cifra externa del informe cita su fuente.],
  fuentes: [`refs.yml` ya trae REF-1 a REF-11 del SRS (E1) con sus mismas fechas de consulta, más el enunciado, la rúbrica y los criterios ABET. Agregar ahí las fuentes nuevas y citarlas con `@clave`.],
)

// `full: true` lista también las fuentes aún no citadas; pasar a `false` cuando el texto esté escrito.
#bibliography("refs.yml", title: none, style: "ieee", full: true)

#include "capitulos/anexos.typ"
