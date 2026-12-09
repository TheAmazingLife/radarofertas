#import "../e4.typ": *

#pagebreak()

= Introducción <introduccion>

== Contexto y escenario de aplicación <contexto>

#guia(
  criterio: [Apoya C1 (KPI 1.1).],
  exige: [Contexto y escenario de aplicación (enunciado §6, E4; §3.2).],
  fuentes: [PRD §2.1 (escenario) y §2.3 (volúmenes del piloto); SRS §1 y §2. Población actualizada por PRD §15, C-13 (jóvenes de 17 a 30 años del Gran Concepción).],
)

#pend()

== Objetivos <objetivos>

#guia(
  criterio: [Base de C11 (cumplimiento de objetivos con evidencia, @cumplimiento).],
  exige: [Objetivo general y objetivos específicos (enunciado §6, E4). Redactarlos verificables: @cumplimiento los evalúa uno por uno.],
  fuentes: [PRD §3.1 (objetivos actualizados desde SRS §1.2) y §3.2 (métricas de éxito).],
)

=== Objetivo general

#pend()

=== Objetivos específicos

#pend()

== Alcance final <alcance>

#guia(
  criterio: [Apoya C2 y C7 (lo construido debe coincidir con lo especificado).],
  exige: [Alcance final: qué quedó dentro y qué fuera, comparado con el MVP comprometido (enunciado §6, E4).],
  fuentes: [PRD §4 (alcance del MVP), §14.2 (línea de corte de E3) y §15, C-15 (purga y respaldo). Estado real en `main` al cierre.],
)

#pend()

== Estructura del documento y localización de los artefactos de diseño <localizacion>

#guia(
  criterio: [C12 · 3 % y condición de aprobación: los siete artefactos del enunciado §4.1 deben «existir y resultar identificables en el informe final» (§7.2). Si falta uno, se reprueba el proyecto.],
  exige: [Un párrafo con la estructura del informe y la tabla de localización de los artefactos. La tabla de correspondencia con ABET está en el Anexo A.],
  fuentes: [Enunciado §4.1. Las referencias de la tabla se actualizan solas; completar la columna de evidencia cuando la sección esté escrita.],
)

#pend()

#tabla([Localización de los siete artefactos de diseño exigidos (enunciado §4.1)])[
  #data-table(
    columns: (5%, 25%, 35%, 12%, 23%),
    header: ([\#], [Actividad], [Artefacto exigido], [Sección], [Evidencia concreta]),
    [1], [Identificación de la oportunidad], [Caso del problema, con datos y fuentes, y mapa de las partes interesadas], [@problema-evidencia, @partes-interesadas], [],
    [2], [Formulación de requisitos], [Especificación de requisitos con priorización], [@rf-finales, @rnf-finales], [],
    [3], [Análisis y síntesis], [Modelos y diagramas formales, y memoria de los cálculos o análisis], [@arquitectura, @dimensionamiento, @ciencia-1, @ciencia-2], [],
    [4], [Generación de múltiples soluciones], [Espacio de soluciones, con alternativas descritas de manera comparable], [@alternativas], [],
    [5], [Evaluación frente a los requisitos], [Matriz de decisión ponderada, con justificación de los pesos], [@matriz], [],
    [6], [Consideración de riesgos], [Registro de riesgos, actualizado a lo largo del semestre], [@riesgos, Anexo C], [],
    [7], [Asunción de intercambios], [Al menos tres intercambios: «se sacrificó X para obtener Y, en razón de la restricción Z»], [@intercambios], [],
  )
] <tab-artefactos>
