#import "../e4.typ": *

#pagebreak()

= Introducción <introduccion>

== Contexto y escenario de aplicación <contexto>

#guia(
  criterio: [Apoya C1 (KPI 1.1).],
  exige: [Contexto y escenario de aplicación (enunciado §6, E4; §3.2).],
  fuentes: [PRD §2.1 (escenario) y §2.3 (volúmenes del piloto); SRS §1 y §2. Población actualizada por PRD §15, C-13 (jóvenes de 17 a 30 años del Gran Concepción).],
)

RadarOfertas es el proyecto semestral de Proyecto Informático (Ingeniería Civil Informática, Universidad de Concepción), desarrollado por un equipo de seis estudiantes en 2026. Es una aplicación web progresiva (PWA): se abre desde el navegador del teléfono, sin instalarla desde una tienda, y en ella la comunidad publica y encuentra rebajas presenciales de corta duración en el Gran Concepción (PRD §1.1).

El proyecto pasó por cuatro entregas antes de este informe: la especificación de requisitos (SRS, E1, octubre de 2026), la revisión preliminar de diseño (E2), con la prueba de concepto de octubre, y la revisión crítica de diseño (E3), expuesta con el software en ejecución (`docs/e3/README.md`). Este informe (E4) es el registro final: reúne el diseño, lo construido, lo verificado y lo que quedó pendiente, para que un ingeniero que no participó pueda continuar el sistema. La @tab-escenario resume el escenario de aplicación.

#tabla([Escenario de aplicación])[
  #data-table(
    columns: (20%, 58%, 22%),
    header: ([Componente], [Descripción], [Fuente]),
    [Dominio], [Comercio minorista presencial (supermercados, farmacias, minimarkets, almacenes) y la compra peatonal cotidiana], [SRS §2.3],
    [Comunidad usuaria], [Jóvenes de 17 a 30 años del Gran Concepción; el SRS hablaba de estudiantes y transeúntes del centro de Concepción y de los campus de la UdeC y la USS. Su tamaño, unas 25.000 personas, es un supuesto sin fuente (@tab-supuestos-magnitud). Sigue abierta la edad mínima: con 17 años el servicio llega a menores y la política de privacidad debe preverlo (P-5)], [PRD §2.1; §15, C-13],
    [Área de servicio], [Rectángulo que cubre el Gran Concepción, de Tomé a Lota (latitud −37,15 a −36,50; longitud −73,25 a −72,85). Fuera de él la publicación se rechaza. Es provisional: los límites no se han contrastado sobre OpenStreetMap], [PRD §13.3 (P-24, D7 de la 003)],
    [Condiciones de operación], [Teléfonos con 4G/5G o Wi-Fi pública, usados en la vía pública o dentro del local, con luz y cobertura variables. Chile registra 135 accesos a internet por cada 100 habitantes (EV-5, @subtel-2025)], [SRS §2.3],
    [Plataformas], [Cualquier navegador móvil moderno (Safari en iOS, Chrome y Firefox en Android), sin paquetes APK ni IPA], [SRS §2.5],
    [Recursos], [Infraestructura solo en niveles gratuitos (Vercel, Supabase, Cloudflare R2, GitHub Actions), con objetivo de US\$ 0 al mes. Después del semestre, un mantenedor voluntario con unas 2 h semanales (supuesto)], [SRS §2.3, §7.3; ADR-001; ADR-002],
    [Calendario], [Producto mínimo con los requisitos obligatorios desplegado y validado en la semana 13, antes de E3; 10 h semanales por integrante], [SRS §2.6; PRD §10],
  )
] <tab-escenario>

Los volúmenes del piloto (usuarios activos, publicaciones diarias, ofertas activas y concurrencia) se derivan de una cadena de supuestos que se presenta en @problema-evidencia y se desarrolla en @dimensionamiento. Su consecuencia para el diseño es que la carga es baja y lo que limita son las cuotas de los niveles gratuitos (E2, lámina 3).

== Objetivos <objetivos>

#guia(
  criterio: [Base de C11 (cumplimiento de objetivos con evidencia, @cumplimiento).],
  exige: [Objetivo general y objetivos específicos (enunciado §6, E4). Redactarlos verificables: @cumplimiento los evalúa uno por uno.],
  fuentes: [PRD §3.1 (objetivos actualizados desde SRS §1.2) y §3.2 (métricas de éxito).],
)

=== Objetivo general

Desplegar públicamente, antes de E3, un producto mínimo con todos los RF Must, validado con 3 a 5 usuarios: una aplicación web progresiva en la que la comunidad del Gran Concepción publique, modere y encuentre rebajas presenciales de corta duración, con una vigencia de 24 h por oferta, tratando solo los datos personales indispensables conforme a la Ley 21.719 @ley-21719 y con un costo de operación de US\$ 0 al mes (PRD §4.1; SRS §2.6).

=== Objetivos específicos

Los objetivos específicos son los cinco del SRS §1.2, actualizados en el PRD §3.1 con los cambios de E2. Cada uno tiene un criterio de verificación tomado de las métricas de éxito del PRD §3.2; @cumplimiento los evalúa uno por uno. La restricción de costo (US\$ 0 al mes en la facturación de Vercel, Supabase y Cloudflare; PRD §3.2) forma parte del objetivo general y se evalúa en @costo-operacion.

#tabla([Objetivos específicos y su criterio de verificación])[
  #data-table(
    columns: (8%, 34%, 40%, 18%),
    header: ([ID], [Objetivo], [Criterio de verificación], [Fuente]),
    [O1], [Permitir que un usuario con cuenta publique una oferta presencial con foto y ubicación en 30 s o menos], [Mediana del tiempo para publicar ≤ 30 s y ≥ 80 % de participantes que publican sin ayuda, en una validación con 3 a 5 personas; SUS ≥ 75. Foto de 500 KB o menos y sin etiquetas GPS], [PRD §3.2; RNF-U-2, RNF-U-4, RF-1, RNF-S-4],
    [O2], [Mostrar las ofertas aprobadas en un mapa con agrupación de marcadores y en una lista ordenada por distancia, visibles sin cuenta], [p95 ≤ 400 ms en consultas de radio 5 km con 10 usuarios concurrentes; error de la distancia ≤ 0,5 % frente a la distancia geodésica; un usuario a 1 km ve la oferta en menos de 2 s], [PRD §3.1, §3.2; RNF-R-1, RF-5; ADR-003],
    [O3], [Dar a cada oferta un ciclo de vida de 24 h con purga automática], [El 100 % de lo vencido deja de mostrarse a las 24 h y se borra, con su foto, en 25 h o menos], [PRD §3.2; RF-10],
    [O4], [Moderar en dos capas: aprobación previa por un moderador y ocultamiento por 3 reportes independientes], [El mapa y la lista solo devuelven ofertas aprobadas, visibles 5 s o menos después de la recarga que sigue a la aprobación; con 3 reportes de cuentas distintas la oferta deja de aparecer en toda consulta], [PRD §3.1; RF-15, RF-3, RF-9; P-36],
    [O5], [Autenticar con minimización de datos, según la Ley 21.719], [Solo correo y hash de la contraseña por cuenta; la posición de quien consulta no se guarda; 0 datos personales en los registros], [PRD §3.1; RNF-S-1, RNF-M-3],
  )
] <tab-objetivos>

== Alcance final <alcance>

#guia(
  criterio: [Apoya C2 y C7 (lo construido debe coincidir con lo especificado).],
  exige: [Alcance final: qué quedó dentro y qué fuera, comparado con el MVP comprometido (enunciado §6, E4).],
  fuentes: [PRD §4 (alcance del MVP), §14.2 (línea de corte de E3) y §15, C-15 (purga y respaldo). Estado real en `main` al cierre.],
)

El producto mínimo comprometido en E1 eran los RF Must desplegados y validados en la semana 13, antes de E3. Con la aprobación previa que agregó E2 (RF-15), son 12 RF Must, más la purga cada 30 min y el respaldo horario de la base (`pg_dump`, RNF-D-2) (PRD §4.1, §4.2).

Ese compromiso no se cumplió completo. Al 12-11-2026, cinco días antes de E3, no había código en el repositorio (PRD §14.1), y el equipo adoptó una línea de corte: el flujo principal de extremo a extremo para E3, y el resto después (PRD §14.2). Después de E3 se construyó la ficha de detalle (RF-7, especificación 007) y, en la última semana, los otros cuatro RF Must y el respaldo: las especificaciones 008 (PR \#26) y 009 (PR \#28) se integraron en `main` el 09-12-2026. Al cierre, `main` tiene los 12 RF Must construidos y probados en el CI (235 pruebas de la API en la corrida del commit `7798140`), y el mismo día se publicaron en producción con el primer release (PR \#35; spec 006, `quickstart.md`, registro). Un segundo release, también el 09-12-2026 (PR \#45), publicó los _Should_, la baja de cuenta, «Mis publicaciones» y el rediseño de la aplicación. La @tab-alcance resume el estado de `main` y de producción al cierre.

#tabla([Alcance final frente al producto mínimo comprometido])[
  #data-table(
    columns: (17%, 30%, 38%, 15%),
    header: ([Estado], [Contenido], [Situación al cierre], [Fuente]),
    [Construido y desplegado el 17-11-2026 (7 de 12 RF Must)], [RF-14 cuentas y sesión (001); RF-1 y RF-2 foto y ubicación (002); RF-3 publicación (003); RF-15 cola de aprobación (004); RF-4 y RF-5 mapa y lista (005)], [Línea de corte de E3: código en `main`, publicado en Vercel el 17-11-2026 (registro de la 006). Quedan validaciones y mediciones de las 001 a 005 sin ejecutar (`specs/README.md`)], [PRD §14.2, §14.4; spec 006, `quickstart.md`],
    [Construido y desplegado el 09-12-2026], [RF-7 ficha y ruta (007)], [Integrado en `main` el 07-12-2026 y publicado con el release \#35; se validó en un navegador y falta probarlo en teléfonos], [PRD §14.4; spec 007, `quickstart.md`],
    [Infraestructura], [CI, entornos y despliegue (006)], [La CI corre en cada push a `main` y en cada pull request: Flake8 y Pytest para la API, contra un PostGIS temporal, y ESLint, verificación de tipos, Vitest y build para la PWA (`.github/workflows/ci.yml`). Falta proteger `main` y comprobar el despliegue automático (`AGENTS.md`)], [Spec 006],
    [Construido y desplegado el 09-12-2026], [RF-9 reportes y ocultamiento, RF-11 límite por cuenta y RF-13 advertencias y suspensión (008)], [Integrado en `main` el 09-12-2026, con 50 pruebas nuevas de la API en el CI (`test_reportes.py`, `test_limite.py` y `test_advertencias.py` en `main`; el PR \#26 informa 46, antes de las que agregó la revisión), entre ellas TC-08: 20 publicaciones concurrentes dan 3 aceptadas y 17 con 429. La migración `0004` se aplicó en Supabase antes del release \#35, que publicó la 008 (`db/migrations/README.md`). Recorrido manual en un navegador: #pend(body: [Por confirmar (T018 de la 008: no se ha recorrido en un navegador)])], [Spec 008, `quickstart.md`; PR \#26],
    [Construido y desplegado el 09-12-2026, salvo el respaldo], [RF-10 caducidad y purga, y RNF-D-2 respaldo horario (009)], [Integrado en `main` el 09-12-2026: purga cada 30 min y `pg_dump` horario desde GitHub Actions, probados en el CI (respaldo y restauración incluidos). Publicado con el release \#35: la primera purga en producción, a mano, borró 7 ofertas vencidas y sus 7 fotos (ejecución 48236956631). El respaldo no corre en producción: faltan el bucket privado de R2 y sus secretos, y desde el PR \#37 el workflow lo omite con un aviso; las pruebas reales siguen pendientes (T026)], [Spec 009, `quickstart.md` §6; PR \#28; PRD §15, C-15],
    [Construido y desplegado el 09-12-2026, segundo release (Should)], [RF-8 «Sigue disponible» (010)], [Integrado en `main` el 09-12-2026 y publicado con el PR \#45: `POST` y `GET /ofertas/{id}/confirmaciones` y el botón en la ficha, con 23 pruebas de la API en el CI del PR (corrida 48248817474). Recorrido en un navegador: #pend(body: [Por confirmar (T008 de la 010: no se ha recorrido)])], [PRD §14.4, C-20; spec 010; PR \#38],
    [Construido y desplegado el 09-12-2026, segundo release (Should)], [RF-6 filtros y RF-12 búsqueda por texto], [Integrados en `main` el 09-12-2026 con el rediseño de ADR-010 (PR \#42) y publicados con el PR \#45, en el cliente: el radio va en la consulta a la API; la categoría y el texto se filtran sobre lo que devuelve. Vitest 258 de 258 en el PR (ADR-010, «Efecto verificado»). Falta probar el hook `useOfertasCercanas`, porque no hay jsdom. El sprint 3 no se ejecutó como tal], [PRD §4.3, §14.4, C-20, C-23; spec 010; ADR-010],
    [Construido y desplegado el 09-12-2026, segundo release (fuera de los RF)], [Baja voluntaria de cuenta (011) y «Mis publicaciones» (012)], [Integradas en `main` el 09-12-2026 y publicadas con el PR \#45: `DELETE /auth/cuenta` borra la cuenta con sus ofertas, fotos, reportes, confirmaciones y eventos (SRS §5.3); `GET /cuenta/ofertas` devuelve las ofertas propias de menos de 25 h con su estado, lo que reabre P-33. Sus pantallas (`/cuenta` y `/mis-publicaciones`) llegaron a `main` con el rediseño de ADR-010 (PR \#42). En producción, sin sesión, las dos rutas responden 401 y las dos pantallas cargan (spec 006, `quickstart.md`, registro); falta el recorrido con sesión. Quedan por confirmar la última cuenta moderadora, el re-registro tras una suspensión y la retención en los respaldos (P-44 a P-46)], [PRD §14.4, C-21, C-22; specs 011 y 012; PR \#39, \#40, \#42 y \#45],
    [Fuera (Could y Won't)], [Mapa sin conexión, modo oscuro, búsqueda por dirección, dominio propio; pagos, reserva de stock, notificaciones push, apps nativas, panel para comerciantes], [Fuera del proyecto desde E1], [PRD §4.3; SRS §9.1],
    [Fuera del producto mínimo], [Borrador sin conexión (RF-3 EX-3); límite de 60 consultas por minuto por IP para el mapa sin cuenta (RNF-S-6)], [El borrador vive en memoria mientras la página está abierta. RNF-S-6 se adoptó en ADR-003 para después de E3 y no se construyó], [PRD §13.3 (D10 de la 003; P-15)],
  )
] <tab-alcance>

El cambio de alcance se registra en el PRD §15 (C-15 y C-17) y se justifica en @evolucion. Tiene consecuencias que este informe declara (PRD §14.4):

- La purga corre en producción desde el release \#35 (09-12-2026): la primera ejecución, a mano, borró 7 ofertas vencidas y sus 7 fotos, y la tabla `oferta` quedó vacía (spec 009, `quickstart.md` §6, ejecución 48236956631). Primera ejecución programada: #pend(body: [Por confirmar]). El respaldo horario, en cambio, no corre: faltan el bucket privado de R2 y sus secretos, y desde el PR \#37 el workflow lo omite con un aviso; hasta cargarlos, producción no tiene copia de la base. Aun funcionando, la purga depende del `schedule` de GitHub Actions: si GitHub atrasa o salta ejecuciones más de unos 30 min seguidos, una oferta puede pasar de las 25 h, y el cron diario de Vercel acota el peor caso a unas 48 h (spec 009, `research.md` D6).
- La política de privacidad no tiene texto definitivo: la página de la PWA muestra «Texto por redactar» (`apps/web/src/paginas/Privacidad.tsx`), y la Ley 21.719 rige desde el 01-12-2026. #pend(body: [Por confirmar (equipo): completar los marcadores del borrador del PR \#25 e integrarlo])
- La validación con usuarios no se ejecutó; no hay resultados de uso que presentar (@validacion). Los datos sintéticos de demostración (`db/seeds/demo.sql`: 3 cuentas, 20 ofertas aprobadas y 3 pendientes) se cargaron el 09-12-2026 en una base local, nunca en Supabase, y no se usaron para medir RNF ni para validar (PR \#31).

== Estructura del documento y localización de los artefactos de diseño <localizacion>

#guia(
  criterio: [C12 · 3 % y condición de aprobación: los siete artefactos del enunciado §4.1 deben «existir y resultar identificables en el informe final» (§7.2). Si falta uno, se reprueba el proyecto.],
  exige: [Un párrafo con la estructura del informe y la tabla de localización de los artefactos. La tabla de correspondencia con ABET está en el Anexo A.],
  fuentes: [Enunciado §4.1. Las referencias de la tabla se actualizan solas; completar la columna de evidencia cuando la sección esté escrita.],
)

El informe sigue los capítulos del enunciado (§6, E4). @problema caracteriza el problema, sus partes interesadas, las soluciones existentes y los factores del entorno. @diseno presenta los requisitos finales y su evolución desde E1, las restricciones, las alternativas y la matriz de decisión, las iteraciones, los intercambios y la arquitectura. @construccion desarrolla las dos aplicaciones de ciencias de la ingeniería, el dimensionamiento y la implementación. @vyv reporta las pruebas, la medición de los RNF, la validación con usuarios y la trazabilidad. @economia trata el presupuesto, el costo de operación, los riesgos y la ética; @operacion, la operación y el traspaso; y @conclusiones evalúa los objetivos de la @tab-objetivos. Los anexos reúnen la correspondencia con ABET (Anexo A), las decisiones de arquitectura, los manuales y la bitácora. La @tab-artefactos indica dónde está cada uno de los siete artefactos de diseño que exige el enunciado (§4.1).

#tabla([Localización de los siete artefactos de diseño exigidos (enunciado §4.1)])[
  #data-table(
    columns: (5%, 22%, 30%, 13%, 30%),
    header: ([\#], [Actividad], [Artefacto exigido], [Sección], [Evidencia concreta]),
    [1], [Identificación de la oportunidad], [Caso del problema, con datos y fuentes, y mapa de las partes interesadas], [@problema-evidencia, @partes-interesadas], [Evidencia EV-1 a EV-5 con su estado (@tab-evidencia); supuestos de magnitud (@tab-supuestos-magnitud); mapa de partes interesadas (@tab-partes)],
    [2], [Formulación de requisitos], [Especificación de requisitos con priorización], [@rf-finales, @rnf-finales], [RF finales con prioridad MoSCoW (@tab-rf); RNF con objetivo y método (@tab-rnf); evolución desde E1 (@tab-evolucion)],
    [3], [Análisis y síntesis], [Modelos y diagramas formales, y memoria de los cálculos o análisis], [@arquitectura, @dimensionamiento, @ciencia-1, @ciencia-2], [Diagramas C4 de contexto y de contenedores, modelo de datos y flujo principal; cadena de dimensionamiento con la ley de Little; Haversine y PostGIS; Argon2id, JWT y ventana deslizante],
    [4], [Generación de múltiples soluciones], [Espacio de soluciones, con alternativas descritas de manera comparable], [@alternativas], [ALT-1 a ALT-4 (construir, construir, integrar, construir), descritas con los mismos atributos (E2, lámina 4; ADR-004)],
    [5], [Evaluación frente a los requisitos], [Matriz de decisión ponderada, con justificación de los pesos], [@matriz], [Seis criterios derivados de requisitos y restricciones, pesos de ADR-002, puntajes confirmados por la prueba de concepto y sensibilidad de ±10 puntos (E2, láminas 5 y 6)],
    [6], [Consideración de riesgos], [Registro de riesgos, actualizado a lo largo del semestre], [@riesgos, Anexo C], [Registro final (@tab-riesgos) y su evolución desde E1 (Anexo C)],
    [7], [Asunción de intercambios], [Al menos tres intercambios: «se sacrificó X para obtener Y, en razón de la restricción Z»], [@intercambios], [T1 a T3 de E2, lámina 11, con lo que se sacrificó, lo que se obtuvo y la restricción (@tab-intercambios)],
  )
] <tab-artefactos>
