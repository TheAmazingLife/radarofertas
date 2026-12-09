#import "../e4.typ": *

= Operación, mantención y continuidad <operacion>

== Plan de operación <plan-operacion>

#guia(
  criterio: [C10 · 6 % (KPI 2.2, 4.3). Destacado: «plan de operación con responsables, monitoreo, respaldos y manejo de incidentes». En desarrollo si es «una declaración de intenciones sin responsables ni procedimientos».],
  exige: [Plan de operación (enunciado §6, E4).],
  fuentes: [ADR-007 (respaldo de lo que persiste: `pg_dump` horario a R2); ADR-001 (riesgo residual: GitHub desactiva los workflows programados tras 60 días sin actividad en un repositorio público); PRD §15, C-3 (Supabase pausa el proyecto tras 7 días de baja actividad); PRD §13.3 (turnos de moderación); `.github/workflows/`.],
)

#tabla([Tareas de operación])[
  #data-table(
    columns: (24%, 18%, 16%, 42%),
    header: ([Tarea], [Responsable], [Frecuencia], [Procedimiento y señal de alerta]),
    [Moderación de la cola], [], [], [],
    [Monitoreo de cuotas (egress, almacenamiento)], [], [], [],
    [Respaldo y prueba de restauración], [], [], [],
    [Purga de ofertas vencidas], [], [], [],
  )
] <tab-operacion>

=== Manejo de incidentes

#pend()

== Deuda técnica y mejoras priorizadas <deuda>

#guia(
  criterio: [C10 · 6 %: «deuda técnica declarada y mejoras priorizadas con esfuerzo estimado».],
  exige: [Deuda técnica declarada y mejoras priorizadas (enunciado §6, E4).],
  fuentes: [PRD §4.3 (fuera del MVP), §13.2 (preguntas abiertas); @limitaciones; issues abiertos; AGENTS.md, «Por definir» (protección de `main`, despliegue automático).],
)

#tabla([Deuda técnica y mejoras priorizadas])[
  #data-table(
    columns: (6%, 40%, 14%, 14%, 26%),
    header: ([\#], [Elemento], [Prioridad], [Esfuerzo (h)], [Motivo]),
    [D-1], [], [], [], [],
  )
] <tab-deuda>

== Documentación de traspaso <traspaso>

#guia(
  criterio: [C10 · 6 %: «documentación de traspaso completa: manuales de instalación y de usuario, licenciamiento declarado».],
  exige: [Manuales de instalación y de usuario, y condiciones de licenciamiento (enunciado §6, E4). Aquí se resume qué contiene cada uno y dónde está; los manuales van en los Anexos E y F, y las licencias en @licencias.],
  fuentes: [`README.md`; AGENTS.md, «Comandos»; `specs/006-despliegue-ci/quickstart.md`.],
)

#pend()

== Plan de continuidad <continuidad>

#guia(
  criterio: [C10 · 6 %: «plan de continuidad coherente con los recursos supuestos en el escenario». R5-C6 pide además un «responsable identificado más allá del semestre».],
  exige: [Plan de continuidad para el escenario definido (enunciado §6, E4): quién mantiene el sistema después del semestre, con qué costo y qué pasa si se superan los niveles gratuitos.],
  fuentes: [@costo-operacion; SRS §7.3 y §7.4 (sustentabilidad); restricción _sustainability_ en @tab-restricciones.],
)

#pend()
