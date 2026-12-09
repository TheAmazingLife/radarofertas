#import "../e4.typ": *

= Conclusiones y aprendizaje <conclusiones>

#guia(criterio: [C11 · 5 % (KPI 7.1, 7.2). En desarrollo si las conclusiones son triviales («aprendimos a trabajar en equipo») o si son un resumen del informe sin evaluación.])

== Cumplimiento de los objetivos <cumplimiento>

#guia(
  criterio: [C11: «evalúa el cumplimiento de los objetivos con evidencia».],
  exige: [Cumplimiento de objetivos con evidencia (enunciado §6, E4). Un veredicto por cada objetivo de @objetivos.],
  fuentes: [@objetivos; @tab-medicion-rnf; @validacion; @tab-trazabilidad.],
)

#tabla([Cumplimiento de los objetivos])[
  #data-table(
    columns: (30%, 45%, 25%),
    header: ([Objetivo], [Evidencia], [Veredicto]),
    [Objetivo general], [], [],
    [], [], [],
  )
] <tab-cumplimiento>

== Análisis crítico del proceso de ingeniería <proceso>

#guia(
  criterio: [C11: «analiza críticamente qué funcionó y qué no en el proceso de ingeniería».],
  exige: [Análisis crítico del proceso (enunciado §6, E4): del diseño y de la toma de decisiones, no solo del trabajo en equipo.],
  fuentes: [PRD §14.1 (situación al 12-11-2026), §14.2 (línea de corte de E3); bitácora (Anexo H); observaciones recibidas (PRD §16).],
)

#pend()

== Conocimiento y tecnología adquiridos <aprendizaje>

#guia(
  criterio: [C11. Destacado: «identifica el conocimiento y la tecnología nueva adquirida, cómo la adquirió y evalúa la eficacia de esa estrategia de aprendizaje».],
  exige: [Conocimiento y tecnología adquiridos de manera autónoma (enunciado §6, E4).],
  fuentes: [Cada integrante aporta lo suyo: PostGIS, Spec Kit, FastAPI, PWA y compresión en el cliente, CI con GitHub Actions, uso de IA (Anexo I).],
)

#tabla([Conocimiento adquirido de manera autónoma])[
  #data-table(
    columns: (22%, 26%, 26%, 26%),
    header: ([Tema o tecnología], [Para qué se necesitó], [Cómo se aprendió], [Eficacia de esa estrategia]),
    [], [], [], [],
  )
] <tab-aprendizaje>

== Qué haríamos distinto <distinto>

#guia(
  criterio: [C11. Destacado: «señala con precisión qué haría distinto».],
  exige: [Modificaciones que el equipo introduciría (enunciado §6, E4). Cada una concreta y ligada a una causa observada.],
)

#pend()
