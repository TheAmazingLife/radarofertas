#import "../e4.typ": *

= El problema y su contexto <problema>

== Formulación del problema, evidencia y magnitud <problema-evidencia>

#guia(
  criterio: [C1 · 10 % (KPI 1.1). Destacado: «caracteriza el problema con evidencia y magnitud, identifica a los afectados».],
  exige: [Formulación del problema con evidencia y magnitud (enunciado §6, E4); consecuencias de no abordarlo (§4.1, actividad 1).],
  fuentes: [PRD §1.2 a §1.4; SRS §2.3; REF-2 (INE), REF-3 (SERNAC), REF-7 (SUBTEL) en `refs.yml`. *Observaciones abiertas de la corrección de E1* (PRD §16.1, R1-C1): la evidencia es indirecta (EV-3 y EV-4 siguen como hipótesis) y los componentes 1 y 3 describen la ausencia de la solución, no el problema; reformularlos aquí. R1-C2: respaldar la población (~25.000) y las tasas del dimensionamiento o declararlas como supuestos.],
)

=== Enunciado del problema

Las rebajas de góndola de supermercados, farmacias y almacenes (productos por vencer, saldos, liquidaciones de fin de día) duran horas y no se publican en internet. Quien no pasa por el local en ese momento no se entera y paga el precio normal (SRS §2.3; E2, lámina 1).

La causa es una asimetría de información: el comercio presencial gestiona los saldos y los vencimientos cortos con rebajas que anuncia con un cartel en la góndola y que no digitaliza, porque son transitorias y locales (SRS §2.3). Hoy esas rebajas circulan de boca en boca o en grupos de WhatsApp y Facebook, como texto sin coordenadas, sin búsqueda y sin fecha de término (SRS §2.1).

=== Componentes del problema

La corrección de E1 observó que dos de los tres componentes del SRS describían la ausencia de la solución («no existe un repositorio georreferenciado», «falta un mecanismo de caducidad») y no el problema (PRD §16.1, C1). Se reformulan como hechos del entorno, independientes de cualquier solución:

+ *La información no llega a quien está cerca.* La rebaja existe en un lugar y durante unas horas, pero solo la conoce quien pasa frente a la góndola. Una persona a pocas cuadras, que la aprovecharía, no tiene cómo saberlo a tiempo (reformula el componente 1 del SRS §2.3).
+ *Los canales que existen llegan tarde o con ruido.* Los catálogos de los comercios llegan con días de latencia y no reflejan el stock del local; los grupos de mensajería mezclan las rebajas con publicidad y spam (componente 2 del SRS §2.3, sin cambio).
+ *La información que circula queda obsoleta sin que nadie lo note.* Un mensaje sobre una rebaja sigue visible días después de que la rebaja terminó, y quien lo sigue hace un traslado inútil (reformula el componente 3 del SRS §2.3).

#pend(body: [Por confirmar (equipo): validar esta redacción de los componentes, que el PRD §16.1 deja «por confirmar con el equipo».])

=== A quién afecta y consecuencias de no abordarlo

Afecta a familias y estudiantes que destinan una fracción alta de su ingreso a alimentación e higiene: pagan el precio de lista o caminan a buscar rebajas que ya no están (SRS §2.3). La población del piloto se redefinió en E2 como jóvenes de 17 a 30 años del Gran Concepción (PRD §15, C-13). Las partes interesadas se detallan en @partes-interesadas.

Si el problema no se aborda, se mantienen tres efectos (SRS §2.3): pérdida de poder adquisitivo en hogares de ingresos medios y bajos; desperdicio de perecibles que el local no alcanza a vender antes de su vencimiento; y tiempo y traslados perdidos en busca de rebajas que no se pueden verificar.

=== Evidencia

La @tab-evidencia reúne la evidencia del SRS con su estado actual. Tres datos provienen de fuentes públicas; los dos que medirían el problema en Concepción siguen como hipótesis.

#tabla([Evidencia del problema y su estado al cierre del proyecto])[
  #data-table(
    columns: (7%, 45%, 30%, 18%),
    header: ([ID], [Dato], [Fuente], [Estado]),
    [EV-1], [En las capitales regionales, el 21,2 % del gasto mensual del hogar (\$307.947 de \$1.451.782) es alimentos y bebidas no alcohólicas; era 19,2 % en la VIII EPF], [INE, IX Encuesta de Presupuestos Familiares (oct. 2021 – sep. 2022), publicada el 26-10-2023 @ine-epf-2023], [Fuente pública],
    [EV-2], [Una canasta de 37 productos varió \$21.699 según el lugar de compra; brechas por producto de hasta 576 % (limón); el 47 % de 341 precios comparables difirió entre la aplicación del comercio y el local], [SERNAC, 15-09-2021 @sernac-2021. Medido en la Región Metropolitana, no en Concepción], [Fuente pública, con esa limitación],
    [EV-3], [Más del 80 % de los encuestados habría comprado con un descuento de góndola no publicado en la web del local], [Encuesta del equipo, n esperado ≥ 40, planificada para octubre de 2026 (SRS Anexo A.2)], [*Hipótesis.* Sin resultados documentados (P-18)],
    [EV-4], [Al menos el 50 % de 15 locales del centro tendría rebajas de góndola no publicadas, con vigencia menor de 24 h], [Observación directa del equipo, planificada para octubre de 2026 (SRS Anexo A.1)], [*Hipótesis.* Sin resultados documentados (P-18)],
    [EV-5], [27,5 millones de accesos a internet (135 por cada 100 habitantes) y 9.698.786 conexiones 5G a diciembre de 2025], [SUBTEL, Informe del Sector Telecomunicaciones @subtel-2025], [Fuente pública],
  )
] <tab-evidencia>

La corrección de E1 señaló que esta evidencia es indirecta: EV-1 muestra cuánto pesa la alimentación en el presupuesto y EV-2 que el canal digital no refleja el precio de góndola, pero ninguna mide cuántas rebajas quedan sin publicar ni cuánto pierden los consumidores (PRD §16.1, C1). Los instrumentos que lo medirían (EV-3 y EV-4) no tienen resultados en los documentos del proyecto, y la validación del concepto con 5 personas planificada para la semana 10 tampoco (PRD §1.3, §1.4; P-18). No se presentan como evidencia.

#pend(body: [Por confirmar (equipo): si la encuesta (EV-3), la observación de 15 locales (EV-4) y la validación del concepto se ejecutaron. Si existen, adjuntar los resultados en el Anexo D; si no, dejar declarado que no se ejecutaron (P-18).])

=== Magnitud

La magnitud que tiene fuente es la del contexto: la alimentación es la quinta parte del gasto de un hogar de capital regional (EV-1) y el acceso a internet móvil es masivo (EV-5), lo que hace viable una herramienta en el teléfono. La magnitud del problema en sí descansa en supuestos que siguen sin contrastar (PRD §1.4):

- Que las rebajas de góndola no publicadas sean frecuentes en Concepción (EV-3, EV-4). La única cifra sobre dispersión de precios es de la Región Metropolitana (EV-2).
- El ahorro de unos \$9.200 mensuales por hogar, que resulta de suponer que un hogar compra con rebaja el 10 % de su gasto en alimentos (\$307.947, EV-1) con un descuento medio del 30 %: \$307.947 × 0,10 × 0,30 ≈ \$9.200 (SRS §7.4). Ambos porcentajes son supuestos del equipo; el valor es una estimación de orden de magnitud, no un resultado.
- El tamaño del piloto, que se deriva de la cadena de la @tab-supuestos-magnitud.

#tabla([Supuestos de magnitud del piloto (cadena de dimensionamiento)])[
  #data-table(
    columns: (30%, 15%, 55%),
    header: ([Magnitud], [Valor], [Origen y estado]),
    [Población objetivo], [25.000 aprox.], [Supuesto del equipo. El SRS lo definió como estudiantes y transeúntes del centro y del campus, «por verificar con el anuario de matrícula»; E2, como jóvenes de 17 a 30 años del Gran Concepción (SRS §2.3; E2, lámina 3; PRD §15, C-13). Sin fuente: #pend(body: [Por confirmar (fuente de la población)])],
    [Adopción en el piloto], [2 %], [Supuesto, sin referencia: da 500 usuarios activos al mes (SRS §2.3)],
    [Razón de usuarios diarios a mensuales], [0,2], [Supuesto, sin referencia: da 100 usuarios activos al día (SRS §2.3)],
    [Publicaciones por usuario activo al día], [0,5], [Supuesto, sin referencia: da 50 publicaciones al día. Es el más débil de la cadena (SRS §2.3; PRD §1.4)],
  )
] <tab-supuestos-magnitud>

La corrección de E1 pidió respaldar estos cuatro valores con una fuente o con la validación de uso, y recalcular la cadena (PRD §16.1, C2). E2 los mantuvo como supuestos, y la validación de uso no se ejecutó (@validacion), así que siguen sin respaldo. El diseño los usa de forma conservadora: el resto de la cadena (ofertas activas, concurrencia, almacenamiento) se desarrolla en @dimensionamiento, y la conclusión de E2 es que, aun con estos valores, el volumen es bajo y lo que limita son las cuotas de los niveles gratuitos, no la capacidad de cómputo (E2, lámina 3; PRD §2.3).

#pend(body: [Por confirmar (equipo): respaldar la población con el anuario de matrícula de la UdeC o con datos del INE para el Gran Concepción, o dejarla declarada como supuesto (PRD §16.1, C2; P-5).])

== Partes interesadas <partes-interesadas>

#guia(
  criterio: [C1 (KPI 1.1): identificar a los afectados. Es parte del artefacto 1 (@tab-artefactos).],
  exige: [Mapa de las partes interesadas (enunciado §4.1, actividad 1) y perfiles de usuario (§3.2).],
  fuentes: [PRD §2.2 (perfiles); SRS §2.4; PRD §15, C-5 y C-11 (explorador sin cuenta, moderador con rol).],
)

La @tab-partes es el mapa de las partes interesadas. Los cuatro perfiles de usuario directo vienen del SRS §2.4, con los cambios de E2: el explorador ya no necesita cuenta (ADR-003; PRD §15, C-5) y el moderador pasó de confirmar y reportar a aprobar las ofertas antes de que se publiquen (PRD §15, C-8 y C-11). El PRD separa las dos funciones: cualquier usuario con cuenta podrá confirmar y reportar, y solo el rol `moderador` aprueba (PRD §2.2). Las demás partes no usan el sistema, pero el diseño las afecta o depende de ellas.

#tabla([Mapa de las partes interesadas])[
  #data-table(
    columns: (17%, 11%, 37%, 35%),
    header: ([Parte interesada], [Relación], [Interés y contexto], [Cómo influyó en el diseño]),
    [Cazador de ofertas (contribuyente)], [Directa, con cuenta], [Fotografía la rebaja, ajusta el pin y publica mientras compra; alfabetización digital media-baja (SRS §2.4)], [Meta de publicar en 30 s o menos (RNF-U-2); foto comprimida en el teléfono; ubicación desde el GPS del teléfono y no de la foto (PRD §5.1)],
    [Ahorrador pragmático (explorador)], [Directa, sin cuenta], [Abre la aplicación en tránsito, consulta el mapa o la lista por distancia y sigue la ruta al local (SRS §2.4)], [Mapa, lista y ficha sin cuenta (ADR-003); ruta delegada a la aplicación de navegación del teléfono (RF-7)],
    [Validador comunitario], [Directa, con cuenta], [Al visitar el local, confirma que la rebaja sigue o la reporta como falsa o agotada (SRS §2.4)], [Reportes con un voto por cuenta y ocultamiento con 3 reportes (RF-9, RB-2); «agotada» no penaliza a quien publicó (PRD §15, C-9)],
    [Moderador], [Directa, con rol], [Integrantes del equipo por turnos; revisan la cola de pendientes y rechazan fotos con rostros o patentes (PRD §13.3, P-1)], [Aprobación previa (RF-15; PRD §15, C-8). El calendario de turnos sigue pendiente, lo que mantiene alto el riesgo de demora (R-15, @riesgos)],
    [Locatario minorista], [Indirecta], [No usa el sistema; recibe compradores atraídos por la rebaja y vende antes del vencimiento (SRS §2.4, §7.4)], [Sin panel para comerciantes (fuera de alcance, PRD §4.3)],
    [Terceros que aparecen en las fotos], [Indirecta], [Personas o vehículos fotografiados por accidente frente a la góndola (PRD §11)], [Revisión previa de cada foto por el moderador; borrado de la ubicación en el teléfono (RNF-S-4)],
    [Proveedores de infraestructura], [Indirecta], [Vercel, Supabase, Cloudflare y los servidores de teselas de OpenStreetMap tratan datos como encargados o reciben peticiones del navegador (PRD §11)], [Costo US\$ 0 en niveles gratuitos y sus límites (PRD §10.1); fotos en R2 para cuidar la cuota de Supabase],
    [Equipo y comisión evaluadora], [Indirecta], [Seis estudiantes con 10 h semanales cada uno; la comisión evalúa E1 a E5 (SRS §2.6)], [Una sola base de código, sin apps nativas (E2, lámina 1); línea de corte de E3 (PRD §14.2)],
  )
] <tab-partes>

Usuarios para validar: el SRS previó un panel de 5 transeúntes y estudiantes del centro de Concepción que compran presencialmente cada semana, por muestreo de conveniencia (SRS §2.4). Ese panel no se convocó: la validación con usuarios no se ejecutó (@validacion).

== Estado del arte y soluciones existentes <estado-arte>

#guia(
  criterio: [C1 (KPI 1.1). Destacado: «revisa el estado del arte con referencias pertinentes».],
  exige: [Estado del arte (enunciado §6, E4) y por qué las soluciones existentes resultan insuficientes (§4.1, actividad 1).],
  fuentes: [SRS §2.1 y §2.3; E2, espacio de soluciones (ALT-3, integrar o adquirir). Citar cada producto o estudio en `refs.yml`.],
)

Las soluciones existentes cubren partes del problema, pero ninguna reúne las tres condiciones que exige una rebaja de góndola: ubicación del local, publicación en minutos y vencimiento en horas. La @tab-estado-arte las compara.

#tabla([Soluciones existentes y por qué no bastan])[
  #data-table(
    columns: (20%, 35%, 45%),
    header: ([Solución], [Qué ofrece], [Por qué no basta]),
    [Tiendeo], [Catálogos de las cadenas, publicados como PDF quincenales (SRS §2.3)], [Cada quince días y sin stock local: no cubre la rebaja que el local decide ese día],
    [Knasta], [Seguimiento de precios del comercio electrónico (SRS §2.3)], [Solo comercio en línea; no ve el precio de góndola],
    [Aplicaciones y sitios de los propios comercios], [Precios del canal digital de cada cadena], [El SERNAC encontró que el 47 % de 341 precios comparables difería entre la aplicación y el local (EV-2, @sernac-2021): el canal digital no refleja la rebaja presencial],
    [Grupos de WhatsApp y Facebook], [Canal comunitario, gratuito y ya usado (SRS §2.1)], [Texto sin estructura, sin coordenadas ni búsqueda, con spam y sin caducidad: la rebaja vencida sigue visible (SRS §2.3)],
    [Bot de Telegram con mapa uMap (ALT-3 de E2)], [Integrar herramientas existentes: el usuario publica en un chat y el bot lo lleva a un canal y a un mapa (SRS §8.1; E2, lámina 4)], [Exige número de teléfono, lo que choca con la minimización de datos; uMap no tiene una interfaz oficial de escritura; todo depende de las condiciones de terceros. Fue la última de la matriz con 2,75 puntos (E2, láminas 4 y 5; @alternativas)],
  )
] <tab-estado-arte>

La revisión muestra un vacío entre los dos tipos de canal: los canales formales (catálogos y aplicaciones) tienen estructura pero no ven la góndola, y los informales (grupos de mensajería) ven la góndola pero no tienen estructura, ubicación ni vencimiento. RadarOfertas toma del canal informal el aporte de la comunidad y le agrega lo que falta: el pin del local, la moderación previa y la vigencia de 24 h. ALT-3 fue la forma de aprovechar una herramienta existente en vez de construir; las razones de su descarte se desarrollan en @alternativas y @matriz.

#pend(body: [Por confirmar (equipo): agregar a `refs.yml` las referencias de Tiendeo y Knasta (sitio y fecha de consulta) y, si se encuentra, un estudio sobre plataformas colaborativas de precios o de reducción de desperdicio de alimentos. El SRS los menciona sin referencia.])

== Factores del entorno y su efecto en el diseño <factores>

#guia(
  criterio: [C1 (KPI 2.3, 4.1). Destacado: pronunciarse sobre cada factor «mostrando cómo influyeron en el diseño». Si un factor no aplica, decirlo y explicar por qué. Corresponde al Student Outcome 2 de ABET (Anexo A).],
  exige: [Implicancias de salud, seguridad, sociales, culturales, ambientales y económicas consideradas (enunciado §6, E4).],
  fuentes: [SRS §7 (§7.1 a §7.4); PRD §11 (privacidad), §15, C-8 (aprobación previa por fotos de terceros). La ética de la solución construida va en @etica; aquí, el efecto de cada factor sobre el diseño.],
)

Todos los factores aplican al dominio, aunque con distinto peso: el más determinante fue la seguridad de los datos personales, que agregó la aprobación previa (PRD §15, C-8), y el económico, que fijó el costo de operación en US\$ 0. La @tab-factores muestra cada factor con la decisión que provocó; la ética de la solución construida se trata en @etica.

#tabla([Factores del entorno y decisión de diseño que provocó cada uno])[
  #data-table(
    columns: (14%, 37%, 37%, 12%),
    header: ([Factor (ABET SO2)], [Consideración en RadarOfertas], [Decisión de diseño que provocó], [Sección]),
    [Salud pública], [Se podrían difundir rebajas de medicamentos con receta, o rebajas que provoquen aglomeraciones en locales pequeños (SRS §7.1)], [No se publican medicamentos con receta, solo farmacia de mostrador e higiene (RB-10); como el catálogo de categorías no lo distingue, lo aplica el moderador (PRD §13.3, P-25). Las aglomeraciones y los quiebres de stock se cubren con el reporte y el ocultamiento (RF-9, especificación 008), construidos en `main` (PR \#26) y desplegados el 09-12-2026 con el release \#35 (@alcance)], [@rf-finales],
    [Seguridad], [Datos personales de quien publica; ubicación de quien consulta; rostros y patentes de terceros en las fotos; vigencia de la Ley 21.719 desde el 01-12-2026 @ley-21719 (PRD §11)], [Cuenta con solo correo y hash Argon2id (RNF-S-1; PRD §13.3); la posición de quien consulta viaja en el cuerpo de la solicitud y no se guarda (PRD §13.3, P-37); la foto se limpia de metadatos en el teléfono (RNF-S-4); aprobación previa de cada oferta (RF-15; PRD §15, C-8)], [@etica],
    [Bienestar], [Quien camina a un local puede encontrar la rebaja agotada (SRS §7.1)], [La ficha muestra hace cuánto se publicó, cuánto le queda y el aviso «La disponibilidad no está garantizada» (RF-7; spec 007, quickstart); la oferta vence a las 24 h (RB-1)], [@rf-finales],
    [Global], [Los proveedores guardan los datos fuera de Chile; las teselas de OpenStreetMap tienen licencia ODbL y política de uso @osm-odbl @osm-tiles (PRD §11)], [Supabase en la región de São Paulo, con la cobertura del contrato de encargo por confirmar (PRD §13.3, P-8); la PWA muestra la atribución de OpenStreetMap y cambia a las teselas de CARTO tras tres errores seguidos (R-6; spec 005, `apps/web/src/mapa/proveedorTeselas.ts`); Docker Compose para migrar de proveedor (R-10)], [@licencias],
    [Cultural], [El vocabulario de compra es local: «oferta», «góndola», «liquidación» (SRS §7.2)], [Interfaz y mensajes de error en español de Chile (RNF-U-3; PRD §13.3, D11 de la 003); categorías con nombres de uso común (PRD §13.3, P-25)], [@rnf-finales],
    [Social], [Quedan fuera quienes no tienen teléfono inteligente o plan de datos; las ofertas se concentrarían en el centro y no en los barrios periféricos (SRS §7.2); registrarse espanta a usuarios (R-9)], [Aplicación web sin instalación (E2, lámina 1); mapa sin cuenta (ADR-003); foto de 500 KB o menos para planes móviles (ADR-005); controles de 48 px o más (RNF-U-3). El sesgo hacia el centro no tiene mitigación en el diseño y queda como riesgo residual], [@etica],
    [Ambiental], [La acumulación de fotos y datos que ya no sirven; el desperdicio de perecibles no vendidos (SRS §7.3)], [Foto comprimida en el teléfono (RF-1); purga de ofertas y fotos a más tardar 25 h después de su creación (RF-10, especificación 009), construida en `main` (PR \#28) y en producción desde el release \#35 del 09-12-2026 (@alcance). La reducción del desperdicio es una hipótesis, no un efecto medido], [@rf-finales],
    [Económico], [El ahorro para los hogares es una estimación no validada (\$9.200 al mes, SRS §7.4); el proyecto no tiene presupuesto de operación (SRS §2.6)], [Solo niveles gratuitos, con objetivo US\$ 0 al mes; el costo se puntúa con 25 % en la matriz en vez de excluir alternativas (ADR-002; PRD §15, C-4)], [@matriz, @costo-operacion],
  )
] <tab-factores>
