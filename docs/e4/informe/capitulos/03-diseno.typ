#import "../e4.typ": *

= Requisitos, restricciones y diseño <diseno>

== Requisitos funcionales finales <rf-finales>

#guia(
  criterio: [C2 · 8 % (KPI 2.1): «RF y RNF finales, verificables». En desarrollo si «los requisitos finales no coinciden con lo construido».],
  exige: [Requisitos finales con priorización (enunciado §6, E4; §4.1, actividad 2: atómicos, priorizados y verificables).],
  fuentes: [PRD §5 y §5.1 (flujos alternos), §4.2 (Must). *Observación abierta de E1* (PRD §16.1, R1-C3): RF-13 y RF-14 son Must y no tienen detalle; falta también el de RF-15 (aprobación). El estado de cada RF se cruza con @trazabilidad.],
)

#tabla([Requisitos funcionales finales])[
  #data-table(
    columns: (10%, 48%, 12%, 30%),
    header: ([ID], [Requisito], [MoSCoW], [Criterio de aceptación]),
    [RF-1], [], [], [],
    [RF-2], [], [], [],
    [...], [], [], [],
  )
] <tab-rf>

== Requisitos no funcionales finales <rnf-finales>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Cada RNF con métrica, valor objetivo y justificación del valor.],
  exige: [RNF finales verificables (enunciado §6, E4). Su medición va en @medicion-rnf, no aquí.],
  fuentes: [PRD §6.1 a §6.7. *Observación abierta de E1* (PRD §16.1, R1-C4; P-42): justificar los umbrales con referencia o con el calendario de demostraciones.],
)

#tabla([Requisitos no funcionales finales])[
  #data-table(
    columns: (11%, 37%, 22%, 30%),
    header: ([ID], [Requisito y métrica], [Valor objetivo], [Justificación del valor]),
    [RNF-R-1], [], [], [],
    [...], [], [], [],
  )
] <tab-rnf>

== Evolución de la especificación respecto de E1 <evolucion>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Destacado: «justifica cada cambio respecto de E1 con su causa […] la evolución de la especificación se puede reconstruir».],
  exige: [Requisitos finales y su evolución justificada (enunciado §6, E4).],
  fuentes: [PRD §15 (C-1 a C-15, con disparador y efecto verificado) y la nota de cifras al pie de esa tabla. Agregar los cambios posteriores al 18-11-2026.],
)

#tabla([Cambios de la especificación respecto del SRS de E1])[
  #data-table(
    columns: (7%, 14%, 20%, 20%, 24%, 15%),
    header: ([\#], [Cambio], [E1 decía], [Versión final], [Causa (evidencia)], [Fuente]),
    [C-1], [], [], [], [], [],
    [...], [], [], [], [], [],
  )
] <tab-evolucion>

== Registro final de restricciones <restricciones>

#guia(
  criterio: [C2 · 8 % (KPI 2.1). Destacado: «registro de restricciones completo, con métrica y con la alternativa descartada por cada una».],
  exige: [Registro final de restricciones (enunciado §6, E4). Al menos seis, obligatorias _cost_, _schedule_ y _legal considerations_ (§5.1). Incluir los estándares adoptados (WCAG 2.1, OpenAPI, C4, ISO 8601): ABET pide «engineering standards and multiple constraints» (Anexo A).],
  fuentes: [PRD §10 y §10.1 (letra chica de los niveles gratuitos); SRS §2.6; ADR-002 (_cost_ se minimiza). La evolución E1 → E4 del registro va en el Anexo C.],
)

#tabla([Registro final de restricciones])[
  #data-table(
    columns: (15%, 27%, 12%, 22%, 24%),
    header: ([Restricción (catálogo ABET)], [Enunciado en este proyecto], [Origen], [Métrica de verificación], [Alternativa descartada por su causa]),
    [_Cost_], [], [], [], [],
    [_Schedule_], [], [], [], [],
    [_Legal considerations_], [], [], [], [],
    [], [], [], [], [],
    [], [], [], [], [],
    [], [], [], [], [],
  )
] <tab-restricciones>

== Espacio de soluciones <alternativas>

#guia(
  criterio: [C3 · 12 % (KPI 2.1, 6.3). Destacado: «tres o más alternativas genuinamente distintas al mismo nivel de detalle».],
  exige: [Espacio de soluciones (enunciado §6, E4; §4.2.1: alternativas que difieran en arquitectura, tecnología o modelo de operación, incluida la de integrar o adquirir).],
  fuentes: [Informe E2, capítulo «Espacio de soluciones» (ALT-1 a ALT-4); ADR-004 (ALT-3 y ALT-4 con hosting gratuito; ALT-4 queda como plan B).],
)

#pend()

== Matriz de decisión y análisis de sensibilidad <matriz>

#guia(
  criterio: [C3 · 12 % (KPI 2.1, 6.3). Destacado: criterios derivados de requisitos y restricciones, pesos justificados, sensibilidad y razón del descarte de cada alternativa; «un tercero podría reconstruir la decisión».],
  exige: [Matriz de decisión con análisis de sensibilidad (enunciado §6, E4; §4.1, actividad 5).],
  fuentes: [Informe E2, «Evaluación y decisión» (criterios y pesos, matriz, sensibilidad, descarte); ADR-002 (reponderación y escala de costo); `docs/poc/resultados.md`, «Efecto en la matriz de decisión». Indicar si la decisión cambió después de E2.],
)

#pend()

== Iteraciones del diseño <iteraciones>

#guia(
  criterio: [C4 · 10 % (KPI 2.1, 6.3). Destacado: tres o más iteraciones, cada una con disparador, alternativas del momento, decisión, trade-off y «efecto verificado con evidencia». En desarrollo si se presentan «como avances de desarrollo».],
  exige: [Las tres iteraciones documentadas con sus cuatro elementos (enunciado §4.2.2): desencadenante, alternativas consideradas, decisión y criterio, efecto verificado después del cambio.],
  fuentes: [ADR-001 a ADR-008 (Anexo B); PRD §15 (columnas «Disparador» y «Efecto verificado»); E3, lámina «Iteraciones». Elegir las que tengan efecto verificado medido: por ejemplo C-1 y C-7 tienen medición de la PoC; C-5 y C-8 aún no.],
)

#tabla([Iteraciones del diseño])[
  #data-table(
    columns: (6%, 19%, 19%, 19%, 25%, 12%),
    header: ([\#], [Desencadenante (evidencia)], [Alternativas del momento], [Decisión y criterio], [Efecto verificado (medición o prueba)], [ADR]),
    [I-1], [], [], [], [], [],
    [I-2], [], [], [], [], [],
    [I-3], [], [], [], [], [],
  )
] <tab-iteraciones>

== Intercambios asumidos <intercambios>

#guia(
  criterio: [C4 · 10 %: «trade-offs enunciados en la forma exigida y ligados a restricciones concretas». Artefacto 7 (@tab-artefactos).],
  exige: [Al menos tres intercambios con la forma «se sacrificó X para obtener Y, en razón de la restricción Z» (enunciado §4.1, actividad 7). Cada uno con su costo real.],
  fuentes: [PRD §12.1 (trade-offs declarados, E2 lámina 11); informe E2, «Trade-offs»; ADR-006 (sin caché de borde) y ADR-007 (respaldo parcial).],
)

#tabla([Intercambios asumidos])[
  #data-table(
    columns: (6%, 28%, 28%, 22%, 16%),
    header: ([\#], [Se sacrificó (X)], [Para obtener (Y)], [En razón de (Z)], [Fuente]),
    [T-1], [], [], [], [],
    [T-2], [], [], [], [],
    [T-3], [], [], [], [],
  )
] <tab-intercambios>

== Arquitectura final <arquitectura>

#guia(
  criterio: [C6 · 10 % (KPI 1.3). Destacado: «diagramas formales consistentes (C4, modelo de datos, UML pertinente) y decisiones justificadas». En desarrollo si «la arquitectura documentada no corresponde a lo construido» o hay errores de notación.],
  exige: [Arquitectura final (enunciado §6, E4). Diagramas: C4 nivel 1 (contexto) y nivel 2 (contenedores), modelo de datos y secuencia del flujo principal (publicar → aprobar → ver en el mapa).],
  fuentes: [PRD §8 (modelo de datos), §9.2 (C4 nivel 2), §9.3 (secuencia), §9.4 (arquitectura frente a los RNF críticos); informe E2, «Arquitectura seleccionada»; `db/migrations/` (esquema real). `docs/arquitectura/` está vacía: dejar ahí la fuente de cada diagrama. Contrastar con el código al cierre.],
)

=== Contexto (C4 nivel 1)

#placeholder[Diagrama C4 nivel 1. Reemplazar por `#figure(image("ruta.svg"), caption: [...]) <fig-c4-1>`.]

=== Contenedores (C4 nivel 2)

#placeholder[Diagrama C4 nivel 2.]

=== Modelo de datos

#placeholder[Modelo entidad-relación (MER de Chen, PRD §15, C-12), igual al esquema de `db/migrations/`.]

=== Flujo principal

#placeholder[Diagrama de secuencia: publicar, aprobar y ver en el mapa.]

=== Relación entre la arquitectura y los RNF críticos

#pend()
