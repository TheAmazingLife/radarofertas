#import "../e4.typ": *

= El problema y su contexto <problema>

== Formulación del problema, evidencia y magnitud <problema-evidencia>

#guia(
  criterio: [C1 · 10 % (KPI 1.1). Destacado: «caracteriza el problema con evidencia y magnitud, identifica a los afectados».],
  exige: [Formulación del problema con evidencia y magnitud (enunciado §6, E4); consecuencias de no abordarlo (§4.1, actividad 1).],
  fuentes: [PRD §1.2 a §1.4; SRS §2.3; REF-2 (INE), REF-3 (SERNAC), REF-7 (SUBTEL) en `refs.yml`. *Observaciones abiertas de la corrección de E1* (PRD §16.1, R1-C1): la evidencia es indirecta (EV-3 y EV-4 siguen como hipótesis) y los componentes 1 y 3 describen la ausencia de la solución, no el problema; reformularlos aquí. R1-C2: respaldar la población (~25.000) y las tasas del dimensionamiento o declararlas como supuestos.],
)

#pend()

== Partes interesadas <partes-interesadas>

#guia(
  criterio: [C1 (KPI 1.1): identificar a los afectados. Es parte del artefacto 1 (@tab-artefactos).],
  exige: [Mapa de las partes interesadas (enunciado §4.1, actividad 1) y perfiles de usuario (§3.2).],
  fuentes: [PRD §2.2 (perfiles); SRS §2.4; PRD §15, C-5 y C-11 (explorador sin cuenta, moderador con rol).],
)

#pend()

== Estado del arte y soluciones existentes <estado-arte>

#guia(
  criterio: [C1 (KPI 1.1). Destacado: «revisa el estado del arte con referencias pertinentes».],
  exige: [Estado del arte (enunciado §6, E4) y por qué las soluciones existentes resultan insuficientes (§4.1, actividad 1).],
  fuentes: [SRS §2.1 y §2.3; E2, espacio de soluciones (ALT-3, integrar o adquirir). Citar cada producto o estudio en `refs.yml`.],
)

#pend()

== Factores del entorno y su efecto en el diseño <factores>

#guia(
  criterio: [C1 (KPI 2.3, 4.1). Destacado: pronunciarse sobre cada factor «mostrando cómo influyeron en el diseño». Si un factor no aplica, decirlo y explicar por qué. Corresponde al Student Outcome 2 de ABET (Anexo A).],
  exige: [Implicancias de salud, seguridad, sociales, culturales, ambientales y económicas consideradas (enunciado §6, E4).],
  fuentes: [SRS §7 (§7.1 a §7.4); PRD §11 (privacidad), §15, C-8 (aprobación previa por fotos de terceros). La ética de la solución construida va en @etica; aquí, el efecto de cada factor sobre el diseño.],
)

#tabla([Factores del entorno y decisión de diseño que provocó cada uno])[
  #data-table(
    columns: (18%, 37%, 33%, 12%),
    header: ([Factor (ABET SO2)], [Consideración en RadarOfertas], [Decisión de diseño que provocó], [Sección]),
    [Salud pública], [], [], [],
    [Seguridad], [], [], [],
    [Bienestar], [], [], [],
    [Global], [], [], [],
    [Cultural], [], [], [],
    [Social], [], [], [],
    [Ambiental], [], [], [],
    [Económico], [], [], [],
  )
] <tab-factores>
