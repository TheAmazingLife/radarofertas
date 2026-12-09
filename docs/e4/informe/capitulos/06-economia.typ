#import "../e4.typ": *

= Análisis económico e implicancias <economia>

== Presupuesto estimado frente a ejecutado <presupuesto>

#guia(
  criterio: [C8 · 8 % (KPI 2.2). Destacado: «presupuesto estimado versus ejecutado con desglose por ítem y por rol, desviaciones explicadas».],
  exige: [Presupuesto estimado frente a ejecutado (enunciado §6, E4).],
  fuentes: [SRS §9.3 (horas-hombre por rol e infraestructura); horas reales de la bitácora (Anexo H). *Observación abierta de E1* (PRD §16.1, R1-C7; P-7): el valor hora de \$15.000 no tiene fuente; citar una fuente de remuneraciones en `refs.yml`.],
)

#tabla([Presupuesto estimado frente a ejecutado, por rol])[
  #data-table(
    columns: (24%, 13%, 13%, 13%, 13%, 24%),
    header: ([Rol], [Horas estimadas], [Horas ejecutadas], [Costo estimado], [Costo ejecutado], [Causa de la desviación]),
    [Jefe de proyecto], [], [], [], [], [],
    [Líder técnico], [], [], [], [], [],
    [Líder de calidad], [], [], [], [], [],
    [Líder de datos y seguridad], [], [], [], [], [],
    [Líder de operación], [], [], [], [], [],
    [*Total*], [], [], [], [], [],
  )
] <tab-presupuesto-rol>

#tabla([Infraestructura, licencias y servicios: estimado frente a ejecutado])[
  #data-table(
    columns: (26%, 18%, 18%, 38%),
    header: ([Ítem], [Estimado], [Ejecutado], [Comentario]),
    [], [], [], [],
  )
] <tab-presupuesto-item>

== Costo de operación proyectado <costo-operacion>

#guia(
  criterio: [C8 · 8 %: «costo de operación proyectado».],
  exige: [Costo de operación proyectado (enunciado §6, E4), con los límites del nivel gratuito y el umbral en que habría que pagar.],
  fuentes: [PRD §10.1 (letra chica de los niveles gratuitos) y la nota al pie de §15 (escenario de pago: Supabase Pro, US\$ 25/mes); ADR-001, ADR-004 (condición de egress); `docs/poc/datos/egress.csv`; E3, lámina «Costos».],
)

#pend()

== Análisis costo-beneficio <costo-beneficio>

#guia(
  criterio: [C8 · 8 %. Destacado: compara el costo del proyecto «con el valor aportado a los usuarios del escenario, en términos que estos reconocerían».],
  exige: [Análisis costo-beneficio (enunciado §6, E4). Expresar el valor en términos del usuario (por ejemplo, ahorro por compra), con su fuente.],
  fuentes: [REF-2 (INE: gasto en alimentación), REF-3 (SERNAC: dispersión de precios); resultados de @validacion.],
)

#pend()

== Registro final de riesgos <riesgos>

#guia(
  criterio: [Artefacto 6 (@tab-artefactos), exigido para aprobar. Apoya C3 y C10.],
  exige: [Registro final de riesgos (enunciado §6, E4): técnicos, de datos, legales, de disponibilidad de usuarios y de equipo, con probabilidad, impacto, mitigación y condición de activación (§4.1, actividad 6). Indicar cuáles se materializaron. La evolución va en el Anexo C.],
  fuentes: [PRD §12; PRD §15, C-10 (cambios del registro desde E1); E3, lámina «Riesgos».],
)

#tabla([Registro final de riesgos])[
  #data-table(
    columns: (7%, 26%, 10%, 9%, 9%, 25%, 14%),
    header: ([ID], [Riesgo], [Categoría], [Prob.], [Impacto], [Mitigación y condición de activación], [Estado final]),
    [R-1], [], [], [], [], [], [],
    [...], [], [], [], [], [], [],
  )
] <tab-riesgos>

== Implicancias éticas y legales <etica>

#guia(
  criterio: [C9 · 6 % (KPI 4.1, 4.2, 4.3). Destacado: analiza datos personales, sesgo, exclusión, accesibilidad y dependencia; fundamenta en la normativa o en códigos profesionales; «asume responsabilidad por el impacto de la solución, incluyendo lo que decidió no hacer y por qué».],
  exige: [Implicancias éticas y legales de la solución construida (enunciado §6, E4). Para los datos personales, los siete puntos del enunciado §5.3. La Ley 21.719 rige desde el 01-12-2026, durante el piloto.],
  fuentes: [PRD §11 (privacidad y legal), §8.4 (retención); REF-4 (leyes 19.628 y 21.719); PRD §15, C-8 (aprobación previa por fotos con terceros). *Observaciones abiertas de E1* (PRD §16.1, R1-C6): falta el procedimiento de portabilidad (P-27) y el plazo de eliminación de cuentas inactivas (P-43).],
)

#tabla([Tratamiento de datos personales (enunciado §5.3)])[
  #data-table(
    columns: (5%, 35%, 60%),
    header: ([\#], [Aspecto], [Situación en el sistema construido]),
    [1], [Datos tratados y finalidad], [],
    [2], [Base de licitud y consentimiento], [],
    [3], [Datos que se decidió no recolectar (minimización)], [],
    [4], [Medidas de seguridad: cifrado en tránsito y en reposo, control de acceso por rol, auditoría], [],
    [5], [Plazo de conservación y procedimiento de eliminación], [],
    [6], [Derechos del titular: acceso, rectificación, supresión, oposición y portabilidad], [],
    [7], [Datos sensibles o de niños, niñas y adolescentes], [],
  )
] <tab-datos-personales>

#pend()

== Licenciamiento de terceros <licencias>

#guia(
  criterio: [C9 · 6 %: «licenciamiento de terceros verificado y declarado»; C10 lo pide también en el traspaso.],
  exige: [Condiciones de licenciamiento (enunciado §6, E4, capítulos 6 y 7) y condiciones de servicio de terceros (restricción legal, §5.1).],
  fuentes: [`apps/web/package.json`, `apps/api/requirements.txt`; REF-5 (OSM: ODbL y política de teselas). Las licencias se pueden listar con `npx license-checker --summary` y `pip-licenses`.],
)

#tabla([Licencias de terceros])[
  #data-table(
    columns: (28%, 18%, 54%),
    header: ([Componente o servicio], [Licencia o términos], [Obligación que impone y cómo se cumple]),
    [], [], [],
  )
] <tab-licencias>
