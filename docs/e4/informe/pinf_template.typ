// Plantilla general para entregables escritos de Proyecto Informático.
// Mismo formato de página que la plantilla SRS (plantillas/srs/srs_template.typ),
// sin estructura de secciones: el contenido lo define cada entregable.

// ---------- Paleta ----------
#let c-title = rgb("#1F3864")
#let c-accent = rgb("#2E5C8A")
#let c-h3 = rgb("#333333")
#let c-text = rgb("#1A1A1A")
#let c-muted = rgb("#595959")
#let c-head = rgb("#D6E0EF")
#let c-zebra = rgb("#F7F9FC")
#let c-border = rgb("#A6B4C8")
#let c-inner = rgb("#C9D3E0")
#let c-callout = rgb("#EDF1F7")
#let c-warn = rgb("#9C6B10")
#let c-warn-bg = rgb("#FFF7E6")

// ---------- Métrica de línea al estilo Word ----------
// Word mide cada línea con las métricas «win» de Calibri (0,952 em arriba,
// 0,269 em abajo de la línea base), y la última línea de cada párrafo tiene
// al menos la altura de la marca de párrafo, que en esta plantilla es de 10,5 pt.
#let _asc = 0.952
#let _desc = 0.269
#let _line = 1.1 // interlineado «múltiple 1,1» (w:line="264")

// Puntal invisible que da a la línea la altura de un texto de `size`.
#let _mark(size: 10.5pt, mult: 1) = box(
  width: 0pt,
  height: (_asc + _desc) * size * mult,
  baseline: _desc * size + (_asc + _desc) * size * (mult - 1),
)

// Párrafo con interlineado `mult` (1,1 por omisión) y espacio posterior `after`.
#let _par(after: 0pt, sticky: false, mult: _line, body) = {
  set par(leading: (mult - 1) * (_asc + _desc) * 1em)
  block(below: after, sticky: sticky, body + context _mark(size: text.size, mult: mult))
}

// ---------- Elementos de contenido ----------

// Nota de instrucción (gris cursiva). Bórrela en la versión que entregue.
// `single: true` usa interlineado sencillo, como algunas notas del original.
#let note(single: false, body) = {
  set text(size: 8.5pt, style: "italic", fill: c-muted)
  _par(after: 6.5pt, sticky: true, mult: if single { 1 } else { _line }, body)
}

// Texto de apoyo (gris, sin cursiva).
#let hint(body) = {
  set text(size: 8.5pt, fill: c-muted)
  _par(after: 6pt, body)
}

// Separación entre bloques consecutivos (párrafo vacío de Word con espacio
// posterior `after`).
#let gap(after: 4pt) = block(height: (_asc + _desc) * 10.5pt, below: after)

// Recuadro destacado con borde izquierdo grueso. En Word el grosor del borde
// se suma al margen interior de la celda; `after` es el espacio posterior del
// último párrafo, que Word conserva dentro de la celda.
#let _box(fill, stroke, after, body) = block(
  width: 100%,
  fill: fill,
  inset: (left: 11.5pt, right: 10.25pt, top: 7.5pt, bottom: 7.5pt + after),
  stroke: (left: 3pt + stroke, rest: 0.5pt + stroke),
  body,
)

#let callout(body, fill: c-callout, stroke: c-accent) = _box(fill, stroke, 5.5pt, {
  set par(justify: true)
  _par(body)
})

// Recuadro de verificación final (tono ámbar). El primer argumento es el título.
#let checklist(title, body) = _box(c-warn-bg, c-warn, 3.5pt, {
  _par(after: 5pt, strong(title))
  set par(leading: (_line - 1) * (_asc + _desc) * 1em)
  set list(indent: 10pt, body-indent: 7.9pt, spacing: 3.5pt + (_line - 1) * (_asc + _desc) * 10.5pt)
  body
})

// Marcador para insertar una figura o diagrama.
#let placeholder(body) = _box(c-zebra, c-border, 0pt, align(center, text(fill: c-muted, _par(body))))

#let _stroke = (x, y) => (
  top: if y == 0 { 0.5pt + c-border } else { 0.25pt + c-inner },
  bottom: 0.5pt + c-border,
  left: if x == 0 { 0.5pt + c-border } else { 0.25pt + c-inner },
  right: 0.5pt + c-border,
)

// Las celdas vacías conservan la altura de la marca de párrafo de 10,5 pt.
#let _cells(cells) = cells.map(c => if c == [] { _mark() } else { c })

#let _table(columns, size, fill, header, cells) = {
  set text(size: size)
  set par(justify: false, leading: 0pt)
  // Las filas no se parten entre páginas (w:cantSplit en el original).
  set table.cell(breakable: false)
  // Word dibuja el borde exterior por fuera de las filas.
  pad(y: 0.25pt, table(
    columns: columns,
    // Word suma el grosor de la línea divisoria (0,25 pt) a la altura de la fila.
    inset: (x: 5pt, top: 3.5pt, bottom: 3.75pt),
    align: left + top,
    stroke: _stroke,
    fill: fill,
    ..header,
    .._cells(cells),
  ))
}

// Tabla con encabezado sombreado y filas alternadas.
//   #data-table(columns: (10%, 90%), header: ([ID], [Texto]), [RF-1], [...])
// `size`: 8.5 pt por omisión; las tablas anchas del original usan 8 pt y algunas 9 pt.
#let data-table(columns: auto, header: (), size: 8.5pt, ..cells) = _table(
  columns,
  size,
  (_, y) => if y == 0 { c-head } else if calc.even(y) { c-zebra },
  (table.header(..header.map(h => strong(h))),),
  cells.pos(),
)

// Alias para pegar contenido escrito con la plantilla SRS sin cambios.
#let srs-table = data-table

// Tabla de dos columnas «campo / valor».
//   #fields(widths: (30%, 70%), [Campo], [valor], ...)
#let fields(widths: (30%, 70%), ..cells) = _table(widths, 9pt, none, (), cells.pos())

// Número de una sección sin «§» (p. ej. para el índice): #secnum(<perfiles>) → 2.4
#let secnum(target) = context {
  let el = query(target).first()
  let n = counter(heading).at(el.location())
  link(el.location(), n.slice(0, calc.min(el.level, 2)).map(str).join("."))
}

// ---------- Documento ----------

//   #show: pinf.with(title: "...", subtitle: "...", header-left: "...")
#let pinf(
  title: "Título del entregable",
  subtitle: "Subtítulo o descripción breve del entregable",
  header-left: "Proyecto Informático · Entregable",
  header-right: "Ingeniería Civil Informática · DIICC · UdeC",
  body,
) = {
  set document(title: title)
  set text(
    font: ("Calibri", "Carlito", "Liberation Sans"), // Carlito: mismas métricas que Calibri
    size: 10.5pt,
    fill: c-text,
    lang: "es",
    region: "cl",
    kerning: false, // el original se compuso sin kerning; así coinciden los cortes de línea
    top-edge: _asc * 1em,
    bottom-edge: -_desc * 1em,
  )
  set par(justify: false, leading: 0pt, spacing: 0pt)
  set block(spacing: 0pt)
  set smartquote(enabled: false) // comillas rectas, como el original

  // Márgenes del original: 1,7 cm arriba, 1,5 cm abajo, 2 cm a los lados;
  // encabezado y pie a 0,8 cm del borde.
  let (m-top, m-bottom, m-edge) = (964pt / 20, 851pt / 20, 454pt / 20)
  set page(
    paper: "a4",
    margin: (top: m-top, bottom: m-bottom, x: 2cm),
    header-ascent: 0pt,
    footer-descent: 0pt,
    header: align(top, pad(top: m-edge, {
      set text(size: 7.5pt, fill: c-muted)
      block(
        width: 100%,
        inset: (bottom: 2pt),
        stroke: (bottom: 0.5pt + c-inner),
        grid(columns: (1fr, auto), header-left, header-right),
      )
    })),
    footer: align(bottom, pad(bottom: m-edge, context align(center, text(size: 7.5pt, fill: c-muted)[
      Página #counter(page).display() de #counter(page).final().first()
    ]))),
  )

  // Numeración: «1.» para capítulos, «1.1» para secciones; nivel 3 sin número.
  set heading(numbering: "1.1", supplement: none)
  let number(it) = {
    let n = counter(heading).at(it.location())
    if it.level == 1 { str(n.first()) + ". " } else { n.slice(0, 2).map(str).join(".") + " " }
  }
  show heading: it => {
    // (tamaño, color, espacio antes, espacio después)
    let (size, color, above, below) = (
      (15pt, c-title, 18pt, 8pt),
      (12pt, c-accent, 14pt, 6pt),
      (10.5pt, c-h3, 10pt, 5pt),
    ).at(calc.min(it.level, 3) - 1)
    set text(size: size, fill: color, weight: "bold")
    let content = {
      if it.numbering != none and it.level <= 2 { number(it) }
      it.body
    }
    if it.level == 1 {
      block(
        width: 100%,
        above: above,
        below: below + 0.625pt,
        sticky: true,
        inset: (bottom: 4pt + 0.625pt),
        stroke: (bottom: 1.25pt + c-title),
        content,
      )
    } else {
      block(above: above, below: below, sticky: true, content)
    }
  }

  // Referencias a secciones: @etiqueta → «§2.4», con enlace.
  show ref: it => {
    let el = it.element
    if el != none and el.func() == heading {
      let n = counter(heading).at(el.location())
      link(el.location(), "§" + n.slice(0, calc.min(el.level, 2)).map(str).join("."))
    } else { it }
  }

  // Bloque de título.
  block(below: 5pt, text(size: 22pt, fill: c-title, weight: "bold", title))
  block(
    width: 100%,
    below: 15pt + 0.875pt,
    inset: (bottom: 8pt + 0.875pt),
    stroke: (bottom: 1.75pt + c-title),
    text(size: 11.5pt, style: "italic", fill: c-accent, subtitle),
  )

  body
}
