#import "../e4.typ": *

= Verificación y validación <vyv>

#guia(exige: [Integridad académica (enunciado §9.2): la fabricación de datos de validación o de resultados de medición es falta, no un nivel bajo de desempeño. Todo valor de este capítulo sale de una ejecución con registro adjunto; si no existe, se deja la marca de pendiente y se declara en @limitaciones.])

== Estrategia de pruebas <estrategia-pruebas>

#guia(
  criterio: [C7 · 12 % (KPI 6.1, 6.2, 6.3): «estrategia de pruebas ejecutada con cobertura reportada».],
  exige: [Estrategia y ejecución de pruebas con cobertura reportada (enunciado §6, E4).],
  fuentes: [`apps/api/tests/` (Pytest, con integración contra PostGIS); `apps/web/src/**/*.test.ts` (Vitest); `.github/workflows/ci.yml`; `specs/*/tasks.md`.],
)

#pend()

== Ejecución y cobertura <cobertura>

#guia(
  exige: [Resultados de la suite y cobertura por aplicación, con la fecha y el commit medidos.],
  fuentes: [Log del CI: la cobertura real de la API con integración sale en `gh run view --log` (en local la integración se omite si no hay base de datos). Para la PWA: `npm test -- --coverage`.],
)

#tabla([Resultados de las pruebas automatizadas])[
  #data-table(
    columns: (18%, 16%, 14%, 14%, 14%, 24%),
    header: ([Aplicación], [Pruebas], [Aprobadas], [Cobertura], [Umbral], [Ejecución (fecha, commit)]),
    [API (Pytest)], [], [], [], [], [],
    [PWA (Vitest)], [], [], [], [], [],
  )
] <tab-cobertura>

== Medición de los requisitos no funcionales <medicion-rnf>

#guia(
  criterio: [C7 · 12 %. Destacado: «cada RNF medido con método reproducible y veredicto».],
  exige: [Medición de cada requisito no funcional (enunciado §6, E4). Incluir los que no se cumplieron o no se midieron, con su razón.],
  fuentes: [PRD §6 (objetivos); `docs/poc/resultados.md` y `docs/poc/datos/` (mediciones de la PoC en teléfonos reales); E3, lámina «RNF». Distinguir mediciones de la PoC de mediciones del sistema final.],
)

#tabla([Medición de los requisitos no funcionales])[
  #data-table(
    columns: (10%, 18%, 25%, 15%, 12%, 20%),
    header: ([RNF], [Objetivo], [Método reproducible], [Valor medido], [Veredicto], [Evidencia]),
    [RNF-R-1], [], [], [], [], [],
    [...], [], [], [], [], [],
  )
] <tab-medicion-rnf>

== Estudio de validación con usuarios <validacion>

#guia(
  criterio: [C7 · 12 %. Destacado: «validación con usuarios diseñada, ejecutada y analizada con método adecuado». En desarrollo si es «anecdótica».],
  exige: [Diseño, ejecución y análisis del estudio de validación (enunciado §6, E4). Dos instancias (§8.3): validación del concepto y de los requisitos (fase de diseño) y validación de uso con 3 a 5 personas del perfil que ejecutan la tarea principal. Instrumentos y datos en el Anexo D.],
  fuentes: [E3, lámina «Validación» (diseño del estudio); PRD P-18; REF-9 (SUS) y REF-11 (promedio SUS 68, meta de RNF-U-4). *Observación abierta de E1* (PRD §16.1, R1-C1): resultados de la encuesta y de la observación del levantamiento.],
)

=== Diseño del estudio

#pend()

=== Ejecución

#pend()

=== Resultados y análisis

#pend()

== Matriz de trazabilidad <trazabilidad>

#guia(
  criterio: [C7 · 12 %: «matriz de trazabilidad requisito ↔ prueba ↔ componente ↔ estado completa».],
  exige: [Matriz de trazabilidad (enunciado §6, E4). Una fila por RF y por RNF; el estado debe coincidir con lo demostrado en E5.],
  fuentes: [@tab-rf, @tab-rnf, @tab-componentes; nombres de las pruebas en `apps/*/tests` y `*.test.ts`.],
)

#tabla([Matriz de trazabilidad])[
  #data-table(
    columns: (12%, 30%, 25%, 18%, 15%),
    header: ([Requisito], [Prueba o medición], [Componente], [Resultado], [Estado]),
    [RF-1], [], [], [], [],
    [...], [], [], [], [],
  )
] <tab-trazabilidad>

== Defectos conocidos y limitaciones <limitaciones>

#guia(
  criterio: [C7 · 12 %: «declara defectos conocidos y limitaciones con honestidad, y usa juicio de ingeniería para concluir».],
  exige: [Defectos y limitaciones declarados (enunciado §6, E4), sin eufemismos (R5-C7 pide lo mismo en la defensa).],
  fuentes: [PRD §15, C-15 (purga y respaldo), §13.2 (preguntas abiertas); issues abiertos del repositorio; resultados de @medicion-rnf que no se cumplieron.],
)

#pend()
