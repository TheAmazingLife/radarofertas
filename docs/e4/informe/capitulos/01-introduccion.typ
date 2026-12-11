#import "../e4.typ": *

#pagebreak()

= Introducción <introduccion>

== Contexto y escenario de aplicación <contexto>

#guia(
  criterio: [Apoya C1 (KPI 1.1).],
  exige: [Contexto y escenario de aplicación (enunciado §6, E4; §3.2).],
  fuentes: [PRD §2.1 (escenario) y §2.3 (volúmenes del piloto); SRS §1 y §2. Población actualizada por PRD §15, C-13 (jóvenes de 17 a 30 años del Gran Concepción).],
)

RadarOfertas es el proyecto semestral de la asignatura *Proyecto Informático* (Ingeniería Civil Informática, Universidad de Concepción), desarrollado por un equipo de seis estudiantes en 2026. Es una aplicación web progresiva (PWA): se abre desde el navegador del teléfono, sin instalarla desde una tienda, y en ella la comunidad publica y encuentra rebajas presenciales de corta duración en el Gran Concepción.

Antes de este informe hubo tres entregas: la especificación de requisitos (SRS, E1, octubre de 2026), la revisión preliminar de diseño (E2), con la prueba de concepto, y la revisión crítica de diseño (E3), con el software en ejecución. Este informe (E4) reúne el diseño, lo construido, lo verificado y lo pendiente, para que un ingeniero que no participó pueda continuar el sistema. La @tab-escenario resume el escenario de aplicación.

#tabla([Escenario de aplicación])[
  #data-table(
    columns: (22%, 78%),
    header: ([Componente], [Descripción]),
    [Dominio],
      [Comercio minorista presencial (supermercados, farmacias, minimarkets, almacenes) y la compra peatonal cotidiana],
    [Comunidad usuaria],
      [Jóvenes de 17 a 30 años del Gran Concepción; el SRS hablaba de estudiantes y transeúntes del centro de Concepción y de los campus de la UdeC y la USS. La población alcanzable del piloto es de unas 25.000 personas (@tab-dimensionamiento). Sigue abierta la edad mínima: con 17 años el servicio llega a menores y la política de privacidad debe preverlo],
    [Área de servicio],
      [Rectángulo que cubre el Gran Concepción, de Tomé a Lota. Fuera de él la publicación se rechaza. Es provisional: los límites no se han contrastado sobre OpenStreetMap],
    [Condiciones de operación],
      [Teléfonos con 4G/5G o Wi-Fi pública, usados en la vía pública o dentro del local, con luz y cobertura variables. Chile registra 135 accesos a internet por cada 100 habitantes (EV-5, @subtel-2025)],
    [Plataformas],
      [Cualquier navegador móvil moderno (Safari en iOS, Chrome y Firefox en Android), sin paquetes APK ni IPA],
    [Recursos],
      [Infraestructura solo en niveles gratuitos (Vercel, Supabase, Cloudflare R2, GitHub Actions), con objetivo de US\$ 0 al mes. Después del semestre, un mantenedor voluntario con unas 2 h semanales (supuesto; ADR-001, ADR-002)],
    [Calendario],
      [Producto mínimo con los requisitos obligatorios desplegado y validado en la semana 13, antes de E3; 10 h semanales por integrante],
  )
] <tab-escenario>


== Objetivos <objetivos>

#guia(
  criterio: [Base de C11 (cumplimiento de objetivos con evidencia, @cumplimiento).],
  exige: [Objetivo general y objetivos específicos (enunciado §6, E4). Redactarlos verificables: @cumplimiento los evalúa uno por uno.],
  fuentes: [PRD §3.1 (objetivos actualizados desde SRS §1.2) y §3.2 (métricas de éxito).],
)

=== Objetivo general

Desplegar públicamente, antes de E3, un producto mínimo con todos los requisitos funcionales (RF) de prioridad _Must_ (obligatorios), validado con 3 a 5 usuarios: una aplicación web progresiva en la que la comunidad del Gran Concepción publique, modere y encuentre rebajas presenciales de corta duración, con una vigencia de 24 h por oferta, tratando solo los datos personales indispensables conforme a la Ley 21.719 @ley-21719 y con un costo de operación de US\$ 0 al mes.

=== Objetivos específicos

Son los cinco del SRS, actualizados con los cambios de E2; @cumplimiento evalúa cada uno, y el costo, parte del objetivo general, se evalúa en @costo-operacion.

#tabla([Objetivos específicos y su criterio de verificación])[
  #data-table(
    columns: (8%, 34%, 40%, 18%),
    header: ([ID], [Objetivo], [Criterio de verificación], [Requisitos]),
    [O1],
      [Permitir que un usuario con cuenta publique una oferta presencial con foto y ubicación en 30 s o menos], [Mediana del tiempo para publicar ≤ 30 s y ≥ 80 % de participantes que publican sin ayuda, en una validación con 3 a 5 personas; satisfacción SUS (_System Usability Scale_) ≥ 75. Foto de 500 KB o menos y sin etiquetas GPS],
      [RF-1, RNF-U-2, RNF-U-4, RNF-S-4],
    [O2],
      [Mostrar las ofertas aprobadas en un mapa con agrupación de marcadores y en una lista ordenada por distancia, visibles sin cuenta],
      [Percentil 95 de la latencia (p95) ≤ 400 ms en consultas de radio 5 km con 10 usuarios concurrentes; error de la distancia ≤ 0,5 % frente a la distancia geodésica; un usuario a 1 km ve la oferta en menos de 2 s],
      [RF-5, RNF-R-1; ADR-003],
    [O3],
      [Dar a cada oferta un ciclo de vida de 24 h con purga automática],
      [El 100 % de lo vencido deja de mostrarse a las 24 h y se borra, con su foto, en 25 h o menos],
      [RF-10],
    [O4],
      [Moderar en dos capas: aprobación previa por un moderador y ocultamiento por 3 reportes independientes], 
      [El mapa y la lista solo devuelven ofertas aprobadas, visibles 5 s o menos después de la recarga que sigue a la aprobación; con 3 reportes de cuentas distintas la oferta deja de aparecer en toda consulta],
      [RF-15, RF-3, RF-9],
    [O5],
      [Autenticar con minimización de datos, según la Ley 21.719],
      [Solo correo y hash de la contraseña por cuenta; la posición de quien consulta no se guarda; 0 datos personales en los registros],
      [RNF-S-1, RNF-M-3],
  )
] <tab-objetivos>

== Alcance final <alcance>

#guia(
  criterio: [Apoya C2 y C7 (lo construido debe coincidir con lo especificado).],
  exige: [Alcance final: qué quedó dentro y qué fuera, comparado con el MVP comprometido (enunciado §6, E4).],
  fuentes: [PRD §4 (alcance del MVP), §14.2 (línea de corte de E3) y §15, C-15 (purga y respaldo). Estado real en `main` al cierre.],
)

El producto mínimo comprometido en E1 eran los RF Must desplegados y validados en la semana 13, antes de E3: con la aprobación previa que agregó E2 (RF-15), 12 RF Must, más la purga cada 30 min y el respaldo horario de la base. Ese compromiso no se cumplió a tiempo. Cinco días antes de E3 no había código y el equipo adoptó una línea de corte: el flujo principal para E3 y el resto después. Los últimos RF Must llegaron a `main` el 09-12-2026 y ese mismo día se publicaron con el primer release (PR \#35). Un segundo release, también el 09-12-2026 (PR \#45), publicó los _Should_, la baja de cuenta, «Mis publicaciones» y el rediseño de la aplicación. Un tercero, el 10-12-2026 (PR \#50), publicó la política de privacidad, el aviso de primera visita y una corrección del pin al elegir el local.

Esta sección es la referencia única del estado del sistema al cierre (10-12-2026, 22:20 hora de Chile; 01:20 UTC del 11-12); los demás capítulos remiten a ella. Las fechas que cuentan pull requests y ejecuciones de GitHub usan el día en UTC, como los registros de GitHub. «Probado en el CI» significa que las pruebas automáticas pasan en la integración continua (CI) de GitHub Actions, que corre en cada pull request.

#tabla([Alcance final frente al producto mínimo comprometido])[
  #data-table(
    columns: (32%, 17%, 51%),
    header: ([Contenido], [Estado], [Situación al cierre]),
    [RF-14 cuentas, RF-1 y RF-2 foto y ubicación, RF-3 publicación, RF-15 aprobación, RF-4 y RF-5 mapa y lista],
      [En producción (17-11-2026)],
      [Línea de corte de E3. Funcionan de extremo a extremo; algunas validaciones manuales de las especificaciones quedaron sin registro],
    [RF-7 ficha y ruta (007)],
      [En producción (09-12-2026)],
      [Recorrido en un navegador; falta probarla en teléfonos],
    [RF-9 reportes, RF-11 límite por cuenta y RF-13 advertencias (008)],
      [En producción (09-12-2026)],
      [Probados en el CI y recorridos en local con un navegador automatizado (10-12-2026): cumplen los 4 pasos. En producción, sin recorrer (D-4)],
    [RF-10 purga cada 30 min y RNF-D-2 respaldo horario (009)],
      [Purga en producción (09-12-2026); respaldo (10-12-2026)],
      [Corren, pero *las ejecuciones programadas son irregulares* y el límite de 25 h no está garantizado (detalle abajo)],
    [RF-8 «Sigue disponible», RF-6 filtros, RF-12 búsqueda (Should), baja de cuenta (011), «Mis publicaciones» (012) y rediseño de la PWA (ADR-010)],
      [En producción (09-12-2026, PR \#45)],
      [Probados en el CI; en producción, solo una prueba de humo sin sesión. RF-8 se recorrió en local con un navegador automatizado (10-12-2026): cumplen los 5 pasos. Falta el recorrido con sesión en producción y en teléfonos],
    [Infraestructura: CI, entornos y despliegue (006)],
      [En operación],
      [El CI corre en cada pull request; falta hacerlo obligatorio (protección de `main`)],
    [Borrador sin conexión (flujo alterno de RF-3) y límite de consultas por IP (RNF-S-6)],
      [Fuera del producto mínimo],
      [El borrador vive en memoria; RNF-S-6 se adoptó en ADR-003 y no se construyó],
    [Mapa sin conexión, modo oscuro, pagos, notificaciones, apps nativas, panel para comercios],
      [Fuera desde E1],
      [—],
  )
] <tab-alcance>

Además, tres condiciones del piloto no se cumplen al cierre:

- *Purga y respaldo.* La primera purga, a mano, borró 7 ofertas vencidas y sus fotos. Desde que el workflow llegó a `main` (09-12-2026, PR \#28) hubo 4 de las 89 ejecuciones programadas esperadas, con huecos de casi 14 h y 13 h, y casi 17 h sin purga desde la última (08:35 UTC del 10-12) hasta el cierre (historial de GitHub Actions), así que el límite de 25 h no está garantizado. El respaldo corre desde el 10-12-2026 y su retención de 7 días funciona, pero depende de la misma programación (una copia programada y dos manuales), así que su pérdida máxima de 60 min tampoco está garantizada; falta comprobar una copia real y medir la restauración (D-18 y D-2 en @tab-deuda).
- *Política de privacidad y términos.* La política llegó a `main` el 10-12-2026 (PR \#25) y a producción con el tercer release (PR \#50, el mismo día), pero muestra a quien la lee nueve marcadores «Por confirmar», entre ellos el responsable, el correo de contacto y la edad mínima (JavaScript publicado, revisado el 11-12-2026 a las 01:17 UTC). Los términos no tienen texto: su página sigue mostrando «Texto por redactar». La Ley 21.719 rige desde el 01-12-2026 (D-3).
- *Validación con usuarios.* La validación de uso diseñada no se ejecutó; en su lugar, se aplicó un cuestionario breve de percepción a 10 personas (@validacion).

El cambio de alcance (C-15 y C-17) se justifica en @evolucion.

== Estructura del documento y localización de los artefactos de diseño <localizacion>

#guia(
  criterio: [C12 · 3 % y condición de aprobación: los siete artefactos del enunciado §4.1 deben «existir y resultar identificables en el informe final» (§7.2). Si falta uno, se reprueba el proyecto.],
  exige: [Un párrafo con la estructura del informe y la tabla de localización de los artefactos. La tabla de correspondencia con ABET está en el Anexo A.],
  fuentes: [Enunciado §4.1. Las referencias de la tabla se actualizan solas; completar la columna de evidencia cuando la sección esté escrita.],
)

El informe sigue los capítulos del enunciado (§6, E4), en el orden del índice de la primera página; la @tab-artefactos indica dónde está cada uno de los siete artefactos de diseño que exige el enunciado (§4.1).

*Cómo leer las referencias.* Cada identificador se define en el propio texto: RF, RNF y reglas de negocio (RB) en @tab-rf, @tab-rnf y @tab-rb; cambios respecto de E1 (C-n) en @tab-evolucion; alternativas (ALT), iteraciones (I) e intercambios (T) en @diseno; riesgos (R) en @tab-riesgos; deuda técnica (D) en @tab-deuda; decisiones de arquitectura (ADR) en el Anexo B; especificaciones 001 a 012 en @implementacion, y casos de prueba del SRS (TC) en @tab-trazabilidad y @tab-trazabilidad-rnf. CI-1 (distancia e índice espacial) y CI-2 (criptografía y control de tasa) son las aplicaciones de ciencias de @construccion, distintas del CI de integración continua. La _constitución_ del proyecto son seis principios no negociables: costo US\$ 0, minimización de datos, fotos limpias desde el cliente, purga en 25 h o menos, el PRD manda y no se inventan datos, y alcance acotado por el calendario. Las mediciones vienen de la prueba de concepto (PoC) de octubre de 2026 o del sistema final (09-12-2026), y cada tabla distingue el origen. El PRD (documento de requisitos del producto) reúne el SRS de E1 con los cambios posteriores; los documentos del repositorio que respaldan los datos se listan en @tab-traspaso.

#tabla([Localización de los siete artefactos de diseño exigidos (enunciado §4.1)])[
  #data-table(
    columns: (5%, 22%, 30%, 13%, 30%),
    header: ([\#], [Actividad], [Artefacto exigido], [Sección], [Evidencia concreta]),
    [1], [Identificación de la oportunidad], [Caso del problema, con datos y fuentes, y mapa de las partes interesadas], [@problema-evidencia, @partes-interesadas], [Evidencia EV-1 a EV-5 con su estado (@tab-evidencia); magnitud y sus supuestos (@tab-dimensionamiento); mapa de partes interesadas (@tab-partes)],
    [2], [Formulación de requisitos], [Especificación de requisitos con priorización], [@rf-finales, @rnf-finales], [RF finales con prioridad MoSCoW (@tab-rf); RNF con objetivo y método (@tab-rnf); evolución desde E1 (@tab-evolucion)],
    [3], [Análisis y síntesis], [Modelos y diagramas formales, y memoria de los cálculos o análisis], [@arquitectura, @dimensionamiento, @ciencia-1, @ciencia-2], [Diagramas C4 de contexto y de contenedores, modelo de datos y flujo principal; cadena de dimensionamiento con la ley de Little; Haversine y PostGIS; Argon2id, JWT y ventana deslizante],
    [4], [Generación de múltiples soluciones], [Espacio de soluciones, con alternativas descritas de manera comparable], [@alternativas], [ALT-1 a ALT-4 (construir, construir, integrar, construir), descritas con los mismos atributos (ADR-004)],
    [5], [Evaluación frente a los requisitos], [Matriz de decisión ponderada, con justificación de los pesos], [@matriz], [Seis criterios derivados de requisitos y restricciones, pesos de ADR-002, puntajes confirmados por la prueba de concepto y sensibilidad de ±10 puntos],
    [6], [Consideración de riesgos], [Registro de riesgos, actualizado a lo largo del semestre], [@riesgos, Anexo C], [Registro final (@tab-riesgos) y su evolución desde E1 (Anexo C)],
    [7], [Asunción de intercambios], [Al menos tres intercambios: «se sacrificó X para obtener Y, en razón de la restricción Z»], [@intercambios], [T-1 a T-3 de E2 y T-4 y T-5 del desarrollo, con lo que se sacrificó, lo que se obtuvo y la restricción (@tab-intercambios)],
  )
] <tab-artefactos>
