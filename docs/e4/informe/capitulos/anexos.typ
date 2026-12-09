#import "../e4.typ": *

#pagebreak()

#heading(level: 1, numbering: none)[Anexos] <anexos>

#guia(
  criterio: [C4, C7, C10 y C12.],
  exige: [Bitácora de decisiones de diseño, registros de restricciones y riesgos, instrumentos y datos de las instancias de validación, manuales y declaración de uso de IA generativa (enunciado §6, E4). La bitácora semanal del equipo también se adjunta en E4 (§8.2).],
)

#tabla([Anexos del informe])[
  #data-table(
    columns: (9%, 61%, 30%),
    header: ([Anexo], [Contenido], [Origen de la exigencia]),
    [#link(<anexo-abet>)[A]], [Tabla de correspondencia con la definición ABET], [Rúbrica R4-C12],
    [#link(<anexo-adr>)[B]], [Bitácora de decisiones de diseño (ADR-001 a ADR-008)], [Enunciado §6, E4; R4-C4],
    [#link(<anexo-registros>)[C]], [Evolución de los registros de restricciones y riesgos (E1 → E4)], [Enunciado §6, E4],
    [#link(<anexo-validacion>)[D]], [Instrumentos y datos de la validación con usuarios, y consentimiento informado], [Enunciado §6, E4; §8.3],
    [#link(<anexo-instalacion>)[E]], [Manual de instalación], [Enunciado §6, E4; R4-C6, C10],
    [#link(<anexo-usuario>)[F]], [Manual de usuario], [Enunciado §6, E4; R4-C10],
    [#link(<anexo-api>)[G]], [Contrato de la API (OpenAPI)], [Si aplica: estándar técnico declarado],
    [#link(<anexo-bitacora>)[H]], [Bitácora semanal del equipo y actas de reunión], [Enunciado §8.2],
    [#link(<anexo-ia>)[I]], [Declaración de uso de IA generativa], [Enunciado §9.1; obligatoria],
  )
] <tab-anexos>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo A · Tabla de correspondencia con la definición ABET] <anexo-abet>

#guia(
  criterio: [C12 · 3 % (KPI 3.1, 3.3). Destacado: tabla «completa y exacta, con localización verificable de cada elemento». En desarrollo si «remite a secciones que no contienen lo que declaran».],
  exige: [La rúbrica la llama «Anexo F.2», pero no hay formato oficial: el formato lo define el equipo. Se arma con la definición pública de ABET (criterios 2025–2026: definición de _engineering design_, Student Outcome 2 y Criterio 5).],
  fuentes: [@abet-2025; las citas en inglés son textuales. Completar «Evidencia concreta» con la tabla, figura o medición exacta, no solo la sección.],
)

La tabla relaciona cada elemento de la definición de diseño de ingeniería de ABET con la sección del informe que lo evidencia. Se basa en los criterios de acreditación 2025–2026 @abet-2025: la definición de _engineering design_, el Student Outcome 2 y el Criterio 5.

#v(6pt)

#tabla([Correspondencia del informe con la definición ABET de diseño de ingeniería])[
  #data-table(
    columns: (25%, 33%, 14%, 28%),
    header: ([Elemento ABET], [Texto de referencia @abet-2025], [Sección], [Evidencia concreta]),
    [Satisfacer necesidades y especificaciones], [«a process of devising a system, component, or process to meet desired needs and specifications within constraints»], [@problema-evidencia, @rf-finales, @rnf-finales], [],
    [Dentro de restricciones], [«within constraints»; ejemplos: _cost, schedule, legal considerations, usability, maintainability_…], [@restricciones], [],
    [Proceso iterativo y de toma de decisiones], [«an iterative, creative, decision-making process»], [@iteraciones, @matriz], [],
    [Aplicación de ciencias básicas, matemática y ciencias de la ingeniería], [«the basic sciences, mathematics, and engineering sciences are applied to convert resources into solutions»], [@ciencia-1, @ciencia-2], [],
    [Identificar oportunidades], [Actividad del proceso de diseño], [@problema-evidencia, @estado-arte], [],
    [Desarrollar requisitos], [Actividad del proceso de diseño], [@rf-finales, @rnf-finales, @evolucion], [],
    [Análisis y síntesis], [Actividad del proceso de diseño], [@arquitectura, @dimensionamiento], [],
    [Generar múltiples soluciones], [Actividad del proceso de diseño], [@alternativas], [],
    [Evaluar soluciones frente a los requisitos], [Actividad del proceso de diseño], [@matriz, @medicion-rnf], [],
    [Considerar riesgos], [Actividad del proceso de diseño], [@riesgos], [],
    [Asumir intercambios], [Actividad del proceso de diseño], [@intercambios], [],
    [Salud pública, seguridad y bienestar], [Student Outcome 2: «with consideration of public health, safety, and welfare»], [@factores, @etica], [],
    [Factores globales, culturales, sociales, ambientales y económicos], [Student Outcome 2: «global, cultural, social, environmental, and economic factors»], [@factores, @costo-beneficio], [],
    [Estándares de ingeniería y restricciones múltiples], [Criterio 5: «incorporates appropriate engineering standards and multiple constraints»], [@restricciones], [],
  )
] <tab-abet>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo B · Bitácora de decisiones de diseño] <anexo-adr>

#guia(
  criterio: [C4 · 10 %: «la bitácora de ADR está completa y fechada».],
  exige: [Bitácora de decisiones de diseño (enunciado §6, E4). Índice con fecha y estado, y el texto de cada ADR a continuación.],
  fuentes: [`docs/adr/` (README e índice). Agregar los ADR posteriores al 16-11-2026, si los hay. Para pasar el texto desde Markdown: `pandoc -t typst ADR-00X.md`.],
)

#tabla([Índice de la bitácora de decisiones de diseño])[
  #data-table(
    columns: (11%, 13%, 52%, 24%),
    header: ([ADR], [Fecha], [Decisión], [Estado]),
    [ADR-001], [18-10-2026], [Supabase reemplaza a Neon como PostgreSQL + PostGIS], [Aceptada; ADR-007 reemplaza lo que se respalda],
    [ADR-002], [19-10-2026], [_Cost_ pasa de «exactamente US\$ 0» a costo minimizado, y se reponderan los criterios], [Aceptada],
    [ADR-003], [19-10-2026], [El perfil Explorador consulta sin cuenta], [Aceptada; ADR-006 reemplaza la caché de borde],
    [ADR-004], [19-10-2026], [ALT-4 y ALT-3 se evalúan con su hosting gratuito verificado; la decisión queda condicionada al egress], [Aceptada; ADR-006 precisa la condición],
    [ADR-005], [19-10-2026], [El límite de la foto publicada sube de 250 KB a 500 KB (RNF-R-2)], [Aceptada],
    [ADR-006], [12-11-2026], [Las respuestas con ofertas no usan caché de borde], [Aceptada],
    [ADR-007], [15-11-2026], [El respaldo `pg_dump` incluye solo lo que persiste], [Aceptada],
    [ADR-008], [16-11-2026], [Tailwind CSS para los estilos de la PWA], [Aceptada (02-12-2026); no cuenta como iteración],
  )
] <tab-adr>

#pend(body: [Texto completo de cada ADR])

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo C · Evolución de los registros de restricciones y riesgos] <anexo-registros>

#guia(
  exige: [Registros de restricciones y riesgos (enunciado §6, E4). La versión final está en @tab-restricciones y @tab-riesgos; aquí va cómo cambiaron entre E1, E2, E3 y E4, para que se pueda reconstruir la evolución (R4-C2).],
  fuentes: [SRS §2.6 y §12; PRD §10, §12 y §15 (C-4, C-10).],
)

#pend()

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo D · Instrumentos y datos de la validación con usuarios] <anexo-validacion>

#guia(
  exige: [Los instrumentos empleados y los datos obtenidos de las dos instancias de validación (enunciado §8.3), y la constancia del consentimiento informado. Datos anonimizados.],
  fuentes: [SRS, Anexos A y B (instrumentos del levantamiento); E3, lámina «Validación»; respuestas y registros de observación.],
)

#pend()

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo E · Manual de instalación] <anexo-instalacion>

#guia(
  criterio: [C6: «el repositorio permite instalar el sistema siguiendo el manual»; C10: traspaso.],
  exige: [Instalación desde cero en local y despliegue en los servicios gratuitos, con variables de entorno (sin secretos) y verificación final. Probarlo con alguien que no lo haya instalado antes.],
  fuentes: [AGENTS.md, «Comandos»; `docker-compose.yml`; `apps/*/.env.example`; `specs/006-despliegue-ci/quickstart.md`.],
)

#pend()

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo F · Manual de usuario] <anexo-usuario>

#guia(
  exige: [Uso por perfil: explorar sin cuenta, crear cuenta y publicar, confirmar o reportar, y moderar la cola. Con capturas del sistema final.],
  fuentes: [PRD §2.2 (perfiles), §5 (RF); `docs/mockups/` solo como referencia: las capturas deben ser del sistema real.],
)

#pend()

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo G · Contrato de la API] <anexo-api>

#guia(
  exige: [Si se declara OpenAPI como estándar técnico (@restricciones), adjuntar el contrato o su resumen por ruta.],
  fuentes: [FastAPI genera el contrato en `/openapi.json`; rutas en `apps/api/app/routers/`.],
)

#pend()

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo H · Bitácora semanal del equipo y actas de reunión] <anexo-bitacora>

#guia(
  exige: [Registro de acuerdos, responsables, plazos y estado (enunciado §8.2). Además, las actas: cada integrante condujo al menos dos reuniones.],
  fuentes: [SRS, Anexo C (bitácora hasta E1); actas posteriores.],
)

#tabla([Bitácora semanal del equipo])[
  #data-table(
    columns: (14%, 44%, 16%, 13%, 13%),
    header: ([Fecha], [Acuerdo], [Responsable], [Plazo], [Estado]),
    [], [], [], [], [],
  )
] <tab-bitacora>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo I · Declaración de uso de IA generativa] <anexo-ia>

#guia(
  exige: [Qué herramientas se emplearon, en qué componentes y con qué propósito (enunciado §9.1). El equipo responde íntegramente por el contenido entregado. Cada integrante agrega sus filas.],
  fuentes: [Formato de la declaración del informe E2.],
)

#tabla([Declaración de uso de IA generativa])[
  #data-table(
    columns: (22%, 30%, 48%),
    header: ([Herramienta], [Componente o sección], [Propósito]),
    [Claude (Anthropic), mediante Claude Code], [Estructura base del informe (02-12-2026)], [Ordenar los capítulos según el enunciado §6 y la rúbrica R4; redactar las guías de cada sección (criterio, exigencia y documentos fuente); armar las tablas vacías, la tabla de correspondencia ABET (con citas textuales obtenidas de abet.org) y el índice de ADR (fechas y estados copiados de `docs/adr/`); pasar REF-1 a REF-11 del SRS a `refs.yml`. No generó datos ni resultados. La estructura la aprobó A. Bustos.],
    [], [], [],
  )
] <tab-ia>
