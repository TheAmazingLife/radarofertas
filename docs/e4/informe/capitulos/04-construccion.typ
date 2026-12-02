#import "../e4.typ": *

= Ciencias aplicadas y construcción <construccion>

#guia(
  criterio: [C5 · 10 % (KPI 1.2). Destacado: dos o más aplicaciones «con formulación, supuestos, procedimiento, resultados y su efecto verificado sobre el sistema», al nivel de ingeniería civil informática y «no de un uso instrumental de bibliotecas: se entiende qué se calculó, con qué validez y con qué límites».],
  exige: [Desarrollo de las dos aplicaciones de matemática o ciencias de la ingeniería, con supuestos y resultados (enunciado §6, E4; §4.2.3). Cada una sigue los mismos cinco apartados: formulación, supuestos, procedimiento, resultados, efecto y límites.],
  fuentes: [PRD §9.6 (CI-1, CI-2 y la ley de Little); SRS §2.7; informe E2, «Dimensionamiento» y «Aplicación de ciencias de la ingeniería»; E3, lámina «Ciencias».],
)

== Aplicación 1: distancia ortodrómica e índice espacial <ciencia-1>

#guia(
  exige: [CI-1: fórmula de Haversine y consulta espacial con PostGIS + índice GiST, O(log n + k) frente a O(n). Validar con el error relativo ≤ 0,5 % frente a `ST_Distance` sobre `geography` y tiempos con 10², 10³ y 10⁴ ofertas, con y sin índice (PRD §9.6).],
  fuentes: [`apps/web/src/mapa/haversine.ts` y su prueba; REF-10 (Sinnott) en `refs.yml`.],
)

=== Formulación

#pend()

=== Supuestos y límites de validez

#pend()

=== Procedimiento y resultados

#pend()

=== Efecto sobre el sistema

#pend()

== Aplicación 2: criptografía aplicada y control de tasa <ciencia-2>

#guia(
  exige: [CI-2: hash de contraseñas (bcrypt o Argon2), firma de sesiones (JWT) y ventana deslizante. Validar: 20 POST → 3 aceptados y 17 HTTP 429; hashes no reversibles; tokens vencidos o adulterados rechazados (PRD §9.6). Indicar la amenaza que aborda cada esquema y las garantías que ofrece (enunciado §4.2.3).],
  fuentes: [`apps/api/app/seguridad.py`, `apps/api/tests/test_seguridad.py` y `test_auth.py`.],
)

=== Formulación

#pend()

=== Supuestos y límites de validez

#pend()

=== Procedimiento y resultados

#pend()

=== Efecto sobre el sistema

#pend()

== Dimensionamiento de la carga <dimensionamiento>

#guia(
  exige: [Obligatorio: «dimensionar la carga esperada» y su memoria de cálculo forman parte del artefacto 3 (enunciado §4.1, actividad 3; @tab-artefactos). Lo opcional es desarrollarlo como tercera aplicación de ciencias (ley de Little), que refuerza el nivel Destacado de C5. Cadena de dimensionamiento del piloto con sus supuestos explícitos.],
  fuentes: [Informe E2, «Dimensionamiento»; PRD §2.3. *Observación abierta de E1* (PRD §16.1, R1-C2): los supuestos de adopción del 2 % y DAU/MAU no tienen fuente.],
)

#pend()

== Estructura de la implementación <implementacion>

#guia(
  criterio: [C6 · 10 % (KPI 1.3): «implementación descrita a nivel de componentes y responsabilidades».],
  exige: [Estructura de la implementación y tecnologías (enunciado §6, E4).],
  fuentes: [`README.md` (estructura y stack); `specs/001` a `specs/006` (una especificación por funcionalidad); `apps/api/app/routers/`, `apps/web/src/`; ADR-008 (Tailwind).],
)

#tabla([Componentes y responsabilidades])[
  #data-table(
    columns: (22%, 28%, 30%, 20%),
    header: ([Componente], [Ubicación en el repositorio], [Responsabilidad], [RF que atiende]),
    [], [], [], [],
    [], [], [], [],
  )
] <tab-componentes>

== Despliegue reproducible y entornos <despliegue>

#guia(
  criterio: [C6 · 10 %: «despliegue reproducible y documentado, con entornos diferenciados. El repositorio permite instalar el sistema siguiendo el manual».],
  exige: [Despliegue reproducible (enunciado §6, E4). Distinguir el entorno local, el de previsualización y el de producción. El paso a paso va en el manual de instalación (Anexo E).],
  fuentes: [`specs/006-despliegue-ci/` (incluido `quickstart.md`); `docker-compose.yml`; `.github/workflows/ci.yml`; `apps/api/vercel.json`; AGENTS.md, «Comandos». Hay que documentar que el equipo usa Podman y el repositorio documenta `docker compose`.],
)

#pend()
