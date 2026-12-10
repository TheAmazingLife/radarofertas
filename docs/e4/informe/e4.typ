// Utilidades propias del informe E4. Se importan en main.typ y en cada capítulo:
//   #import "../e4.typ": *
// La plantilla del curso (pinf_template.typ) no se modifica aquí.

#import "pinf_template.typ": *

// ---------- Marcas ----------

// Dato que aún no existe y no debe inventarse (igual que en el informe de E2).
#let pend(body: [Pendiente]) = text(fill: c-warn, weight: "bold", body)

// ---------- Guías de redacción ----------

// Poner en `false` antes de entregar: oculta todas las guías (#guia) de una vez.
#let mostrar-guias = false

// Guía de una sección: qué criterio de la rúbrica R4 cubre, qué exige el
// enunciado (§6, E4) y de dónde sale el contenido.
//   #guia(
//     criterio: [C1 · 10 % (KPI 1.1)],
//     exige: [Texto del enunciado o de la rúbrica.],
//     fuentes: [PRD §1.2; SRS §2.3],
//   )
#let guia(criterio: none, exige: none, fuentes: none) = {
  if not mostrar-guias { return }
  let fila(etiqueta, valor) = if valor != none {
    (text(weight: "bold", style: "normal", etiqueta), valor)
  } else { () }
  block(
    width: 100%,
    below: 8pt,
    inset: (x: 6pt, y: 5pt),
    fill: c-zebra,
    stroke: (left: 1.5pt + c-border),
    {
      set text(size: 8.5pt, style: "italic", fill: c-muted)
      set par(leading: 0.35em)
      grid(
        columns: (auto, 1fr),
        column-gutter: 6pt,
        row-gutter: 4pt,
        ..fila([Criterio R4], criterio),
        ..fila([Exige], exige),
        ..fila([Fuentes], fuentes),
      )
    },
  )
}

// ---------- Tablas numeradas ----------

// Tabla con número y título, referenciable con @etiqueta («Tabla 3»).
// Toda tabla del cuerpo va dentro de `tabla` (observación C8 de la corrección
// de E1, PRD §16.1: las tablas no tenían número ni título).
//   #tabla([Título de la tabla])[#data-table(...)] <tab-ejemplo>
#let tabla(titulo, cuerpo) = figure(
  kind: table,
  supplement: [Tabla],
  caption: titulo,
  cuerpo,
)

// Estilo de figuras y tablas numeradas. Se aplica en main.typ con
//   #show: figuras
#let figuras(body) = {
  show figure.where(kind: table): set figure.caption(position: top)
  // Las tablas largas se parten entre páginas (por omisión una figura no se parte
  // y la tabla se sale del margen).
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: it => align(left, block(below: 4pt, text(size: 9pt, fill: c-accent, weight: "bold", it)))
  show figure: it => block(above: 6pt, below: 10pt, width: 100%, it)
  set math.equation(numbering: "(1)", supplement: [Ecuación])
  // Los nombres largos de código (pruebas, rutas) se pueden partir tras «_» o «/»
  // para que no se corten en las celdas angostas.
  show raw.where(block: false): it => {
    show "_": "_" + sym.zws
    show "/": "/" + sym.zws
    it
  }
  body
}
