# PRD · RadarOfertas

| Campo | Valor |
|---|---|
| Versión | 0.6 (09-12-2026: rediseño de la PWA integrado a `main` con el PR #42 (ADR-010, en "Propuesta"): RF-6 y RF-12 en el cliente, pantallas `/cuenta` y `/mis-publicaciones`, "Sigue disponible" rediseñado e identidad visual nueva; C-23; todo publicado con el segundo release, PR #45). La 0.5 (09-12-2026: RF-8 construido en la 010, baja voluntaria de cuenta en la 011 y API de "Mis publicaciones" en la 012, integradas a `main`; P-33 reabierta; preguntas P-44 a P-46; C-20 a C-22; primer release a producción, PR #35). La 0.4 (09-12-2026) registró la 008 y la 009 y los 12 RF Must construidos. La 0.3 (07-12-2026) fijó el alcance final, el backlog, la ventana de RF-11 y las decisiones de control comunitario y retención |
| Fecha | 12-11-2026, actualizado el 09-12-2026 |
| Estado | Diseño cerrado (E1 y E2 entregadas); los 12 RF Must construidos, integrados a `main` y publicados en producción con el primer release (PR #35, 09-12-2026), con las validaciones pendientes. El respaldo horario corre en producción desde el 10-12-2026 (§14.4), con la validación de una copia real pendiente. Los tres Should (RF-6, RF-8 y RF-12) están en producción desde el segundo release (PR #45, 09-12-2026), RF-6 y RF-12 con el rediseño de ADR-010 (PR #42); falta su recorrido con sesión en un navegador y en teléfonos. El alcance final y el backlog están en §14.4 |
| Equipo | Daniel Soto · Cristóbal Figueroa · Alan Ibacache · Alonso Bustos · Martín Figueroa · Joaquín San Martín |

Este documento reúne todo lo que el equipo sabe del producto, para iterarlo y sacar de él las tarjetas del backlog y el roadmap. Es la fuente de verdad del producto; la del diseño es `docs/e2/`.

## 0. Cómo leer este documento

### Fuentes y abreviaturas

| Abreviatura | Documento |
|---|---|
| **SRS** | `docs/e1/RadarOfertas-Especificacion-de-requisitos.pdf`, versión 1.0.0 (E1, octubre de 2026) |
| **E2** | `docs/e2/RadarOfertas_E2_Revision_de_Diseno.pdf`. Se cita por el número impreso en la lámina ("E2 L7") |
| **Guía E2** | `docs/e2/Guía E2 RadarOfertas.html`, guía de estudio de E2 (criterios C1 a C7, puntos abiertos, preguntas) |
| **Guion E2** | `docs/e2/Guion E2 RadarOfertas.html` |
| **Enunciado** | `docs/curso/Enunciado_Proyecto_Semestral.pdf` |
| **Rúbricas** | `docs/curso/Rubricas_Proyecto_Semestral.pdf` |
| **ADR-00x** | Decisiones de arquitectura, en `docs/adr/` (índice en `docs/adr/README.md`). ADR-001 a ADR-005 son de E2; desde ADR-006, del desarrollo |

Cuando E2 contradice al SRS, manda E2. Las decisiones posteriores a E1 que el SRS todavía no refleja están en el [registro de cambios](#15-registro-de-cambios-respecto-del-srs-de-e1).

### Marcas

- **Hipótesis**: supuesto del equipo que no se ha contrastado con datos.
- **Por confirmar**: dato o decisión que no está en los documentos, o en que los documentos se contradicen. Cada uno remite a una pregunta abierta `P-n` de la [sección 13](#13-supuestos-y-preguntas-abiertas).
- **Propuesta**: valor sugerido en la Guía E2 que el equipo no ha adoptado formalmente.

---

## 1. Resumen y problema

### 1.1 Resumen

RadarOfertas es una aplicación web progresiva (PWA), pensada para el celular y sin instalación desde tiendas, donde la comunidad publica y encuentra rebajas presenciales de corta duración en el Gran Concepción. Quien ve una rebaja la fotografía, confirma la ubicación del local en el mapa, elige la categoría y la publica en menos de 30 s. Un moderador la aprueba y desde ese momento aparece en un mapa y en una lista ordenada por cercanía, con un botón para abrir la ruta al local. Cada oferta vence a las 24 h; la comunidad puede confirmar que sigue vigente o reportarla. (SRS, Resumen ejecutivo; E2 L2 y L11)

### 1.2 Problema

Las rebajas de góndola de supermercados, farmacias y almacenes (productos por vencer, saldos, liquidaciones de fin de día) duran horas y no se publican en internet. Quien no pasa por el local en ese momento no se entera y paga el precio normal. (SRS §2.3; E2 L1)

- **Causa**: asimetría informativa. El comercio presencial gestiona saldos y vencimientos cortos con rebajas de góndola que no se digitalizan por su carácter transitorio y local. (SRS §2.3)
- **Componentes**: (1) no existe un repositorio público georreferenciado de promociones físicas instantáneas; (2) las herramientas actuales tienen alta fricción (publicidad invasiva, días de latencia); (3) nada limpia automáticamente la información obsoleta. (SRS §2.3)
- **A quién afecta**: familias y estudiantes que destinan una fracción alta de su ingreso a alimentación e higiene. (SRS §2.3)
- **Consecuencias de no resolverlo**: pérdida de poder adquisitivo en hogares de ingresos medios y bajos; desperdicio de perecibles no vendidos; tiempo y traslados perdidos. (SRS §2.3)
- **Cómo se hace hoy**: de boca en boca o en grupos de WhatsApp y Facebook, sin coordenadas, búsqueda ni vencimiento. (SRS §2.1)

**Soluciones existentes y por qué no bastan** (SRS §2.3): Tiendeo publica catálogos quincenales en PDF sin stock local; Knasta cubre solo comercio electrónico; los grupos de Facebook y WhatsApp tienen texto sin estructura, sin geolocalización, con spam y sin caducidad.

### 1.3 Evidencia

| ID | Dato | Fuente | Estado |
|---|---|---|---|
| EV-1 | En las capitales regionales, el 21,2 % del gasto mensual del hogar ($307.947 de $1.451.782) es alimentos y bebidas no alcohólicas (19,2 % en la VIII EPF) | INE, IX EPF (oct. 2021 – sep. 2022), publicado 26-10-2023 (SRS REF-2) | Fuente pública |
| EV-2 | Una canasta de 37 productos varió $21.699 según el lugar de compra; brechas por producto de hasta 576 % (limón); el 47 % de 341 precios comparables difirió entre la aplicación y el local | SERNAC, 15-09-2021 (SRS REF-3). **Medido en la Región Metropolitana**, no en Concepción | Fuente pública |
| EV-3 | Más del 80 % de los encuestados habría comprado con descuento de góndola no publicado en la web del local | Encuesta del equipo, n esperado ≥ 40, planificada para octubre de 2026 (SRS Anexo A.2) | **Hipótesis.** Resultado no documentado (P-18) |
| EV-4 | Al menos el 50 % de 15 locales del centro tendría rebajas de góndola no publicadas, con vigencia < 24 h | Observación directa del equipo, octubre de 2026 (SRS Anexo A.1) | **Hipótesis.** Resultado no documentado (P-18) |
| EV-5 | 27,5 millones de accesos a internet (135 por cada 100 habitantes) y 9.698.786 conexiones 5G a dic. 2025 | SUBTEL (SRS REF-7) | Fuente pública |

### 1.4 Lo que sigue siendo hipótesis

- Que las rebajas de góndola no publicadas sean frecuentes en Concepción (EV-3, EV-4). La única cifra sobre precios es de la Región Metropolitana. (SRS §2.3; Guía E2, pregunta 5)
- Que 30 s sea el tiempo que un contribuyente acepta detenerse frente a la góndola. (SRS RNF-U-2)
- Toda la cadena de dimensionamiento: población de ~25.000, 2 % de adopción, DAU/MAU = 0,2 y que la mitad de los DAU publique. El último es el supuesto más débil. (SRS §2.3; Guía E2 C2)
- El ahorro estimado de ~$9.200 mensuales por hogar (10 % del gasto en alimentos comprado con rebaja × 30 % de descuento medio). Ambos porcentajes son supuestos. (SRS §7.4)
- La validación del concepto con 5 personas estaba planificada para la semana 10 (SRS §2.4, Anexo B.1). Sus resultados no están en los documentos (P-18).

---

## 2. Usuarios y perfiles

### 2.1 Escenario

| Componente | Descripción | Fuente |
|---|---|---|
| Dominio | Comercio minorista presencial (supermercados, farmacias, minimarkets, almacenes) y compra peatonal cotidiana | SRS §2.3 |
| Comunidad usuaria | Consumidores del cuadrante céntrico de Concepción y campus universitarios (UdeC, USS); E2 la define como jóvenes de 17 a 30 años del Gran Concepción. **Por confirmar** cuál rige (P-5) | SRS §2.3; Guía E2 C1 |
| Condiciones de operación | Celulares con 4G/5G o Wi-Fi pública; uso en la vía pública o dentro del local, con luz y cobertura variables | SRS §2.3 |
| Recursos | Infraestructura en niveles gratuitos (US$ 0). Después del semestre: mantenedor voluntario con ~2 h/semana (supuesto) | SRS §2.3, §7.3 |
| Plataformas | Cualquier navegador móvil moderno (Safari iOS, Chrome Android, Firefox Mobile), sin APK ni IPA | SRS §2.5 |

### 2.2 Perfiles

| Perfil | Rol en el sistema | Tipo | Tareas y contexto | ¿Necesita cuenta? | Alfabetización digital |
|---|---|---|---|---|---|
| Cazador de ofertas | Usuario Contribuyente | Directo | Inicia sesión, fotografía la góndola, ajusta el pin y categoriza en < 30 s mientras compra | Sí | Media-baja |
| Ahorrador pragmático | Usuario Explorador | Directo | Abre la PWA en tránsito, consulta mapa o lista por distancia, evalúa la vigencia y sigue la ruta al local | **No** desde ADR-003 (en E1 era "registrado / lector") | Media-baja |
| Validador comunitario | Usuario registrado | Directo | Al visitar el local presiona "Sigue disponible" o reporta ofertas falsas o agotadas | Sí | Media-baja |
| Moderador | Usuario con rol `moderador` | Directo | Revisa la cola de ofertas pendientes por antigüedad y las aprueba o rechaza; rechaza fotos con rostros o patentes | Sí, con rol | **Por confirmar** quiénes son (P-1) |
| Locatario minorista | Persona afectada | Indirecto | No usa el sistema; recibe el flujo de compradores atraídos por las ofertas | — | Variable |

Fuentes: SRS §2.4; Guía E2 C2 y C5; E2 L2 y L8.

En E1 el "Moderador Comunitario Pasivo" solo confirmaba y reportaba. E2 agrega la aprobación previa y la asigna a un USUARIO con rol, "del equipo o de la comunidad" (Guía E2 C2). Este PRD separa las dos funciones: cualquier usuario registrado confirma y reporta; solo el rol `moderador` aprueba. Si el moderador es el equipo, la Guía E2 sugiere llamarlo "Moderador" y no "Moderador Comunitario" (P-1).

**Usuarios para validar**: panel de 5 transeúntes y estudiantes del centro de Concepción que compran presencialmente cada semana, por muestreo de conveniencia. (SRS §2.4)

### 2.3 Volúmenes del piloto

Cadena de supuestos explícitos; si la validación refuta uno, se recalcula la cadena. (SRS §2.3; E2 L3; Guía E2 C2)

| Magnitud | Valor | Origen |
|---|---|---|
| Población objetivo | ~25.000 | **Hipótesis**. SRS: estudiantes y transeúntes del centro y del campus, "por verificar con el anuario de matrícula". E2: jóvenes de 17 a 30 años (P-5) |
| MAU | 500 | 2 % de adopción (**hipótesis**) |
| DAU | 100 | DAU/MAU = 0,2 (**hipótesis**) |
| Publicaciones por día | 50 | La mitad de los DAU publica (**hipótesis**, el supuesto más débil) |
| Ofertas activas | ~50 (pico 150) | Ley de Little, L = 50/día × 1 día. El pico 3× es supuesto de diseño |
| Consultas geográficas por día | ~1.500 | 100 DAU × 3 sesiones × 5 consultas |
| Consultas en hora punta | ~300/h ≈ 5/min | 20 % del tráfico diario entre 13 y 14 h |
| Usuarios concurrentes | 5 → diseño 10, estrés 50 | Little: 60 sesiones/h × 5 min |
| Fotos | 25 MB/día; 75 MB vivos en el pico | 50 × 500 KB; 150 × 500 KB, en R2 |
| Base de datos | < 1 MB en el pico | 150 ofertas × ~1 KB + votos + usuarios |
| Reportes vivos | máx. 450 | 150 × 3 |
| Confirmaciones vivas | máx. 600 | Sin origen declarado; la Guía E2 sugiere "4 promedio × 150 ofertas" (P-11) |
| Egress de la BD | 0,64 GB/mes (13 % de 5 GB) | **Medido** en la PoC. Carga de la medición **por confirmar** (P-6) |

Consecuencia (E2 L3): el throughput es trivial (~5 consultas/min). Lo que limitaba eran las cuotas gratuitas. Por cómputo se dejó Neon (111 frente a 100 CU-h, ADR-001); en Supabase la cuota crítica es el egress.

---

## 3. Objetivos y métricas de éxito

### 3.1 Objetivos (SRS §1.2, actualizados)

1. PWA móvil donde un usuario autenticado publique una oferta física con foto y ubicación en menos de 30 s.
2. Mapa con agrupación de marcadores y lista ordenada por distancia (Haversine / PostGIS), visibles sin cuenta (ADR-003).
3. Ciclo de vida de 24 h por oferta con purga automática.
4. Moderación en dos capas: aprobación previa por un moderador y ocultamiento por 3 reportes independientes.
5. Autenticación con minimización de datos según la Ley 21.719.

### 3.2 Métricas de éxito

| Métrica | Meta | Cómo se mide | Fuente |
|---|---|---|---|
| Tiempo para publicar (T1) | Mediana ≤ 30 s | Validación de uso cronometrada, 3–5 personas | SRS RNF-U-2, Anexo B.2 |
| Tarea principal sin ayuda | ≥ 80 % de los participantes | Validación de uso | SRS RNF-U-2; Enunciado §5.2 |
| Satisfacción (SUS) | Promedio ≥ 75 | Cuestionario SUS al final de la validación | SRS RNF-U-4 |
| Latencia de consulta del mapa | p95 ≤ 400 ms, radio 5 km, 10 usuarios concurrentes | k6: 10 VU por 10 min; estrés con 50 VU; 150 ofertas sintéticas (TC-13) | SRS RNF-R-1 |
| Primera respuesta en frío | ≤ 3 s (PoC: p95 2,36 s) | 20 primeras solicitudes tras 30 min sin tráfico | SRS RNF-R-4; E2 L7 |
| Visible tras aprobación | ≤ 5 s desde la aprobación | Método **por definir** (P-23) | SRS RF-3; Guía E2 C1 y C5 |
| Descubrimiento | Usuario a 1 km ve la oferta en mapa y lista en < 2 s | Prueba de aceptación 2 | SRS §10 |
| Purga | 100 % de lo vencido invisible a las 24 h y borrado en ≤ 25 h | TC-05 | SRS RF-10, §2.6 |
| Costo de operación | US$ 0/mes | Paneles de facturación de los proveedores | SRS §2.6; ADR-002 |
| Disponibilidad | ≥ 99 % entre 08:00 y 22:00 | UptimeRobot cada 5 min contra `/health` | SRS RNF-D-1 |
| Espera de aprobación | Mediana ≤ 15 min (disparador de R-15) | Por definir | E2 L12. **Propuesta** |

Los criterios del curso para E3 y E4 piden medir cada RNF con objetivo, método y valor obtenido (Rúbricas R3-C4, R4-C7).

---

## 4. Alcance del MVP

### 4.1 Definición

PWA desplegada públicamente con todos los RF Must que, a la semana 13, permita a usuarios registrados fotografiar un cartel de oferta en el centro de Concepción, ubicarlo y publicarlo en ≤ 30 s; que la oferta, una vez aprobada, aparezca en el mapa y la lista de otro teléfono en ≤ 5 s; que se oculte con 3 reportes; y que desaparezca a las 24 h. (SRS §9.1, actualizado con la aprobación previa de E2)

El SRS declara este conjunto "congelado después de E1" (SRS §9.1). La aprobación previa (RF-15) se agregó después; ver el [registro de cambios](#15-registro-de-cambios-respecto-del-srs-de-e1).

### 4.2 Dentro del MVP (Must)

| ID | Requisito |
|---|---|
| RF-1 | Captura y compresión de la foto en el cliente |
| RF-2 | Geolocalización y ajuste manual del pin |
| RF-3 | Publicación estructurada |
| RF-4 | Mapa con agrupación de marcadores |
| RF-5 | Lista ordenada por cercanía |
| RF-7 | Ficha de detalle y ruta al local |
| RF-9 | Reporte y ocultamiento. Construido en la 008 (PR #26) |
| RF-10 | Caducidad automática (24 h) y purga. Construido en la 009 (PR #28) |
| RF-11 | Límite de publicaciones por cuenta. Construido en la 008 (PR #26) |
| RF-13 | Advertencias y suspensión. Construido en la 008 (PR #26) |
| RF-14 | Registro e inicio de sesión |
| RF-15 | Aprobación previa por moderador (nuevo en E2; ID provisional) |

Además, aunque no son RF, el MVP necesita el `pg_dump` horario a R2 (RNF-D-2) y la purga cada 30 min desde GitHub Actions, que E2 L10 y L13 asignan al sprint 1. Los dos quedaron construidos en la 009 (PR #28, 09-12-2026). Desde el release #35, la purga corre en producción, y desde el 10-12-2026 también el respaldo, con el bucket privado de R2 y sus secretos cargados (009 quickstart §6).

Al 09-12-2026 los 12 RF de esta tabla están construidos, integrados a `main` y publicados en producción con el primer release (PR #35; `specs/006-despliegue-ci/quickstart.md`, registro). Falta validarlos; el detalle está en el §14.4.

### 4.3 Fuera del MVP

| Prioridad | Contenido | Cuándo |
|---|---|---|
| **Should** | RF-6 filtros por categoría y radio · RF-8 confirmación "Sigue disponible" · RF-12 búsqueda por texto | Sprint 3, después de E3 (SRS Anexo D). RF-8 quedó construido e integrado a `main` el 09-12-2026 (010, PR #38). RF-6 y RF-12 quedaron construidos en el cliente con el rediseño de ADR-010, integrado a `main` el 09-12-2026 (PR #42, merge `4409c82`; ADR-010 sigue en "Propuesta"). Los tres están en producción desde el segundo release (PR #45, 09-12-2026) |
| **Could** | Mapa sin conexión (caché de teselas) · modo oscuro · búsqueda por dirección · distinción visual de ofertas muy confirmadas · dominio propio | Solo si hay holgura entre las semanas 14 y 16 (SRS §9.1) |
| **Won't** | Bloqueo por huella de dispositivo · pagos · reserva de stock · notificaciones push por proximidad · apps nativas en tiendas · panel para comerciantes · comparación de precios de comercio electrónico · histórico indefinido de precios · federación de identidad multiproveedor | Fuera del proyecto (SRS §1.2, §9.1) |

RF-8 es Should, pero el MER de E2 ya modela la relación `confirma` (Guía E2 C2). Crear la tabla en el MVP no obliga a construir la interfaz. La 010 la usó tal como estaba en la migración `0001`, sin migración nueva (010 research D1).

Fuera de los RF, el 09-12-2026 se integraron a `main` dos funciones de la cuenta que el alcance de §4.2 no tenía:

- **Baja voluntaria de cuenta** (011, PR #39): la promete el SRS §5.3 y este PRD la repite en el §8.4 y el §11. La API está construida (`DELETE /auth/cuenta`); la pantalla de perfil (`/cuenta`, con "Eliminar mi cuenta") llegó a `main` con el rediseño (ADR-010, PR #42). En producción desde el segundo release (PR #45, 09-12-2026). Ver C-21.
- **Mis publicaciones** (012, PR #40): quien publica ve el estado de sus ofertas de las últimas 25 h. Reabre P-33 en lo de la vista propia (§13.5). La API está construida (`GET /cuenta/ofertas`); la pantalla `/mis-publicaciones` (pestañas Pendientes, En el mapa y No visibles) llegó a `main` con el rediseño (ADR-010, PR #42). En producción desde el segundo release (PR #45, 09-12-2026). Ver C-22.

Las tres (RF-8, la baja y Mis publicaciones) se publicaron en producción con el segundo release (PR #45, 09-12-2026); ninguna se ha recorrido con sesión en un navegador ni en teléfonos (006 quickstart, registro).

---

## 5. Requisitos funcionales

Detalle completo de flujos en SRS §3.2. Aquí van el enunciado vigente, los criterios de aceptación y los cambios.

| ID | Título | Prioridad | Actores | Criterio de aceptación vigente | Cambio desde E1 |
|---|---|---|---|---|---|
| RF-1 | Captura y compresión | M | Contribuyente | Dada una foto de 4,5 MB, cuando el usuario la carga, se procesa en el cliente: lado mayor ≤ 1280 px, WebP en Android o JPEG en iPhone, **≤ 500 KB**, sin etiquetas EXIF de GPS | Era WebP < 250 KB y máx. 1280×720 (ADR-005) |
| RF-2 | Geolocalización y ajuste manual | M | Contribuyente | Con GPS activo, en ≤ 5 s el pin queda en la posición del dispositivo y se muestra el radio de precisión; si es peor que 50 m, se pide ajustar el pin | — |
| RF-3 | Publicación estructurada | M | Contribuyente | Dados foto y pin válidos y sesión activa, al publicar la API responde 201, la oferta queda **`pendiente`**, y una vez aprobada aparece en el mapa de otro cliente en **≤ 5 s desde la aprobación**. `expires_at` = `created_at` + 24 h (§13.3, P-2) | La oferta ya no queda activa al publicar (aprobación previa) |
| RF-4 | Mapa con agrupación | M | Explorador (sin cuenta) | Dadas 8 ofertas aprobadas a < 50 m entre sí, en zoom 14 se ve un clúster con el número 8; al tocarlo se ven los 8 pines | Sin cuenta (ADR-003); solo ofertas `aprobada` |
| RF-5 | Lista por cercanía | M | Explorador (sin cuenta) | Dadas ofertas a 300 m, 1,2 km y 4,8 km, la lista aparece en ese orden y la distancia difiere ≤ 0,5 % de la geodésica de referencia | Sin cuenta (ADR-003) |
| RF-6 | Filtros | S | Explorador | Con radio de 1 km se excluyen todas las ofertas más lejanas. Radios: 1, 3, 5, 10 km; también por categoría | Construido en el cliente con el rediseño (ADR-010, PR #42): el radio va en la consulta a la API y la categoría se filtra en el cliente sobre lo que devuelve. En producción desde el segundo release (PR #45, 09-12-2026) |
| RF-7 | Ficha y ruta | M | Explorador, validador | Oferta publicada hace 3 h: la ficha muestra "hace 3 h" y "quedan 21 h"; "Ir al local" abre la app de navegación con las coordenadas | Sin cuenta para ver; "quedan 21 h" depende de P-2 |
| RF-8 | Confirmación "Sigue disponible" | S | Validador (con cuenta) | El contador sube en 1; un segundo voto de la misma cuenta se rechaza | Construido en la 010 (PR #38, 09-12-2026): `POST` y `GET /ofertas/{id}/confirmaciones` y el botón "Sigue disponible" en la ficha. Supuestos de plan: el voto repetido recibe 409, quien publicó no confirma su oferta (403) y una cuenta suspendida sí confirma (§13.5; 010 research D3 y D4). Falta el recorrido en navegador (010, T008) |
| RF-9 | Reporte y ocultamiento | M | Validador (con cuenta) | Con 2 reportes, un tercer usuario distinto reporta y la oferta deja de aparecer en cualquier consulta. Motivos: agotada, precio falso, spam, contenido inapropiado | Estado resultante `oculta` (§13.5). Construido en la 008 (PR #26) |
| RF-10 | Caducidad y purga | M | Sistema | Una oferta con 24 h y 1 s no aparece en ninguna respuesta; 1 h después su foto y sus registros ya no existen | Pendientes y rechazadas se purgan a las 24 h con su foto (§13.5). Construido en la 009 (PR #28). El "1 h después" se cumple mientras el `schedule` de GitHub no se atrase más de unos 30 min (009 research D6) |
| RF-11 | Límite por cuenta | M | Contribuyente, sistema | Con 3 publicaciones en los últimos 10 min, la cuarta recibe HTTP 429 con el tiempo restante; pasada la ventana desde la primera, se acepta. Cuenta suspendida: HTTP 403 | Ventana unificada a 10 min el 07-12-2026 (§13.4). Construido en la 008 (PR #26) |
| RF-12 | Búsqueda por texto | S | Explorador | Buscando "leche" solo se listan las ofertas con "leche" en la descripción, ordenadas por distancia; combinable con RF-6 | Construido en el cliente con el rediseño (ADR-010, PR #42): filtra sobre las ofertas que ya llegaron dentro del radio. En producción desde el segundo release (PR #45, 09-12-2026) |
| RF-13 | Advertencias y suspensión | M | Sistema | Con 2 publicaciones ocultadas por reportes en las últimas 24 h, al ocultarse una tercera se suspende la capacidad de publicar por 7 días. Los reportes "agotada" no suman advertencia (RB-7) | RB-7 cambió; ventana y duración fijadas el 07-12-2026 (§13.5). Construido en la 008 (PR #26) |
| RF-14 | Registro e inicio de sesión | M | Todos los que publican, votan o reportan | Con correo y contraseña válidos se crea la cuenta y se abre una sesión autenticada | La baja voluntaria (SRS §5.3) se construyó en la 011 (PR #39, 09-12-2026): `DELETE /auth/cuenta` con la contraseña; su pantalla, `/cuenta`, llegó con el rediseño (ADR-010, PR #42). Las dos están en producción desde el segundo release (PR #45, 09-12-2026). Verificación de correo y recuperación de contraseña siguen abiertas (P-31) |
| RF-15 | Aprobación previa (ID provisional) | M | Moderador | La oferta nace `pendiente`. El moderador ve la cola ordenada por antigüedad y aprueba (`aprobada`) o rechaza (`rechazada`); se registra quién y cuándo (`revisado_at`). El mapa y la lista solo devuelven `aprobada` | Nuevo en E2 (E2 L2, L11; Guía E2 C5) |

### 5.1 Flujos alternos y excepciones que hay que construir

Tomados de SRS §3.2 salvo indicación.

- **RF-1**: elegir foto desde la galería (FA-1). Archivo corrupto o formato no admitido, por ejemplo HEIC sin decodificador: avisar y pedir otra captura (EX-1). Si falla la cámara en Safari iOS, caer al selector de galería (R-7).
- **RF-2**: permiso de ubicación denegado: centrar el mapa en la Plaza de la Independencia y exigir pin manual (EX-1). En Android el navegador recibe la foto ya sin GPS, así que la ubicación de la oferta sale del GPS del teléfono y no de la foto (Guía E2 C4, hallazgo de la PoC).
- **RF-3**: campo obligatorio faltante (EX-1); coordenadas fuera del Gran Concepción → HTTP 422 (EX-2, polígono **por definir**, P-24); sin conexión → el borrador queda en el dispositivo y se ofrece reintentar (EX-3); cuota excedida → RF-11 (EX-4). Descripción o precio de 1 a 140 caracteres; una de 7 categorías.
- **RF-4**: al mover el mapa fuera del radio cargado, consultar la nueva zona (FA-1); sin ofertas → "No hay ofertas cerca" con invitación a publicar (EX-1); falla de teselas → proveedor alternativo CARTO (EX-2, R-6).
- **RF-5**: sin GPS, distancias desde el centro predefinido, indicándolo (FA-1).
- **RF-7**: la oferta venció o se ocultó con la ficha abierta → "Esta oferta ya no está disponible" (EX-1); sin app de navegación → Google Maps en el navegador (EX-2). Mostrar "La disponibilidad no está garantizada" (SRS §7.1).
- **RF-9**: reporte por contenido inapropiado o ilegal → oculta de inmediato; la suspensión no es automática: la decide un moderador, que puede suspender 7 días o restaurar la oferta (FA-1, RB-5, §13.5 P-34; 008 research D5). Reporte duplicado de la misma cuenta → rechazado (EX-1). Una cuenta no reporta su propia oferta (403; 008 research D4). Dos reportes simultáneos no deben perder la cuenta: `UPDATE … SET n = n + 1 … RETURNING n` (Guía E2 C2).
- **RF-10**: si falla el borrado de una foto, reintentar en la siguiente ejecución; tras 3 fallos, alerta. La oferta ya es invisible por el filtro de `expires_at` (EX-1). La 009 avisa si una oferta sigue en la base 40 min después de vencer, lo que puede ocurrir ya en el segundo fallo: es más estricto que lo pedido (009 research D8).
- **RF-15**: rechazar fotos con rostros o patentes antes de publicarlas (Guía E2 pregunta 7, R-4). Qué ve el contribuyente mientras espera: "Tu oferta está en revisión" (Guía E2 C5, secuencia).

---

## 6. Requisitos no funcionales

Fuente: SRS §4, salvo cambios marcados.

### 6.1 Rendimiento y capacidad

| ID | Objetivo | Verificación | Cambio desde E1 |
|---|---|---|---|
| RNF-R-1 | p95 ≤ 400 ms en consultas de radio 5 km con 10 usuarios concurrentes (servidor activo) | k6, 10 VU por 10 min y estrés con 50 VU, sobre 150 ofertas sintéticas (TC-13) | — |
| RNF-R-2 | Foto transferida **≤ 500 KB** | Auditoría de red en DevTools sobre 30 cargas | Era ≤ 250 KB (ADR-005). PoC: JPEG de 298–354 KB en iPhone (E2 L7) |
| RNF-R-3 | BD ≤ 100 MB | `pg_database_size()` diario | Límite del proveedor pasa de 1 GB (Neon) a 500 MB (Supabase Free) |
| RNF-R-4 | Primera respuesta tras inactividad ≤ 3 s | 20 primeras solicitudes tras 30 min sin tráfico | Justificación: Supabase no escala a cero; el arranque en frío es de Vercel. PoC: p95 2,36 s, p50 1,83 s, n = 10 (E2 L7) |

### 6.2 Disponibilidad y continuidad

| ID | Objetivo | Verificación | Cambio desde E1 |
|---|---|---|---|
| RNF-D-1 | ≥ 99 % entre 08:00 y 22:00 (~4,2 h de caída al mes) | UptimeRobot cada 5 min contra `/health`, que no consulta la BD | — |
| RNF-D-2 | RPO ≤ 60 min · RTO ≤ 30 min | Job construido en la 009 (PR #28): `pg_dump` horario a un bucket privado de R2, solo de `usuario`, `evento_emisor` y `categoria` (ADR-007). La copia lleva solo datos; el esquema sale de `db/migrations/` (009 research D9). La restauración se probó en el CI y, desde el 10-12-2026, el respaldo corre en producción: la copia sube y la retención de 7 días funciona (009 quickstart §6). El RTO en producción queda **Por confirmar** | En E1 se cubría con la restauración instantánea de 6 h de Neon. Supabase Free no tiene respaldos (ADR-001; E2 L10). Las ofertas no se respaldan: así la purga ≤ 25 h alcanza también a las copias (ADR-007) |

Respaldo: retención de 7 días (ADR-001; 168 copias de < 1 MB, < 170 MB, según la Guía E2, pregunta 3). Solo incluye `usuario`, `evento_emisor` y `categoria`: como las ofertas no se respaldan, una restauración no las trae de vuelta (ADR-007).

Estado al 09-12-2026 (009, PR #28):

- El job está construido: `.github/workflows/purga-respaldo.yml` y `db/respaldo/respaldar.sh`. La copia lleva solo datos (`--data-only`); para restaurar se aplican las migraciones, se vacían las tres tablas y se carga la copia (`db/respaldo/restaurar.sh`; 009 research D9).
- La restauración se probó en el CI sobre una base casi vacía: quedaron 1 fila en `usuario`, 1 en `evento_emisor`, 7 en `categoria` y 0 en `oferta` (009 quickstart §6). El RTO y el tamaño de la copia en producción quedan **Por confirmar** hasta cargar los secretos.
- GitHub avisa por correo desde el primer fallo del workflow, lo que cubre el caso de dos fallos seguidos (009 research D8). El umbral de 2 fallos sigue como **propuesta** (P-16).
- En producción el respaldo corre desde el 10-12-2026: la copia sube al bucket privado `radarofertas-respaldos` y la retención borra lo de más de 7 días (009 quickstart §6). Antes de esa fecha, si faltaban todos los secretos, el workflow lo omitía con un aviso y no fallaba (PR #37). Falta validar una copia real y medir el RTO. La purga corre desde el release #35 (§14.4).

### 6.3 Seguridad

| ID | Objetivo | Verificación |
|---|---|---|
| RNF-S-1 | Solo correo y hash bcrypt/Argon2; sin datos sensibles; tokens de sesión firmados | Revisión del esquema en cada PR; auditoría de BD y logs sin datos en claro |
| RNF-S-2 | Máx. 3 publicaciones por cuenta en 10 min (ventana deslizante) | Script de 20 POST concurrentes → 3 aceptados y 17 HTTP 429 (TC-08) |
| RNF-S-3 | TLS ≥ 1.2 y HSTS en el 100 % del tráfico; cifrado en reposo del proveedor (AES-256) | SSL Labs ≥ A; documentación de cifrado de Supabase y R2 (en E1 decía Neon y R2) |
| RNF-S-4 | 0 % de etiquetas EXIF de GPS en las fotos | Test unitario sobre el pipeline del cliente (TC-01). PoC: 0 fotos con GPS (Guía E2 C4) |
| RNF-S-5 | 100 % de consultas SQL parametrizadas; 100 % de campos validados por esquema; 0 hallazgos de severidad alta | Semgrep/Snyk en cada PR; OWASP ZAP baseline antes de E3 |
| RNF-S-6 (ID provisional) | Límite de 60 consultas/min por IP para el mapa sin cuenta; HTTP 429 con `Retry-After` | Adoptado en ADR-003 (decisión 3); se construye después de E3. La IP no se registra en los logs; dónde vive el contador se define al construirlo (P-15, §13.3) |

La API debe consultar el estado de la cuenta en cada publicación, porque un JWT sigue siendo válido hasta que expira aunque la cuenta se suspenda (Guía E2, puntos abiertos). El diagrama de secuencia de E2 ya lo hace.

### 6.4 Usabilidad y accesibilidad

| ID | Objetivo | Verificación |
|---|---|---|
| RNF-U-1 | WCAG 2.1 AA en las 4 vistas principales (contraste 4,5:1, también para luz solar) | Lighthouse CI ≥ 90 y TalkBack en la tarea principal |
| RNF-U-2 | ≥ 80 % publica sin ayuda; mediana ≤ 30 s | Validación de uso cronometrada (Anexo B.2) |
| RNF-U-3 | Controles ≥ 48 × 48 px CSS; interfaz en español de Chile | Lighthouse "tap targets" y revisión en un teléfono de 6" |
| RNF-U-4 | SUS ≥ 75 | Cuestionario SUS (Anexo B.3) |

### 6.5 Compatibilidad

| ID | Objetivo | Verificación |
|---|---|---|
| RNF-C-1 | Chrome Android y Safari iOS: 2 últimas versiones mayores; Firefox Android: última | Playwright en Chromium, WebKit y Firefox móviles, más un Android y un iPhone reales |
| RNF-C-2 | API REST con GeoJSON | Esquema OpenAPI 3.0 validado contra RFC 7946 |

### 6.6 Mantenibilidad y observabilidad

| ID | Objetivo | Verificación |
|---|---|---|
| RNF-M-1 | Cobertura ≥ 75 % en lógica de negocio y cálculos | Vitest y Pytest en cada PR |
| RNF-M-2 | 0 errores de lint | ESLint y Flake8 obligatorios en CI |
| RNF-M-3 | 100 % de solicitudes registradas en JSON con id, ruta, código y latencia; 0 datos sensibles | Prueba que valida cada línea de log contra el esquema |

### 6.7 Portabilidad y despliegue

| ID | Objetivo | Verificación |
|---|---|---|
| RNF-P-1 | Entorno local con Docker Compose (API + PostGIS), sin cuentas en la nube, levantable en ≤ 15 min | Arranque en máquina limpia siguiendo el README |
| RNF-P-2 | Backend ≤ 512 MB de RAM por proceso (salida a un PaaS gratuito si falla Vercel, R-10) | `docker stats` durante la prueba de estrés |
| RNF-P-3 | ≤ 5 min desde el merge a `production` hasta producción (C-19, ADR-009) | Marca de tiempo del merge y del despliegue terminado en Vercel |

---

## 7. Reglas de negocio

| ID | Regla | RF | Fuente y cambio |
|---|---|---|---|
| RB-1 | Toda oferta vive exactamente 24 h; luego deja de mostrarse y se purga. El plazo corre desde la creación (§13.3, P-2) | RF-3, RF-10 | SRS §6 |
| RB-2 | 3 reportes independientes por agotada, falsa o spam ocultan la oferta de inmediato | RF-9 | SRS §6. La unicidad la garantiza la PK (`user_id`, `oferta_id`) |
| RB-3 | No se registra ninguna oferta sin coordenadas validadas dentro del área urbana | RF-2, RF-3 | SRS §6 |
| RB-4 | Toda oferta lleva foto; no hay publicaciones solo de texto | RF-1, RF-3 | SRS §6 |
| RB-5 | Un reporte por contenido ofensivo, violento o ilegal oculta la oferta de inmediato. La suspensión de quien la publicó no es automática: un moderador la revisa antes de aplicarla (§13.5, P-34) | RF-9, RF-13 | SRS §6, cambiada el 07-12-2026 |
| RB-6 | Máx. 3 ofertas por cuenta en una ventana deslizante de 10 min | RF-11 | SRS §6 |
| RB-7 | Cada oferta propia ocultada por reportes suma una advertencia, **salvo los reportes "agotada"**, que ocultan la oferta pero no advierten a quien publicó. Con 2 advertencias se notifica; con la tercera se suspende la capacidad de publicar. La ventana es deslizante de 24 h y la suspensión dura 7 días (§13.5) | RF-13 | SRS §6, modificada en E2 L12 y Guía E2 C6, y fijada el 07-12-2026 |
| RB-8 | Las consultas iniciales usan 5 km; el usuario puede elegir 1, 3, 5 o 10 km | RF-4, RF-5, RF-6 | SRS §6 |
| RB-9 (provisional) | La oferta nace `pendiente`; solo un usuario con rol `moderador` la aprueba o rechaza; el mapa y la lista solo muestran `aprobada` | RF-15 | E2 L2, L11 |
| RB-10 (provisional) | No se publican medicamentos con receta; solo farmacia de mostrador e higiene | RF-3, RF-15 | SRS §7.1. Cómo se aplica (categorías, moderador) **por confirmar** (P-25) |

---

## 8. Modelo de datos

El modelo conceptual es el MER de E2 (notación de Chen). La tabla del SRS §5.1 es el modelo relacional que resulta de él. (E2 L2; Guía E2 C2)

Idea central: casi todo nace y muere en un día. Persisten la cuenta (`USUARIO`) y su historial (`EVENTO_EMISOR`).

### 8.1 Entidades

| Entidad | Ciclo | Atributos | Notas |
|---|---|---|---|
| `USUARIO` | Persiste | `id`, `email` (único), `password_hash`, `rol` (usuario / moderador), `estado` (activo / suspendido), `created_at` | Solo correo y hash (RNF-S-1) |
| `OFERTA` | 24 h | `id`, `descripcion`, `precio_ref`, `ubicacion` geography(Point, 4326), `imagen_key`, `estado` (pendiente / aprobada / rechazada / oculta), `n_reportes`, `revision_pendiente`, `inapropiado_desestimado`, `categoria_id`, `user_id`, `created_at`, `expires_at` (derivado de `created_at`) | El estado `oculta` representa el ocultamiento por reportes (§13.5, P-4); la migración `0004` lo agrega al check de `estado`. `n_reportes` es el contador atómico de reportes (§5.1). `revision_pendiente`: la oferta se ocultó por contenido inapropiado y espera al moderador. `inapropiado_desestimado`: el moderador restauró la oferta, y sus reportes de contenido inapropiado dejan de contar para el umbral y la advertencia. Las tres columnas son de la `0004` (008 research D1 y D5). Se purga con sus votos y su foto, en cualquier estado |
| `CATEGORIA` | Fija, 7 filas | `id`, `nombre`, `icono_slug`, `orden_ui` | Los 7 nombres no están listados en los documentos; solo aparece "Farmacias y Cuidado Personal" (SRS RF-3) (P-25) |
| `EVENTO_EMISOR` | 90 días | `user_id` + `created_at` (clave parcial), `tipo` (publicación / advertencia / suspensión) | Sirve a la ventana de RF-11 y a las advertencias de RF-13. Guarda el evento, no el contenido. La purga borra lo anterior a 90 días (§13.5, P-14). La suspensión rige 7 días desde su evento `suspension` y no agrega columnas a `USUARIO`: la API calcula el estado efectivo de la cuenta en cada solicitud (008 research D7) |

### 8.2 Relaciones

| Relación | Entidades | Cardinalidad | Participación | Atributos | Tabla resultante |
|---|---|---|---|---|---|
| publica | USUARIO — OFERTA | 1:N | OFERTA total | — | `oferta.user_id` |
| aprueba | USUARIO (moderador) — OFERTA | 1:N | parcial | `revisado_at` | `oferta.revisado_por`, `oferta.revisado_at` (nombres por confirmar) |
| clasifica | CATEGORIA — OFERTA | 1:N | OFERTA total | — | `oferta.categoria_id` |
| reporta | USUARIO — OFERTA | N:M | parcial | `motivo`, `created_at` | `reporte`, PK (`user_id`, `oferta_id`) |
| confirma | USUARIO — OFERTA | N:M | parcial | `created_at` | `confirmacion`, PK (`user_id`, `oferta_id`) |
| registra (identificadora) | USUARIO — EVENTO_EMISOR | 1:N | EVENTO_EMISOR total | — | `evento_emisor.user_id` |

### 8.3 Índices

| Índice | Consulta que sirve | Estado |
|---|---|---|
| GiST sobre `oferta.ubicacion` | Ofertas aprobadas a menos de r km | Provisional: con ~150 filas puede no aportar. Medir p95 con y sin índice a 10², 10³ y 10⁴ filas (SRS CI-1; Guía E2 C2) |
| B-tree sobre `oferta.expires_at` | Filtro de vigencia y selección de la purga | — |
| PK (`user_id`, `oferta_id`) en `reporte` y `confirmacion` | Un voto por cuenta | — |
| (`user_id`, `created_at`) en `evento_emisor` | Publicaciones de los últimos 10 min | — |

### 8.4 Retención

| Dato | Plazo | Fuente |
|---|---|---|
| Ofertas aprobadas, fotos, reportes, confirmaciones | Invisibles a las 24 h; borradas en ≤ 25 h | SRS §5.1, RF-10 |
| Ofertas pendientes y rechazadas, y sus fotos | Borradas en ≤ 25 h, igual que las aprobadas | §13.5 (P-3) |
| Cuentas | Mientras estén activas o hasta la baja voluntaria. La baja borra de inmediato y físicamente la cuenta, sus ofertas en cualquier estado con sus fotos, sus reportes, sus confirmaciones y sus eventos; las ofertas que revisó como moderadora se conservan sin esa referencia. Las copias de respaldo la conservan hasta 7 días (P-46) | SRS §5.3; 011 (FR-003, FR-005; research D5) |
| `EVENTO_EMISOR` | 90 días | §13.5 (P-14) |
| Respaldos `pg_dump` | 7 días, y solo `usuario`, `evento_emisor` y `categoria` | ADR-001; ADR-007 |
| Métricas agregadas sin identificadores | Para evaluar el proyecto | SRS §5.1 |

### 8.5 Datos de desarrollo

20 ofertas sintéticas alrededor del Campus Concepción de la UdeC para pruebas (SRS §5.1). Las pruebas de carga usan 150 ofertas sintéticas (RNF-R-1). Para la validación, R-3 propone sembrar ofertas reales de los 15 locales observados (E2 L12). Los datos de demostración de `db/seeds/demo.sql` (PR #31) se reparten en otras zonas; la diferencia está registrada en el §14.4.

---

## 9. Arquitectura y stack

### 9.1 Decisión

ALT-1, PWA con API propia, con 4,35 puntos frente a 4,15 de ALT-4 (monolito Django + HTMX en Oracle Always Free), 2,95 de ALT-2 (app nativa con Supabase) y 2,75 de ALT-3 (bot de Telegram + uMap). Con ±10 puntos en cada peso ALT-1 gana los 12 casos, con margen mínimo de 0,06; mover ±1 un puntaje de costo o fricción de ALT-1 o ALT-4 sí cambia la ganadora. ALT-4 queda como plan B. (E2 L5, L6, L13)

Pesos (ADR-002): costo 25 %, fricción y accesibilidad 25 %, calendario 15 %, minimización de datos 15 %, rendimiento del mapa 10 %, moderación y caducidad 10 %.

### 9.2 Contenedores (C4 nivel 2)

| Contenedor | Tecnología | Responsabilidad |
|---|---|---|
| PWA móvil | React + Leaflet (Leaflet.markercluster) | Dibuja el mapa y la lista; muestra la cola al moderador; borra EXIF y comprime la foto antes de subirla |
| API REST | FastAPI serverless en Vercel, sin estado | JWT, límite de tasa, aprobación, moderación, consultas geoespaciales, endpoint de purga protegido con token |
| Base de datos | PostgreSQL + PostGIS en Supabase | `geography` Point con GiST; solo correo y hash |
| Purga y respaldo | Purga cada 30 min (:17 y :47) y `pg_dump` horario (:17) en un solo job de GitHub Actions, más un cron diario de Vercel a `GET /purga` como red de seguridad | Invoca la purga (RF-10) y hace `pg_dump` a un bucket privado de R2 (009, PR #28; research D6 y D7) |

| Origen → destino | Qué | Protocolo |
|---|---|---|
| Personas → PWA | Publican, consultan, aprueban, reportan | HTTPS |
| PWA → API | Consume la API | HTTPS, JSON + JWT |
| API → BD | Lee y escribe | SQL sobre TLS |
| API → R2 | Sube y purga fotos | S3 API, HTTPS |
| PWA → teselas | Mapa base (OpenStreetMap, CARTO) | HTTPS, PNG |
| PWA → navegación | Abre la ruta (Google Maps, Waze, Apple Maps) | Enlace URI |
| Purga → API | Invoca la purga | HTTPS con token |
| Purga → BD | `pg_dump` | SQL sobre TLS |
| Purga → R2 | Sube el respaldo | S3 API, HTTPS |

Fuente: Guía E2 C5; E2 L8 a L10. La lectura de fotos desde R2 (URL pública o firmada) no está en ningún diagrama (P-9).

Componentes de la API (C4 nivel 3, **propuesta** no presentada en E2): autenticación · publicación y consulta · límite de tasa sobre `EVENTO_EMISOR` · cola de aprobación · moderación · endpoint de purga. (Guía E2 C5)

### 9.3 Secuencia: publicar y aprobar

1. La PWA borra EXIF y comprime a ≤ 500 KB.
2. `POST /ofertas` con JWT. La API consulta el estado de la cuenta y sus publicaciones de los últimos 10 min.
3. Cuenta suspendida → 403. Tres o más publicaciones → 429 con tiempo de espera.
4. Si puede publicar: `PutObject` de la foto en R2; `INSERT` de la oferta `pendiente` y del `EVENTO_EMISOR`; 201; "Tu oferta está en revisión".
5. El moderador abre la cola: `GET /moderacion/cola`, ordenada por `created_at`.
6. `POST /moderacion/ofertas/{id}/aprobar` → `estado = aprobada` → visible en ≤ 5 s desde la recarga (P-36). `POST /moderacion/ofertas/{id}/rechazar` → `estado = rechazada`.

Fuente: Guía E2 C5 (PlantUML/Mermaid). Los pasos 5 y 6 se actualizaron el 16-11-2026 con las rutas implementadas, que reemplazan al `GET /ofertas?estado=pendiente` y a los `PATCH` del diagrama (`specs/004-cola-aprobacion/research.md`, D1; contrato en `specs/004-cola-aprobacion/contracts/moderacion.openapi.yaml`). El contrato OpenAPI completo sigue pendiente (SRS Anexo I).

### 9.4 Arquitectura frente a los RNF críticos (E2 L10)

| RNF | Decisión | Contenedor | Prueba |
|---|---|---|---|
| RNF-R-1 p95 ≤ 400 ms | Consulta con GiST sobre API sin estado | API, BD | TC-13 (k6) |
| RNF-R-4 ≤ 3 s en frío | Supabase no escala a cero; PoC 2,36 s | BD, API | TC-13 |
| RNF-S-4 0 % EXIF con GPS | Borrado en el cliente | PWA | TC-01 |
| RNF-S-2 3 en 10 min | Ventana deslizante; 429 | API | TC-08 |
| RF-10, RNF-R-3 | Purga cada 30 min; cron diario de Vercel de respaldo | Purga, BD | TC-05, TC-18 |
| RNF-D-2 RPO ≤ 60 min | `pg_dump` horario a R2 privado | Purga | 009, PR #28 |
| RF-3 visible ≤ 5 s | El mapa solo devuelve aprobadas | API, BD | Por definir (P-23) |

### 9.5 Prueba de concepto (19, 22 y 26-10-2026)

| Prueba | Umbral | Resultado | Veredicto |
|---|---|---|---|
| Compresión y borrado de EXIF, 7 teléfonos | < 2 s (p95) | 860 ms en el peor caso (Motorola G20); 0 fotos con GPS | Cumple: la compresión queda en el cliente |
| 200 marcadores agrupados en Leaflet | ≥ 30 FPS | Peor segundo 52 FPS; 81 FPS en el G20 | Cumple |
| Primera respuesta tras 30 min sin tráfico (Vercel + Supabase, n = 10) | ≤ 3 s (p95) | 2,36 s (p50 1,83 s) | Cumple |
| Egress de Supabase | ≤ 2,5 GB/mes | 0,64 GB/mes (13 % de 5 GB) | Cumple; decisiva frente a ALT-4 |

Fuente: E2 L7. Pendiente para el sprint 1: respaldo `pg_dump` y ajuste de calidad con fotos más pesadas en iOS. Los datos de entorno (modelos, SO, red, región, herramienta) están en `docs/poc/resultados.md`, con los datos crudos en `docs/poc/datos/`.

### 9.6 Ciencias de la ingeniería aplicadas

| ID | Aplicación | Dónde | Cómo se valida |
|---|---|---|---|
| CI-1 | Geometría esférica (Haversine) y consulta espacial con PostGIS + GiST, O(log n + k) frente a O(n) | Consulta geoespacial | Error relativo ≤ 0,5 % frente a `ST_Distance` sobre geography; tiempos con 10², 10³ y 10⁴ ofertas con y sin índice |
| CI-2 | Criptografía aplicada (bcrypt/Argon2, JWT) y ventana deslizante | Autenticación y límite de tasa | 20 POST → 3 aceptados y 17 HTTP 429; hashes no reversibles; rechazo de tokens expirados o adulterados |
| — | Teoría de colas (ley de Little) para dimensionar | §2.3 | Pruebas de carga k6 |

Fuente: SRS §2.7; E2 L3. El enunciado exige al menos dos aplicaciones desarrolladas con supuestos y límites (Enunciado §4.2.3).

---

## 10. Restricciones

| Restricción | Enunciado vigente | Métrica | Alternativa descartada | Fuente |
|---|---|---|---|---|
| Costo (obligatoria) | Objetivo US$ 0/mes en niveles gratuitos. Desde ADR-002 el costo se **puntúa** en la matriz (equivalente mensual a 12 meses) en vez de excluir alternativas | Facturación de US$ 0 en los paneles de Vercel, Supabase y Cloudflare | Google Maps Platform (exige tarjeta); BD pagadas (AWS RDS) | SRS §2.6; ADR-002; E2 L1 |
| Calendario (obligatoria) | MVP con todos los RF Must desplegado y validado antes de E3 (semana 14); 10 h/semana por integrante | Hitos con desvío ≤ 3 días hábiles | Dos clientes nativos (Swift y Kotlin) | SRS §2.6 |
| Legal (obligatoria) | Leyes 19.628 y 21.719; minimización (correo y hash); licencias compatibles | Revisión del esquema; inventario de licencias | Perfiles extensos, datos demográficos, integración con plataformas publicitarias | SRS §2.6 |
| Interoperabilidad | La ruta al local se delega a apps de navegación por URI | Esquemas `geo:`, Google Maps y Waze en iOS y Android | Motor de ruteo propio (OSRM) | SRS §2.6 |
| Usabilidad | Publicar con una mano en < 30 s | Tiempo medio < 30 s; controles ≥ 48 × 48 px | Formulario extenso de inventario | SRS §2.6 |
| Sustentabilidad | Purga sin intervención humana | 100 % invisible a las 24 h y borrado en ≤ 25 h | Histórico indefinido de fotos en alta resolución | SRS §2.6 |
| Constructibilidad | Toda tecnología crítica dominada por un integrante o aprendible en ≤ 2 semanas | Inventario de competencias (React, Leaflet, FastAPI, PostGIS) **por completar** (P-26) | Motor propio de agrupación y teselas vectoriales | SRS §2.6 |

### 10.1 Letra chica de los niveles gratuitos

| Servicio | Límite | Respuesta del diseño |
|---|---|---|
| Supabase Free | Pausa el proyecto tras 7 días de baja actividad | El job de purga y respaldo, cada 30 min, mantiene actividad (R-13) |
| Supabase Free | Sin respaldos administrados | `pg_dump` horario a R2 privado (R-14, RNF-D-2) |
| Supabase Free | 5 GB de egress, 500 MB de BD, 1 GB de archivos, 50.000 MAU | Egress medido 0,64 GB; BD < 1 MB; fotos en R2; 500 MAU estimados |
| Vercel Hobby | Solo uso personal, no comercial | Proyecto académico sin ingresos; si se monetiza, plan pagado |
| Vercel Hobby | Cron como máximo diario, con hasta 59 min de desfase | Purga cada 30 min en GitHub Actions; cron de Vercel como respaldo |
| Vercel Hobby | Al exceder una cuota, la función se pausa hasta 30 días | Uso bajo; monitoreo con UptimeRobot |
| Cloudflare R2 | 10 GB, 1 M escrituras y 10 M lecturas al mes; egress gratis | Uso estimado bajo el 5 % |
| Teselas OSM | Política de uso razonable | Caché en el navegador y CARTO como alternativa (R-6) |
| GitHub Actions | Sin límite en repos públicos; en privados, 2.000 min/mes (Free) o 3.000 (Pro) | El repo es privado (P-21, §13.3). La purga y el respaldo gastan unos 1.440 min/mes (48 ejecuciones al día de menos de 60 s). Con Free, el margen total queda en 12 a 15 %, según cuánto corra el CI. El plan de la cuenta queda **Por confirmar** (009 research D6) |

Fuente: Guía E2 preguntas 2 y 6; E2 L1.

---

## 11. Privacidad y legal

Normativa: Ley 19.628 modificada por la Ley 21.719 (D.O. 13-12-2024), vigente desde el **01-12-2026**, es decir, durante el piloto. (SRS §5.3)

| Aspecto (Enunciado §5.3) | Decisión | Fuente |
|---|---|---|
| Datos tratados y finalidad | Correo y hash para acceso, control de tasa y moderación; posición del explorador solo para la consulta, sin persistirla; coordenadas del local (no del domicilio); fotos que pueden contener datos de terceros por accidente | SRS §5.3 |
| Base de licitud | Condiciones de servicio aceptadas al registrarse e interés legítimo en prevenir fraude (art. 13) | SRS §5.3 |
| Consentimiento | Permiso del navegador para la ubicación, que se puede denegar; aceptación expresa de términos y política de privacidad al registrarse | SRS §5.3 |
| Minimización | No se piden nombre, RUT, teléfono, edad, perfiles sociales ni identificadores publicitarios; no hay rastreo en segundo plano | SRS §5.3 |
| Seguridad | TLS ≥ 1.2 y HSTS; cifrado en reposo del proveedor; bcrypt/Argon2; JWT firmados; EXIF borrado en el cliente; MFA en el acceso administrativo a la BD; entornos separados con datos sintéticos | SRS §5.3 |
| Control de acceso por rol | Roles `usuario` y `moderador`; matriz de permisos **por definir** (el enunciado pide control de acceso por rol y registro de auditoría) | Enunciado §5.3; Guía E2 C2 |
| Conservación | Ofertas y fotos ≤ 25 h; cuentas hasta la baja; respaldos 7 días, sin ofertas (ADR-001, ADR-007); hay que declararlo porque las copias contienen correos y hashes, también los de cuentas ya dadas de baja (P-46) | SRS §5.3; Guía E2 pregunta 3; ADR-007; 011 research D5 |
| Derechos del titular | Solicitudes por el correo de contacto del proyecto, acuse y respuesta en ≤ 30 días corridos; baja de cuenta y retiro inmediato de una foto a pedido. Portabilidad no está cubierta en el SRS (P-27). La baja (supresión) está construida en la API desde el 09-12-2026 (`DELETE /auth/cuenta`, 011, PR #39), con la contraseña como confirmación; su pantalla (`/cuenta`) llegó a `main` con el rediseño (ADR-010, PR #42); las dos están en producción desde el segundo release (PR #45, 09-12-2026). El retiro de una sola foto a pedido no está construido (011, Assumptions) | SRS §5.3; 011 |
| Menores de edad | El SRS dice que el servicio no está dirigido a menores; E2 define la población como 17 a 30 años (P-5) | SRS §5.3; Guía E2 pregunta 7 |
| Datos de terceros en fotos | El moderador rechaza fotos con rostros o patentes antes de publicarlas; aviso al capturar (R-4) | Guía E2 pregunta 7; SRS §12 |
| Encargados | Vercel, Supabase y Cloudflare con DPA; los servidores de teselas reciben peticiones del navegador | SRS §5.3, actualizado por ADR-001 |
| Transferencia internacional | Los proveedores guardan datos fuera de Chile; región de Supabase y cobertura del DPA **por confirmar** (P-8) | Guía E2 pregunta 7 |
| Licencias | Leaflet (BSD-2-Clause), Leaflet.markercluster (MIT), React (MIT), react-leaflet 4.2.1 y su núcleo `@react-leaflet/core` 2.1.0 (Hippocratic-2.1), FastAPI (MIT), psycopg 3 (LGPL-3.0-only), PostGIS (GPL-2.0), datos OSM (ODbL 1.0). Código del proyecto con licencia MIT según el SRS, pero el repositorio no tiene archivo `LICENSE`: **Por confirmar (equipo)**, igual que la compatibilidad de react-leaflet y psycopg con esa licencia | SRS §5.3; `package.json` de `react-leaflet` y `@react-leaflet/core` en `apps/web/node_modules`; metadata de `psycopg` y `psycopg-binary` 3.3.9 (09-12-2026) |
| Validaciones con usuarios | Consentimiento informado escrito (SRS Anexo F); sin grabación de rostro ni voz | SRS §5.3, Anexo F |

Antes del 01-12-2026 debe estar publicada la política de privacidad (Guía E2 pregunta 7, control propuesto para R-11).

---

## 12. Riesgos vigentes

Exposición = probabilidad × impacto (Baja 1, Media 2, Alta 3). (E2 L12)

| Riesgo | P · I | Exp. | Cambio desde E1 | Mitigación | Disparador |
|---|---|---|---|---|---|
| R-15 · Demora en la aprobación de ofertas | A · A | 9 | Nuevo | Definir turnos de aprobación antes de la semana 13; cola por antigüedad | Mediana de espera > 15 min en una semana |
| R-3 · Validación sin voluntarios o con el mapa vacío | M · A | 6 | Sube de 2 a 6 | Muestreo en el campus; sembrar ofertas reales de los 15 locales observados | < 3 voluntarios en la semana 12, o < 10 ofertas a 1 km |
| R-2 · Ofertas falsas o spam | M · M | 4 | Baja de 6 a 4 | 3 reportes de spam o falsa ocultan; "agotada" oculta sin advertencia (RB-7); el moderador filtra el spam evidente | > 10 % de las ofertas semanales rechazadas como spam o falsas |
| R-11 · Incumplimiento de la Ley 21.719 | M · M | 4 | Sin cambio | Hash Argon2id (E2 decía bcrypt; ver §13.3), DPA de Supabase, política de privacidad | Vulnerabilidad en la autenticación |
| R-13 · Supabase restringe o pausa el proyecto | B · A | 3 | Reemplaza a R-12 (Neon) | Egress en 13 % de la cuota, medido sin caché de borde (las respuestas con ofertas no la usan: ADR-006); el job de purga y respaldo mantiene actividad | > 3 GB de egress al día 20 |
| R-4 · Fotos con rostros o patentes | — | 3 (antes 6) | Baja | El moderador rechaza la foto antes de publicarla; aviso al capturar | Denuncia por privacidad de terceros |
| R-1 · Denegación de GPS | — | 4 (antes 6) | Baja | Pin manual sobre el mapa centrado | Denegación > 35 % |
| R-5 · Sobrecarga académica | — | 4 | — | Tareas de ≤ 4 h; reunión semanal | Integrante con avance < 50 % en el sprint |
| R-14 · Pérdida de datos sin respaldos | — | 2 | Nuevo | `pg_dump` horario a R2 privado | El job de respaldo falla 2 veces seguidas (**propuesta**) |
| R-9 · El registro espanta usuarios | — | — | Mitigado | Mapa sin cuenta (ADR-003) + 60 consultas/min por IP (ADR-003; se construye después de E3) | Rebote en registro > 40 % |
| R-6 · Bloqueo de teselas OSM | B · M | — | No reevaluado en E2 | Caché local y conmutación a CARTO | HTTP 429 desde OSM |
| R-7 · Cámara en Safari iOS | M · M | — | No reevaluado en E2 | Selector de galería si falla la captura | Falla de apertura de cámara en iOS |
| R-8 · Cuota de almacenamiento | B · M | — | No reevaluado en E2 | Foto ≤ 500 KB y purga a 24 h | Uso > 80 % del nivel |
| R-10 · Cambio de condiciones de un proveedor | B · A | — | No reevaluado en E2 | Docker Compose para migrar en < 1 día | Aviso del proveedor o costo > US$ 0 |
| ~~R-12 · Neon excede 100 CU-h~~ | — | — | **Cerrado** por ADR-001 | — | — |

Fuentes: E2 L12 (R-15, R-3, R-2, R-11, R-13); Guía E2 C6 (R-4, R-1, R-5, R-14, R-9, R-12); SRS §12 (R-6, R-7, R-8, R-10). Los umbrales nuevos (15 min, 10 %, 10 ofertas a 1 km) son propuestas que el equipo debe poder justificar (P-16).

### 12.1 Trade-offs declarados (E2 L11)

| Se sacrificó | Para obtener | Por la restricción | Riesgo que deja |
|---|---|---|---|
| T1 · App nativa: push y presencia en tiendas | Una sola base de código y cero instalación | Calendario | R-7 |
| T2 · Respaldos administrados y SLA; primera respuesta hasta 3 s | Operación a US$ 0 | Costo | R-13, R-14 |
| T3 · Inmediatez: la oferta aparece al aprobarse, no al publicarse | Que no lleguen al mapa spam ni fotos con rostros o patentes | Legal (datos de terceros) | R-15 |

Si la restricción cambia: con más plazo, push web antes que app nativa; con US$ 25/mes (Supabase Pro), respaldos diarios de 7 días y sin pausa; con presupuesto para detección automática, el moderador revisaría solo lo dudoso (esto último es una opción evaluable, no un plan; Guía E2 C6).

---

## 13. Supuestos y preguntas abiertas

### 13.1 Supuestos vigentes

- Los navegadores de los usuarios soportan la Geolocation API de HTML5 (SRS §2.5).
- Habrá más usuarios que publican de buena fe que maliciosos (SRS §2.5).
- La cadena de dimensionamiento de §2.3 (todas sus cifras salvo el egress son hipótesis).
- Valor hora de $15.000 CLP para el costo valorizado (960 h → $14.400.000 + $400.000 de equipos = $14.800.000). "Por respaldar con una fuente de remuneraciones" (SRS §9.3) (P-7).
- Tipo de cambio supuesto de $1.000/USD (SRS §9.3).
- Mantenedor voluntario con ~2 h/semana después del semestre (SRS §2.3).

### 13.2 Preguntas abiertas

Ordenadas por impacto en el MVP. "Bloquea" indica qué tarjeta no puede cerrarse sin la respuesta.

| ID | Pregunta | Por qué importa | Bloquea | Fuente |
|---|---|---|---|---|
| P-1 | ¿Quién aprueba las ofertas y en qué horario? ¿Equipo o comunidad? ¿Cómo se asigna el rol? | Mientras no se defina, R-15 queda en exposición 9. Cambia el nombre del actor | RF-15, R-15 | E2 L12; Guía E2 |
| P-2 | ¿`expires_at` corre desde la creación o desde la aprobación? | Si el moderador tarda 3 h, la oferta vive 21 h visible. Afecta RB-1, la ficha ("quedan 21 h") y la purga | RF-3, RF-7, RF-10 | Guía E2 |
| P-3 | ~~¿Cuándo se purgan las ofertas pendientes y rechazadas, y qué pasa con su foto en R2?~~ **Cerrada el 07-12-2026**: a las 24 h, con su foto (§13.5) | Retención y minimización; costo de R2 | RF-10, RF-15 | Guía E2 |
| P-4 | ~~¿Cómo se representa la oferta ocultada por 3 reportes? ¿Estado `oculta` nuevo o pasa a `rechazada`?~~ **Cerrada el 07-12-2026**: estado `oculta` nuevo (§13.5) | El enum de E2 no lo representa; el SRS usaba `HIDDEN_BY_COMMUNITY` | RF-9, RF-13, modelo | Guía E2; SRS RF-9 |
| P-5 | ¿La población parte en 17 o en 18 años? | Con 17, el servicio sí llega a menores y hacen falta resguardos (Enunciado §5.3 punto 7) | Política de privacidad | Guía E2 pregunta 7 |
| P-6 | ¿Con qué carga y durante cuánto tiempo se midió el egress de 0,64 GB/mes? | Si fue menor a 1.500 consultas/día, el 13 % y el margen de 3,9× no valen | Ninguna; afecta la defensa de la matriz | Guía E2 |
| P-7 | ¿Cuál es la fuente del valor hora de $15.000? | El SRS pedía respaldarlo antes de E2 | E4 (análisis económico) | SRS §9.3; Guía E2 pregunta 1 |
| P-8 | ¿En qué región está el proyecto de Supabase y el DPA cubre la transferencia internacional? | Ley 21.719 | Política de privacidad | Guía E2 pregunta 7 |
| P-9 | ¿Las fotos de R2 se sirven con URL pública o firmada? | Privacidad de fotos pendientes o rechazadas; ningún diagrama dibuja esa lectura | RF-4, RF-7 | Guía E2 |
| P-10 | ¿Cuánto dura el JWT y cómo se maneja una cuenta suspendida con token vigente? | El JWT no se revoca solo; la API debe consultar el estado en cada publicación | RF-14, RF-11 | Guía E2 |
| P-11 | ¿De dónde salen las 600 confirmaciones máximas? | Cifra sin origen; la Guía sugiere "4 promedio × 150" | — | Guía E2 |
| P-12 | ~~RF-13 dice "2 ocultadas en el día"; RB-7 no tiene ventana. ¿Cuál rige?~~ **Cerrada el 07-12-2026**: ventana deslizante de 24 h (§13.5) | Contradicción en el SRS | RF-13 | Guía E2 |
| P-13 | ~~¿Cuánto dura la suspensión "temporal"?~~ **Cerrada el 07-12-2026**: 7 días, se levanta sola (§13.5) | Sin duración definida | RF-13 | Guía E2 |
| P-14 | ~~¿Cuánto se retiene `EVENTO_EMISOR`?~~ **Cerrada el 07-12-2026**: 90 días (§13.5) | Si es indefinido, choca con la minimización | Modelo, política de privacidad | Guía E2 |
| P-15 | ¿Se adopta el límite de 60 consultas/min por IP para el mapa sin cuenta? | Está solo en la Guía E2; una IP es dato personal | RNF-S-6 | Guía E2 C6 |
| P-16 | ¿Se adoptan los umbrales de los disparadores (15 min de espera, 10 % de spam, 10 ofertas a 1 km, 2 fallos de respaldo)? | Son propuestas que el equipo debe poder justificar | — | Guía E2 |
| P-17 | ¿Se confirma el cambio a RB-7 ("agotada" no advierte) y se refleja en el SRS? | Cambio de regla de negocio | RF-13 | Guía E2 |
| P-18 | ¿Se hicieron la encuesta (EV-3), la observación de 15 locales (EV-4) y la validación del concepto (semana 10)? ¿Dónde están los resultados? | Son la evidencia primaria del problema; no aparecen en los documentos | — | SRS §2.3, §2.4; Guía E2 pregunta 5 |
| P-19 | ¿La aprobación previa entra al MVP "congelado" de E1 como RF Must? ¿Con qué ID? | El SRS congeló el MVP; E2 la agregó | RF-15 | SRS §9.1; E2 L11 |
| P-20 | ¿Dónde están los ADR-001 a ADR-005, `poc/resultados.md`, `alternativas.md` y los diagramas Structurizr/PlantUML? | E2 los cita; no están en el repositorio. La E4 exige la bitácora de ADR completa y fechada | `docs/adr/`, `docs/poc/`, `docs/arquitectura/` | E2; Guía E2 |
| P-21 | ¿El repositorio será público o privado? | Cuota de minutos de GitHub Actions para el job horario | Workflows | Guía E2 pregunta 6 |
| P-22 | ¿Las exposiciones orales duran 10 o 12 minutos? | El enunciado dice 10 + 5; la rúbrica evalúa "dentro de los 12 minutos" | E3 | Enunciado §6; Rúbricas R2/R3; Guion E2 |
| P-23 | ¿Cómo se mide "visible en ≤ 5 s desde la aprobación"? | La prueba figura "por definir" | RF-3, RF-15 | Guía E2 C5 |
| P-24 | ¿Cuál es el polígono del área de servicio (Gran Concepción) para el HTTP 422? | No está definido | RF-3 | SRS RF-3 EX-2 |
| P-25 | ¿Cuáles son las 7 categorías y cómo se excluyen los medicamentos con receta? | Solo se nombra "Farmacias y Cuidado Personal" | RF-3, seeds | SRS §5.1, §7.1 |
| P-26 | ¿Está completo el inventario de competencias por tecnología crítica? | El SRS lo dejó "por completar antes de E2" | Restricción de constructibilidad | SRS §2.6 |
| P-27 | ¿Cómo se atienden los derechos de portabilidad? ¿Cuál es el correo de contacto del proyecto? | El enunciado los pide; el SRS no cubre portabilidad ni da el correo | Política de privacidad | Enunciado §5.3; SRS §5.3 |
| P-28 | ~~¿Las observaciones de la comisión en E2 están registradas?~~ **Cerrada el 12-11-2026**: la comisión aún no las entrega (§16.2); la corrección de E1 está en el §16.1. Se reabre si llegan | La E3 exige responderlas una a una | — | Enunciado §6 (E3); Rúbricas R3-C1 |

Preguntas agregadas en la auditoría del 12-11-2026. No están en los documentos de E1 ni E2; salen de contrastar el PRD con sus fuentes.

| ID | Pregunta | Por qué importa | Bloquea | Fuente |
|---|---|---|---|---|
| P-29 | ~~¿Qué RF Must entran a la demostración de E3 (17-11-2026) y cuáles se comprometen para después?~~ **Cerrada el 12-11-2026**: el equipo adoptó la línea de corte del §14.2 | Quedan 5 días y no hay código. La E3 acepta software "aun parcial" y pregunta por los criterios de reducción de alcance | Todo el backlog | Enunciado §6 (E3); §14.1 |
| P-30 | ¿Cuál es el flujo detallado de RF-13, RF-14 y RF-15? | SRS §3.2 no detalla RF-13 ni RF-14 (tampoco RF-6, RF-8, RF-12); RF-15 es nuevo. Tres Must sin flujos alternos ni excepciones | RF-13, RF-14, RF-15 | SRS §3.2 |
| P-31 | ¿RF-14 incluye verificación de correo, recuperación de contraseña y ~~baja de cuenta~~? | Sin verificación, la suspensión (RF-13) y el límite (RF-11) se evaden creando otra cuenta. Verificar o recuperar exige un servicio de correo que no está en el stack de US$ 0. La baja voluntaria la promete SRS §5.3. **La baja quedó construida el 09-12-2026** (011, PR #39); siguen abiertas la verificación y la recuperación | RF-14, RF-13 | SRS §5.3; Guía E2 C2; 011 |
| P-32 | ¿Cómo se entera el moderador de que hay ofertas pendientes, y qué pasa con lo publicado fuera de su horario? | La meta es una mediana de 15 min, pero las notificaciones push están en Won't y no hay ningún aviso | RF-15, R-15 | E2 L12; SRS §9.1 |
| P-33 | ~~¿Qué retorno recibe quien publica: vista de sus ofertas, motivo de rechazo, aviso de las 2 advertencias? ¿Un rechazo del moderador suma advertencia?~~ **Cerrada el 07-12-2026**: aviso en la app, sin vista propia ni motivo; el rechazo no suma advertencia (§13.5). **Reabierta el 09-12-2026 en lo de la vista propia** y decidida de nuevo: hay vista "Mis publicaciones" (API en la 012; pantalla en `main` con el rediseño, ADR-010, PR #42). Motivo de rechazo y advertencia no cambian (§13.5) | RB-7 dice "se notifica" sin canal; el modelo no guarda motivo de rechazo; el spam que filtra el moderador hoy no tiene consecuencia | RF-13, RF-15, modelo | SRS §6; Guía E2 C5 |
| P-34 | ~~¿Se mantiene RB-5 (un reporte de contenido inapropiado oculta; dos suspenden) ahora que hay aprobación previa?~~ **Cerrada el 07-12-2026**: el reporte oculta de inmediato, pero la suspensión espera la revisión de un moderador; RB-5 cambia (§13.5) | La Guía E2 responde que ocultar con un solo reporte "le daría demasiado poder a un usuario"; contradice RB-5 y RF-9 FA-1 | RF-9, RF-13 | SRS §6; Guía E2, preguntas probables |
| P-35 | ~~Si una oferta se oculta con reportes de motivos distintos (2 "agotada" y 1 "spam"), ¿suma advertencia?~~ **Cerrada el 09-12-2026** en el plan de la 008: sí suma si al menos un reporte no es "agotada"; no cuenta un reporte de contenido inapropiado desestimado por el moderador (RB-7; 008 research D5 y D8; §13.5) | RB-7 exime los reportes "agotada", pero RB-2 suma los tres motivos en un mismo umbral | RF-9, RF-13 | SRS §6; E2 L12 |
| P-36 | ¿Cómo se refresca el mapa para cumplir "visible en ≤ 5 s", y es compatible con la caché de borde de R-13? | Una caché de 30 a 60 s (SRS R-12) rompe los 5 s y el ocultamiento inmediato de RF-9. P-23 solo pregunta cómo medirlo | RF-3, RF-4, RF-9 | SRS R-12; E2 L12 |
| P-37 | ¿Cómo viaja la posición del explorador a la API sin quedar en los logs? | RNF-M-3 registra la ruta de cada solicitud; si latitud y longitud van en la URL quedan en los logs de la API y de Vercel, contra la restricción de no persistir la posición | RF-4, RF-5, RNF-M-3 | SRS §5.3, RNF-M-3 |
| P-38 | ¿El `pg_dump` respalda las ofertas, o solo `usuario`, `evento_emisor` y `categoria`? | Con retención de 7 días, las ofertas purgadas siguen en las copias y se incumple la purga ≤ 25 h. **Propuesta**: respaldar solo lo que persiste | RNF-D-2, RF-10 | Guía E2 pregunta 3 |
| P-39 | ~~¿Con qué frecuencia corre la purga?~~ **Cerrada el 07-12-2026**: cada 30 min (§13.5). El plan de la 009 resolvió la conexión: el job usa el pooler de Supabase en modo sesión y corre `pg_dump` 17 en Docker (`postgres:17-alpine`). La conexión real contra Supabase queda **Por confirmar** hasta cargar los secretos (009 research D9) | Con ejecución horaria no hay holgura: cualquier atraso del cron supera las 25 h | RF-10, workflows | SRS RF-10 |
| P-40 | ¿Dónde se ejecuta Haversine en el sistema? | Si la API ordena con `ST_Distance`, CI-1 valida una fórmula que el sistema no usa. El enunciado no acepta el uso instrumental de una biblioteca | CI-1, RF-5 | Enunciado §4.2.3; Guía E2 C2 |
| P-41 | ¿El T1 de 30 s incluye el registro o el inicio de sesión? | SRS Anexo B.2 define T1 como "registro o login y publicar"; la métrica de §3.2 mide solo publicar | Validación de uso | SRS Anexo B.2, RNF-U-2 |
| P-42 | ¿Qué RNF son críticos y se miden para E3, y dónde queda el registro de auditoría? | Hay 24 RNF en el §6, cada uno con su herramienta; la rúbrica pide medir los críticos. El enunciado pide auditoría y `revisado_por` se borra con la oferta | Plan de pruebas | Rúbricas R3-C4; Enunciado §5.3 |
| P-43 | ¿Tras cuánto tiempo de inactividad se elimina una cuenta, y cómo? | Lo observó la corrección de E1 (C6); el SRS solo contempla la baja voluntaria | Política de privacidad, modelo | §16.1; SRS §5.3 |

Preguntas agregadas el 09-12-2026 al integrar la baja voluntaria de cuenta (011, PR #39). La 011 las resolvió con un supuesto para poder construir; el equipo tiene que ratificarlas.

| ID | Pregunta | Por qué importa | Bloquea | Fuente |
|---|---|---|---|---|
| P-44 | ¿Puede darse de baja la última cuenta moderadora? | La 011 lo permite (supuesto). Sin moderadores, las ofertas pendientes no se aprueban hasta que alguien asigne el rol directamente en la base, porque el MVP no tiene pantalla para asignar roles | RF-15, R-15 | 011 FR-008; research D6 |
| P-45 | ¿Se acepta que una cuenta suspendida se dé de baja y se registre de nuevo con el mismo correo, sin su historial de advertencias? | La 011 lo trata como riesgo aceptado: hoy basta otro correo para lo mismo (P-31). Con la baja, también sirve el mismo correo | RF-13, RF-14 | 011, casos borde; research D6 |
| P-46 | ¿Cómo se reaplican las bajas tras restaurar un respaldo, y cómo se declara en la política de privacidad que las copias conservan la cuenta hasta 7 días? | El respaldo horario guarda `usuario` y `evento_emisor` por 7 días (ADR-007): una cuenta dada de baja sigue en las copias de hasta 7 días antes y vuelve si se restaura una | Política de privacidad, RNF-D-2 | 011 research D5; ADR-007 |

### 13.3 Decisiones del 12-11-2026

Recomendaciones de la auditoría aceptadas por D. Soto. Cierran la pregunta indicada para E3; las marcadas como provisionales se revisan después. Donde el resto del PRD todavía diga "por confirmar" sobre estas preguntas, rige esta tabla.

| Pregunta | Decisión | Alcance | Especificación |
|---|---|---|---|
| P-1 | Moderan integrantes del equipo, por turnos. El actor se llama "Moderador". El calendario de turnos sigue pendiente (mitigación de R-15) | E3 y piloto | 004 |
| P-2 | Las 24 h de `expires_at` corren desde la creación, como en el SRS (RB-1) | Definitiva | 003 |
| P-8 | El proyecto de Supabase se crea en São Paulo, por latencia. Falta confirmar que el DPA cubre la transferencia internacional | Definitiva, con verificación pendiente | 006 |
| P-9 | Las fotos se sirven por dirección pública con nombre no adivinable | Provisional para E3 | 005 |
| P-10 | La sesión dura 7 días; el estado de la cuenta se consulta en cada publicación | Definitiva | 001 |
| P-24 | El área de servicio es un rectángulo que cubre el Gran Concepción; sus límites se fijan en el plan de 003 | Provisional para E3 | 003 |
| P-33 | El rechazo no registra motivo ni se informa a quien publicó; se decide junto con RF-13 | Ampliada el 07-12-2026 (§13.5) | 004 |
| P-36 | El mapa se actualiza al volver a la aplicación y con un botón de recarga; las respuestas con ofertas no usan caché de borde. Los "≤ 5 s" de RF-3 se cuentan desde la recarga | Definitiva | 005 |
| P-40 | Haversine se aplica en el cliente para la distancia que muestra la lista, validada contra la distancia geodésica de la base de datos (CI-1) | Definitiva | 005 |

Decisiones técnicas del plan de la especificación 001 (`specs/001-cuentas-sesion/research.md`), que precisan lo que el PRD dejaba abierto:

| Tema | Decisión | Causa |
|---|---|---|
| Hash de contraseñas | Argon2id. El PRD admitía "bcrypt o Argon2" (RNF-S-1); la mitigación de R-11 en E2 L12 nombraba bcrypt | Es la primera recomendación vigente de OWASP y no tiene el límite de 72 bytes de bcrypt |
| Dónde vive la sesión | El token viaja en la cabecera `Authorization` y se guarda en el navegador; cerrar sesión lo borra en el cliente | La PWA y la API quedan en subdominios distintos y Safari iOS bloquea las cookies entre ellos. Si el despliegue (006) los deja bajo un mismo dominio, conviene pasar a una cookie `HttpOnly` |
| Vigencia del rol y del estado | La API lee la cuenta de la base de datos en cada solicitud protegida | Un JWT no se revoca solo al suspender la cuenta (Guía E2, puntos abiertos) |

Precisiones del 13-11-2026 al afinar la especificación 002 (`specs/002-captura-foto-pin/spec.md`, sección Clarifications), decididas por D. Soto:

| Tema | Decisión | Causa |
|---|---|---|
| Redimensión de RF-1 | El "máx. 1280×720" se aplica como 1280 px en el lado mayor, sea la foto horizontal o vertical | Un cartel se fotografía casi siempre en vertical; con una caja fija de 1280 × 720 quedaría en unos 540 × 720 |
| Precisión peor que 50 m (RF-2) | Se avisa y la persona mueve el pin o confirma que está bien; no se obliga a moverlo | El pin puede estar ya sobre el local |
| GPS sin posición a los 5 s (RF-2) | Se trata como el permiso denegado (EX-1), con opción de reintentar | El SRS no cubría el caso |
| Pin fuera del área de servicio | Lo valida solo la publicación (RF-3 EX-2); la captura no advierte | El rectángulo lo fija el plan de la 003 (P-24) |

Decisiones técnicas del plan de la especificación 002 (`specs/002-captura-foto-pin/research.md`), que precisan lo que el PRD dejaba abierto:

| Tema | Decisión | Causa |
|---|---|---|
| Formato de la foto (RF-1, C-7) | Se decide por capacidad del navegador: WebP si lo genera, JPEG si no. Da WebP en Android y JPEG en iPhone, como en C-7 | Cubre los navegadores que la regla no nombra y no depende del `User-Agent` (D3) |
| Detección de la ubicación (RF-2) | La posición se pide al entrar al paso de ubicación, sin un botón previo | Ahorra un toque frente a la meta de 30 s de RNF-U-2 (D5) |
| Prueba de RNF-S-4 (TC-01) | La prueba automática cubre un detector de GPS en EXIF, que además revisa cada foto procesada antes de entregarla. Que el canvas de cada navegador no copie metadatos se valida a mano en dispositivos | Vitest corre sin canvas; la automatización en navegadores reales queda para después de E3 (D4) |

Decisiones del 15-11-2026, al traer los ADR al repositorio y resolver sus contradicciones con este PRD. Las tomó A. Bustos (líder técnico):

| Pregunta | Decisión | Alcance | Fuente |
|---|---|---|---|
| P-15 | Rige ADR-003: se adopta el límite de 60 consultas/min por IP (RNF-S-6). Se construye después de E3. La IP no se registra en los logs; dónde vive el contador se define al construirlo | Definitiva; fuera de la línea de corte de E3 | ADR-003 |
| P-20 | ADR-001 a ADR-005 en `docs/adr/`; resultados y datos crudos de la PoC en `docs/poc/`. Siguen sin aparecer `alternativas.md` y los diagramas Structurizr/PlantUML | Cerrada en parte | `docs/adr/README.md` |
| P-36 | Queda registrada como ADR, porque reemplaza la caché de borde de ADR-003 | Definitiva | ADR-006 |
| P-38 | El `pg_dump` respalda solo `usuario`, `evento_emisor` y `categoria`; las ofertas, los reportes y las confirmaciones no se respaldan. El procedimiento de restauración se fija al construir el job | Definitiva | ADR-007 |

Decisión del equipo el 15-11-2026 sobre el entorno de trabajo:

| Pregunta | Decisión | Alcance | Fuente |
|---|---|---|---|
| P-21 | El repositorio queda privado. La cuota de minutos de GitHub Actions se administra con ese supuesto y, si alguien de la comisión o de la evaluación necesita acceso, se lo invita. Verificado el 15-11-2026: una consulta anónima al remoto responde 404 y `git ls-remote` funciona con credenciales | Definitiva | `docs/plan-desarrollo.md` §6 |

Decisiones de los planes de las especificaciones 003, 004 y 005, tomadas el 15-11-2026 por sus responsables y anotadas aquí el 16-11-2026 por D. Soto. Lo marcado "por confirmar" lo está en el `research.md` de origen y sigue así.

Especificación 003 (`specs/003-publicar-oferta/research.md`), A. Bustos:

| Tema | Decisión | Alcance |
|---|---|---|
| P-24 · Área de servicio (D7) | Rectángulo Tomé–Lota: latitud de −37,15 a −36,50 y longitud de −73,25 a −72,85, bordes incluidos. Fuera de él, la API responde 422 y la PWA avisa antes de enviar | Provisional para E3. Los cuatro límites son aproximados y falta comprobarlos sobre OpenStreetMap (003, T025) |
| P-25 · Categorías (D8) | Catálogo de 7 filas en la migración `0003`: Alimentos y abarrotes; Frutas y verduras; Carnes, lácteos y congelados; Panadería y pastelería; Farmacias y cuidado personal; Hogar y limpieza; Otros | Provisional. Seis de los siete nombres son propuestas por confirmar; la exclusión de medicamentos con receta (RB-10) queda en manos del moderador |
| Cómo viaja la foto (D1) | En la misma solicitud `POST /ofertas`, como `multipart/form-data`; la API la valida y la sube al almacenamiento | Definitiva |
| Almacenamiento de fotos (D2, D3) | Disco local en desarrollo y en el CI; R2 en producción, elegido con `FOTOS_BACKEND`. En Vercel sin `FOTOS_BACKEND=r2` la API responde 503 en vez de guardar en el disco temporal | Definitiva |
| Consistencia entre foto y oferta (D4) | Se valida todo, se guarda la foto y después se insertan la oferta y su `EVENTO_EMISOR` en una transacción; si esta falla, se borra la foto. Si además falla ese borrado queda una foto sin oferta, que la purga deberá barrer | Definitiva; el barrido depende de RF-10 (C-15) |
| Nombre de la foto (D5) | Clave aleatoria de 128 bits, sin relación con la oferta ni con la cuenta. Precisa P-9 | Provisional para E3, como P-9 |
| Validación de la foto en el servidor (D6) | Máximo 500 KB (413 si lo supera) y tipo decidido por los bytes iniciales, JPEG o WebP (415 si es otro). El servidor no revisa EXIF: esa limpieza es del cliente | Definitiva |
| Reintento sin duplicar (D9) | El cliente genera el `id` de la oferta; repetir la publicación con el mismo `id` devuelve la oferta existente | Definitiva |
| Borrador (D10) | Vive en memoria mientras la página esté abierta, para sobrevivir al vencimiento de la sesión. Se pierde al recargar; el borrador sin conexión (RF-3 EX-3) sigue fuera | Definitiva para E3 |
| Mensajes de error (D11) | La API responde un texto en español de Chile que la PWA muestra tal cual | Definitiva |
| Precio (D12) | "Descripción o precio" es un solo texto de 1 a 140 caracteres; `precio_ref` queda nulo | Provisional: el tipo de `precio_ref` sigue por confirmar |
| Registros (D13) | La 003 no escribe en los logs la descripción, las coordenadas ni el id de la cuenta | Definitiva |

Especificación 004 (`specs/004-cola-aprobacion/research.md`), A. Ibacache:

| Tema | Decisión | Alcance |
|---|---|---|
| Rutas de la cola (D1) | `GET /moderacion/cola`, `POST /moderacion/ofertas/{id}/aprobar` y `POST /moderacion/ofertas/{id}/rechazar`, sin cuerpo. Reflejado en el §9.3 | Definitiva; `rechazar` recibiría un cuerpo si P-33 agrega motivo |
| Revisión única (D3, D4) | Una oferta se revisa una sola vez: si dos moderadores deciden a la vez gana el primero y el segundo recibe 409. Una oferta vencida no se revisa | Definitiva |
| Oferta propia (D5) | Un moderador puede revisar una oferta que publicó él mismo; queda registrado en `revisado_por` | Provisional para E3, **por confirmar** por el equipo |
| Fotos pendientes y rechazadas (D7) | La cola las muestra con la misma dirección pública que el mapa. Riesgo: siguen accesibles para quien conozca la clave hasta que exista la purga | Riesgo abierto; depende de P-3 y de P-9, y por incorporar al §12 con su exposición |
| Tope de la cola (D2) | 100 ofertas por respuesta, de la más antigua a la más nueva | Valor propuesto, no medido; **por confirmar** |

Siguen abiertas tras la 004: el aviso al moderador (P-32), sin el cual la mediana de 15 min de R-15 depende de que el moderador abra la cola, y el registro de auditoría (P-42).

Especificación 005 (`specs/005-mapa-lista/research.md`), C. Figueroa:

| Pregunta | Decisión | Alcance |
|---|---|---|
| P-37 | La posición viaja en el cuerpo de `POST /ofertas/cercanas` (`{lat, lon, radio_km}`), nunca en la URL, para que no quede en los registros de la API ni de Vercel | Definitiva |

Siguen abiertas entre las que bloquean especificaciones: los nombres definitivos de las categorías y la exclusión de medicamentos con receta (P-25), y el calendario de turnos de moderación (P-1).

Efectos sobre otras secciones, por reflejar al iterar: P-2 confirma RB-1 y el "quedan 21 h" de RF-7 tal como están en el SRS. El efecto de P-36 sobre R-13 (§12) quedó reflejado el 15-11-2026.

### 13.4 Decisión del 07-12-2026 sobre la ventana de RF-11

El PRD se contradecía: RF-11 hablaba de "los últimos 5 min" y de aceptar "pasados 10 min desde la primera", mientras RB-6 y RNF-S-2 fijaban una ventana deslizante de 10 min. Se adopta la ventana única de 10 min, que es la que ya usan la especificación 003 y la prueba TC-08 (20 POST → 3 aceptados y 17 HTTP 429).

| Tema | Decisión | Causa |
|---|---|---|
| Ventana de RF-11 | Máximo 3 publicaciones por cuenta en una ventana deslizante de 10 min. La cuarta recibe HTTP 429 con el tiempo restante; pasada la ventana desde la primera, se acepta | RB-6 y RNF-S-2 ya decían 10 min; la mención a 5 min era la única discrepancia y no tenía prueba asociada |

Las decisiones que bloqueaban las especificaciones de backlog quedaron en el §13.5; solo P-16 sigue como propuesta y no impide planificar.

### 13.5 Decisiones del 07-12-2026 sobre el control comunitario y la retención

Tomadas por D. Soto (PO) al cerrar el alcance. Cierran las preguntas que bloqueaban las especificaciones 008 y 009; donde el resto del PRD diga "por confirmar" sobre ellas, rige esta tabla.

| Pregunta | Decisión | Alcance |
|---|---|---|
| P-3 | Las ofertas pendientes y rechazadas se purgan a las 24 h, igual que las aprobadas, junto con su foto | Definitiva |
| P-4 | La oferta ocultada por reportes pasa al estado `oculta`, distinto de `rechazada`. Requiere una migración para ampliar el check de `estado` | Definitiva |
| P-12 | Las advertencias se cuentan en una ventana deslizante de 24 h | Definitiva |
| P-13 | La suspensión por advertencias dura 7 días y se levanta sola | Definitiva |
| P-14 | `evento_emisor` se retiene 90 días; la purga borra lo anterior | Definitiva |
| P-33 | Quien publica recibe el aviso en la app: al publicar, y al entrar o intentar publicar si tiene advertencias o suspensión. No hay vista "Mis ofertas" ni motivo de rechazo. Un rechazo del moderador no suma advertencia | Definitiva para el piloto, salvo la vista propia: **reabierta el 09-12-2026** (tabla de las especificaciones 010 a 012, abajo) |
| P-34 | Un reporte de contenido inapropiado oculta de inmediato, pero la suspensión de quien publicó espera la revisión de un moderador. RB-5 cambia en consecuencia | Definitiva |
| P-16 | Los cuatro umbrales siguen como propuesta de la Guía E2; no se adoptan formalmente y no bloquean la planificación | Sin cambio |

Decisiones del plan de la especificación 008 (`specs/008-reportes-control-cuenta/research.md`), integradas a `main` con el PR #26 el 09-12-2026. Precisan la tabla anterior; las tomó la sesión que implementó la 008 y las marcadas **Por confirmar** las tiene que ratificar el equipo.

| Tema | Decisión | Alcance |
|---|---|---|
| P-35 · Motivos mezclados | Una oferta ocultada por tres reportes suma advertencia si al menos uno no es "agotada" (2 "agotada" y 1 "spam" sí advierte). Un reporte de contenido inapropiado que el moderador desestimó no cuenta (RB-7; D5 y D8) | Cerrada el 09-12-2026 |
| Suspensión que aplica el moderador (D5) | 7 días, igual que la suspensión por advertencias (P-13). El PRD no fijaba otra duración | **Por confirmar** (equipo) |
| Reporte de contenido inapropiado desestimado (D5) | Al restaurar, deja de contar para el umbral de 3 y para la advertencia; la fila del reporte se conserva, para que la misma cuenta no vuelva a reportar. Si ese reporte fue el tercero, la advertencia ya registrada no se revierte, porque `evento_emisor` no guarda a qué oferta corresponde | Decisión de plan, con el límite declarado |
| Autorreporte (D4) | Una cuenta no reporta su propia oferta: 403 | Decisión de plan |
| Cuenta suspendida (D2) | Puede reportar: la suspensión es de la capacidad de publicar (RF-13), no de reportar | Decisión de plan |

Decisiones de las especificaciones 010 (solo RF-8), 011 y 012, integradas a `main` el 09-12-2026 con los PR #38, #39 y #40. Las tomaron las sesiones que las implementaron, sin ronda de clarificación con el equipo; las marcadas **Por confirmar** las tiene que ratificar el equipo.

| Tema | Decisión | Alcance |
|---|---|---|
| P-33 · Vista propia (012) | **Reabierta el 09-12-2026** a pedido de quien coordina el desarrollo (012, Contexto). Causa: con la decisión del 07-12-2026, quien publica no tenía cómo saber si su oferta seguía en revisión, se aprobó, se rechazó o se ocultó (012, Historia 1). Ahora hay vista "Mis publicaciones": `GET /cuenta/ofertas` devuelve las ofertas propias creadas hace menos de 25 h, en cualquier estado, con `en_revision` (oculta por contenido inapropiado y a la espera del moderador, P-34) y `vigente`, de la más reciente a la más antigua; acepta cuentas suspendidas (012 research D2 a D4). Lo demás de P-33 no cambia: no hay motivo de rechazo (el modelo no lo guarda) y el rechazo no suma advertencia. La pantalla `/mis-publicaciones` llegó a `main` con el rediseño (ADR-010, PR #42) | Decisión del 09-12-2026 |
| Datos que no muestra Mis publicaciones (012 D4) | Ni quién reportó ni quién moderó, ni el número ni los motivos de los reportes. Mostrar el conteo de reportes se puede agregar sin romper el contrato | Mostrar el conteo: **Por confirmar** (equipo) |
| Tope de Mis publicaciones (012 D5) | 100 ofertas por respuesta, sin paginación. Con RF-11 el máximo teórico en 25 h es 450 | Valor propuesto, no medido: **Por confirmar** |
| Índice por `oferta.user_id` (012 D7) | No hay migración. Sin índice, la consulta recorre la tabla; con el volumen esperado no debería notarse, pero no se ha medido. Si se adopta, va en una migración nueva compatible hacia atrás (ADR-009) | **Por confirmar** (012, T008) |
| RF-8 · Voto repetido y oferta no disponible (010 D3) | Voto repetido: 409 "Ya confirmaste esta oferta.", sin cambiar el contador, como el reporte duplicado de la 008. Oferta pendiente, rechazada, oculta o vencida: 404 "Esta oferta ya no está disponible.", el texto de la ficha (007 D4) | Decisión de plan |
| RF-8 · Autoconfirmación (010 D4) | Quien publicó no confirma su propia oferta: 403, como el autorreporte (008 D4). El PRD no lo decía | Supuesto, revisable sin cambiar el esquema |
| RF-8 · Cuenta suspendida (010 D4) | Puede confirmar: la suspensión es de la capacidad de publicar (RF-13), como en el reporte (008 D2) | Supuesto, revisable sin cambiar el esquema |
| RF-8 · Contador (010 D1 y D5) | No se guarda: es `count(*)` de `confirmacion`, sin migración. Se muestra solo en la ficha, con "N personas dicen que sigue disponible", y la advertencia "La disponibilidad no está garantizada" sigue visible (SRS §7.1). El mapa y la lista no lo muestran (la distinción visual es Could, §4.3) | Decisión de plan |
| Baja · Forma (011 D1 y D2) | `DELETE /auth/cuenta`, con sesión y la contraseña en el cuerpo; responde 204. Contraseña errada: 401 "La contraseña no es correcta.", sin borrar nada y con la sesión vigente. Que Vercel entregue el cuerpo de un `DELETE` a la función: si no lo hiciera, la API respondería 422 y no borraría nada | Forma: decisión de plan. Cuerpo del `DELETE` en Vercel: **Por confirmar** en producción |
| Baja · Qué borra (011 D3 y D5) | Físicamente y de inmediato: la cuenta, sus ofertas en cualquier estado, sus fotos (antes que las filas), sus reportes, sus confirmaciones y sus eventos. Si falla el borrado de una foto, la baja sigue y la purga la borra como huérfana a más tardar ~24,5 h después de su subida, lo que requiere que la purga corra en producción. Lo que un reporte de la cuenta ya causó (una oferta oculta, una advertencia) no se revierte | Decisión de plan |
| Baja · Quién puede (011 D6) | Cualquier cuenta con sesión, también suspendida o moderadora, aunque sea la última | Última moderadora y re-registro tras una suspensión: **Por confirmar** (P-44, P-45) |
| Baja · Respaldos (011 D5) | La baja no toca los respaldos de R2, que conservan la cuenta hasta 7 días (ADR-007) | **Por confirmar** (P-46) |

---

## 14. Hitos

| Hito | Semana | Alcance | Responsable | Fuente |
|---|---|---|---|---|
| Infraestructura, CI/CD y entornos | 10–11 (holgura 12) | Repositorio, pipelines, Vercel, Supabase, R2 | M. Figueroa | SRS Anexo D |
| Sprint 1 | 11–12 | Publicación, mapa y lista; E2 le suma el respaldo `pg_dump` y el ajuste de calidad de foto en iOS | A. Bustos | SRS Anexo D; E2 L7, L13 |
| Sprint 2 | 12–13 | Moderación, TTL y control por cuenta; la aprobación previa (RF-15) no estaba planificada en ningún sprint (P-19) | A. Bustos | SRS Anexo D |
| Pruebas y medición de RNF | 12–14 | k6, Lighthouse, cobertura, purga | A. Ibacache | SRS Anexo D |
| Turnos de aprobación definidos | antes de 13 | Mitigación de R-15 | Por asignar | E2 L12 |
| **MVP demostrable** | **13** | RF Must desplegados en producción | A. Bustos | SRS §9.2 |
| Validación de uso | 13 | 3–5 usuarios: T1 publicar, T2 encontrar "Farmacias" y abrir la ruta; SUS | A. Ibacache | SRS Anexo B.2, Anexo D |
| **E3 · Revisión crítica de diseño** | **14** | Software en ejecución; respuesta a las observaciones de E2; ≥ 2 iteraciones documentadas; medición de RNF; costo estimado frente a ejecutado | A. Ibacache | SRS §9.2; Enunciado §6 |
| Sprint 3 | 15–16 | Should (RF-6, RF-8, RF-12), correcciones e iteración | C. Figueroa | SRS Anexo D |
| Informe final y manuales | 15–17 | Redacción de E4, manuales de instalación y de usuario | M. Figueroa | SRS Anexo D |
| **E4 · Informe final** | **17** | Registro completo; 3 iteraciones; requisitos finales con cada cambio justificado respecto de E1 | M. Figueroa | SRS §9.2; Enunciado §6 |
| **E5 · Defensa y demo en vivo** | **17–18** | 15 min estrictos; flujo principal de extremo a extremo; plan de respaldo (entorno local) | D. Soto | SRS §9.2; Enunciado §6 |

Las semanas salen de la carta Gantt del SRS (Anexo D, Tabla 1), hecha antes de E2. La ruta crítica es E2 → sprints 1–2 → validación de uso → E3 → E4 → E5 (SRS §9.2).

### 14.1 Situación al 12-11-2026

- **E3 es el martes 17-11-2026** (fecha confirmada por D. Soto el 12-11-2026). Quedan 5 días, con el fin de semana incluido.
  - *Nota del 09-12-2026*: la fecha real de E3 queda **Por confirmar**. Este punto y `docs/plan-desarrollo.md` dicen 17-11-2026, pero `docs/e3/README.md` y la portada de la presentación (`docs/e3/presentacion/slides/portada.html`, integrada el 18-11-2026) dicen 19-11-2026. Ninguna fuente del repositorio lo zanja.
- No hay código en el repositorio. Los sprints 1 y 2 y el hito "MVP demostrable" de la tabla no se cumplieron en las semanas planificadas.
- La bitácora del SRS (Anexo C) fecha la semana 9 en el 08-10-2026; con E3 el 17-11, la numeración de semanas se corrió respecto de esa bitácora. Las fechas de E4 y E5 están **por confirmar**.
- La Ley 21.719 rige desde el 01-12-2026. La política de privacidad y los términos no tienen responsable ni fecha en la tabla.

Lo que la E3 evalúa y hoy falta (Enunciado §6; Rúbricas R3):

| Exigencia | Estado |
|---|---|
| Software en ejecución, aun parcial, con el flujo principal en vivo | Sin código |
| Historial del repositorio con contribución distribuida e integración continua | Un commit; sin CI |
| Cuadro de respuesta a cada observación de la revisión anterior | La comisión no ha entregado observaciones de E2; la corrección de E1 está registrada, con todas sus observaciones abiertas (§16.1) |
| Al menos dos iteraciones con disparador, alternativas, decisión y efecto verificado | C-1 y C-7 tienen efecto verificado por la PoC; falta escribir las alternativas consideradas |
| Medición de los RNF con objetivo, método y valor obtenido | Sin mediciones salvo las de la PoC (P-42) |
| Validación con usuarios representativos, no integrantes del equipo | Sin ejecutar; R-3 |
| Costo estimado frente a ejecutado y replanificación explícita | Por escribir |

### 14.2 Línea de corte para E3 (adoptada por el equipo el 12-11-2026; cierra P-29)

| Tramo | Contenido |
|---|---|
| Para el 17-11 | Flujo principal desplegado de extremo a extremo: registro e inicio de sesión mínimos (RF-14), foto comprimida y sin EXIF (RF-1), pin (RF-2), publicación `pendiente` (RF-3), aprobación mínima (RF-15), mapa (RF-4) y lista (RF-5). CI con lint y pruebas. ADR y resultados de la PoC en el repositorio (P-20). Respuesta a las observaciones de E1 que se alcancen a cerrar (§16.1), partiendo por el detalle de RF-14 |
| Comprometido después de E3 | RF-7, RF-9, RF-10 con purga y respaldo, RF-11, RF-13; medición completa de RNF; validación de uso con 3 a 5 usuarios si no alcanza a hacerse antes; política de privacidad publicada antes del 01-12-2026. **No ejecutado al 07-12-2026.** Los RF se construyeron entre el 07 y el 09-12-2026; el release se hizo el 09-12-2026 (PR #35); la medición, la validación y la política siguen pendientes (§14.4) |
| Candidatos a salir del MVP | Borrador sin conexión (RF-3 EX-3); RF-9 FA-1 si se elimina RB-5 (P-34) |

Sacar del MVP un RF Must es un cambio respecto del SRS y se anota en el §15 con su causa.

### 14.3 Asignación para E3 (acordada el 12-11-2026)

Reemplaza, hasta E3, a los responsables de sprint de la tabla del §14. Las especificaciones están en `specs/`.

| Trabajo | Responsable | Para cuándo |
|---|---|---|
| 001 · Cuentas y sesión (RF-14) | D. Soto | Integrada a `main` el 12-11-2026 |
| 002 · Captura de foto y ubicación (RF-1, RF-2) | J. San Martín | E3 |
| 003 · Publicar una oferta (RF-3) | A. Bustos | E3 |
| 004 · Cola de aprobación (RF-15) | A. Ibacache | E3 |
| 005 · Mapa y lista (RF-4, RF-5) | C. Figueroa | E3 |
| 006 · Despliegue e integración continua | M. Figueroa | E3 |
| Datos de prueba y catálogo provisional de categorías (`db/seeds/`, P-25) | A. Ibacache | Lo antes posible: destraba 003, 004 y 005 |
| Plan de pruebas y medición de los RNF críticos (P-42) | A. Ibacache | E3 |
| Validación con usuarios: protocolo y SUS (SRS Anexo B) | A. Ibacache, con D. Soto en el reclutamiento | Antes de E3 si se alcanza; si no, compromiso con fecha |
| ADR-001 a ADR-005 y resultados de la PoC en el repositorio (P-20) | C. Figueroa y A. Bustos | E3 |
| Turnos de moderación (R-15) | D. Soto | E3 |
| Presentación de E3 y respuesta a la corrección de E1 (§16.1) | D. Soto | E3 |
| Texto de los términos y de la política de privacidad | Por asignar | Antes del 01-12-2026 |

La 003 es la más pesada y depende de la 002; si se atrasa, es la que arriesga la demostración. J. San Martín apoya a A. Bustos al terminar la 002.

Condiciones no compensables del curso (Rúbricas): demostración en vivo del flujo principal en E5, los siete artefactos de diseño identificables en E4, y E4 y E5 con nota ≥ 4,0.

### 14.4 Alcance final y backlog al cierre (07-12-2026, actualizado el 09-12-2026)

Al 07-12-2026 el MVP Must del §4.2 tenía construidos 7 de sus 12 RF; los demás no se implementaron después de E3, que era el compromiso del §14.2. Ese día se escribieron cuatro especificaciones de backlog (007 a 010). Después:

- RF-7 (007) entró a `main` el 07-12-2026 (PR #22) y su recorrido en navegador el 08-12-2026 (PR #23), según la fecha de los commits de merge en hora de Chile. La versión anterior de esta sección decía 09-12-2026, que es la fecha en UTC.
- El 09-12-2026 se integraron la 008, con RF-9, RF-11 y RF-13 (PR #26), y la 009, con RF-10 y el respaldo RNF-D-2 (PR #28).
- El mismo 09-12-2026 se integraron la Historia 2 de la 010, con RF-8 (PR #38), la baja voluntaria de cuenta (011, PR #39) y la API de "Mis publicaciones" (012, PR #40). La corrida del CI de `main` tras el último (48250079898, commit `a9285db`) pasó 299 pruebas de la API, con 96 % de cobertura, y 177 de la PWA.

Con eso, **los 12 RF Must del §4.2 están construidos e integrados a `main`**, y también RF-8. Los 12 Must están además publicados en producción con el primer release (PR #35), y RF-8 con el segundo (PR #45). Construido no quiere decir validado: lo que falta está en las consecuencias de abajo. RF-6 y RF-12 se integraron a `main` el 09-12-2026 con el rediseño de ADR-010 (PR #42), construidos en el cliente, junto con las pantallas de perfil (`/cuenta`, con "Eliminar mi cuenta") y `/mis-publicaciones`; todo eso está en producción desde el segundo release (PR #45, 09-12-2026).

| Alcance | RF | Estado al 09-12-2026 | Especificación |
|---|---|---|---|
| Construido | RF-1, RF-2, RF-3, RF-4, RF-5, RF-14, RF-15 | Código en `main` y en producción desde el 17-11-2026. El registro de ese despliegue está en `main` desde el 09-12-2026 (PR #18). Quedan validaciones y mediciones sin evidencia | 001 a 006 |
| Construido | RF-7 | En `main` desde el 07-12-2026 (PR #22); recorrido en navegador integrado el 08-12-2026 (PR #23); en producción desde el release #35 (09-12-2026); sin probar en teléfonos (T012) | 007 |
| Construido | RF-9, RF-11, RF-13 | En `main` desde el 09-12-2026 (PR #26). El CI pasó 3 corridas seguidas (corrida 48232055767, 208 pruebas de la API). La revisión independiente encontró un interbloqueo entre reportes concurrentes, que se corrigió (008 research D3). En producción desde el release #35 (09-12-2026), con la `0004` aplicada en Supabase antes de integrarlo (`db/migrations/README.md`). Falta el recorrido en navegador (T018) | 008 |
| Construido | RF-10, RNF-D-2 | En `main` desde el 09-12-2026 (PR #28). CI con 235 pruebas de la API, ninguna omitida, y el paso de respaldo y restauración en verde (009 quickstart §6). En producción desde el release #35: la primera purga, a mano, borró 7 ofertas vencidas y sus 7 fotos (ejecución 48236956631; 009 quickstart §6). El respaldo corre en producción desde el 10-12-2026: la copia sube y la retención de 7 días funciona (009 quickstart §6). Falta validar una copia real (4.3 a 4.6) | 009 |
| Construido (Should) | RF-8 | En `main` desde el 09-12-2026 (PR #38): API y botón "Sigue disponible" en la ficha. CI del PR con 23 pruebas en `test_confirmaciones.py` (corrida 48248817474). El rediseño (PR #42) le dio una interfaz nueva; su recorrido en local registra "Sigue disponible" sin sesión, ingreso, vuelta a la ficha y contador en 1 (ADR-010, "Efecto verificado"). T008 sigue sin marcar. En producción desde el segundo release (PR #45, 09-12-2026) | 010 |
| Construido (Should) | RF-6, RF-12 | En `main` desde el 09-12-2026 con el rediseño de ADR-010 (PR #42, merge `4409c82`), en el cliente: el radio (1, 3, 5 o 10 km) va en la consulta a la API; la categoría y el texto se filtran sobre lo que devuelve. Según el PR #42 y ADR-010: ESLint y `tsc` sin errores, Vitest 258 de 258 y build correcto. El hook `useOfertasCercanas`, que lleva el radio a la API, no tiene prueba propia: el proyecto no tiene jsdom. En producción desde el segundo release (PR #45, 09-12-2026). El sprint 3 del SRS no se ejecutó como tal | 010 (solo como referencia); ADR-010 |
| Construido (fuera de los RF) | Baja voluntaria de cuenta (SRS §5.3) | API en `main` desde el 09-12-2026 (PR #39): `DELETE /auth/cuenta`. CI del PR con 22 pruebas en `test_baja_cuenta.py` (corrida 48247279174). La pantalla `/cuenta` llegó a `main` con el rediseño (ADR-010, PR #42). El PR #42 registra un recorrido en local a 375 px con una cuenta creada para la prueba: con contraseña errada conserva la sesión y con la correcta la cuenta desaparece de la base; no se probó el 503 cuando falla R2. T014 sigue sin marcar. En producción desde el segundo release (PR #45, 09-12-2026) | 011 |
| Construido (fuera de los RF) | Mis publicaciones (P-33, reabierta) | API en `main` desde el 09-12-2026 (PR #40): `GET /cuenta/ofertas`. CI del PR con 17 pruebas en `test_mis_ofertas.py` (corrida 48248415461). La pantalla `/mis-publicaciones` llegó a `main` con el rediseño (ADR-010, PR #42). El PR #42 registra un recorrido en local a 375 px con las ofertas del seed (ADR-010, "Efecto verificado"); T007 sigue sin marcar. En producción desde el segundo release (PR #45, 09-12-2026) | 012 |

Consecuencias que el informe de E4 debe declarar:

- **Producción tiene lo integrado a `main` hasta el PR #44.** Desde ADR-009 (PR #24, integrado a `main` el 09-12-2026 con estado "Propuesta"), producción se publica desde la rama `production` con un pull request de release que integra el dueño de la cuenta de Vercel (C-19). El primer release (PR #35, con la 007, la 008, la 009 y la PWA instalable) se integró el 09-12-2026 a las 05:32:33 UTC, y a las 05:33:29 UTC la API ya respondía con el código nuevo (006 quickstart, registro). `production` quedó en `33d9bfa` (`git ls-remote`). El segundo release (PR #45) se integró el 09-12-2026 a las 08:15:16 UTC, con merge `a67df86`, y trae los PR #37 a #44. Sus despliegues automáticos fallaron en los dos proyectos con "Deployment rate limited — retry in 24 hours", por el cupo diario de Vercel Hobby, y producción siguió sirviendo `33d9bfa` sin caerse. Cerca de las 20:51 UTC se relanzaron a mano con la API de Vercel sobre `a67df86`; a las 20:52:20 UTC la API respondía con el código nuevo. No trajo migraciones: la `0005` sigue libre. La prueba de humo posterior dio las respuestas esperadas, y la PWA publicada usa la paleta de ADR-010 (`theme-color` `#0f1d14`) (006 quickstart, registro).
- La migración `0004` de la 008 se aplicó en Supabase el 09-12-2026 con `psql` por el pooler, antes de integrar el release; una consulta posterior confirmó `oculta` en el check de `oferta.estado` y las columnas `n_reportes`, `revision_pendiente` e `inapropiado_desestimado` (`db/migrations/README.md`).
- La purga corre en producción. La primera ejecución, a mano tras el release, borró 7 ofertas vencidas y sus 7 fotos, y después `oferta` quedó sin filas (ejecución 48236956631; 009 quickstart §6). La primera ejecución programada y el `CRON_SECRET` del cron diario de Vercel: **Por confirmar**.
- **El respaldo horario (RNF-D-2) corre en producción desde el 10-12-2026**: la copia sube al bucket privado de R2 y la retención de 7 días funciona (009 quickstart §6). Antes de esa fecha, si faltaban todos los secretos, el workflow lo omitía con un aviso en vez de fallar (PR #37). Falta el `pg_restore --list` de una copia real, y medir el RTO, los minutos por ejecución y las 168 copias (009 quickstart §6; T026).
- La 008 no se ha recorrido en un navegador (T018 de su `tasks.md`).
- La PWA es instalable desde el 09-12-2026 (PR #30): manifiesto con íconos y un service worker que solo precachea el shell. No se probó en teléfonos ni en Safari iOS.
- Hay datos sintéticos en `db/seeds/demo.sql` (PR #31), solo para la base local. Sus 20 ofertas aprobadas se reparten en Concepción centro (8), el Barrio Universitario (6), Talcahuano centro (4) y Las Higueras, en Talcahuano (2) (`db/seeds/README.md`). El §8.5 y el SRS §5.1 dicen "alrededor del Campus Concepción". La diferencia es deliberada, para mostrar el filtro por radio en la demostración, y queda registrada aquí. Las 150 ofertas de la prueba de carga (RNF-R-1) siguen sin existir.
- La validación con usuarios no se ejecutó; no se puede presentar como resultado.
- La política de privacidad sigue sin texto definitivo en `main` (`apps/web/src/paginas/Privacidad.tsx` muestra "Texto por redactar"). Su texto está en el PR #25, sin integrar, y la Ley 21.719 rige desde el 01-12-2026.
- La baja de cuenta que promete el SRS §5.3 existe en la API desde el 09-12-2026 (`DELETE /auth/cuenta`, 011, PR #39), y su pantalla (`/cuenta`) está en `main` desde el rediseño (ADR-010, PR #42). Las dos están en producción desde el segundo release (PR #45, 09-12-2026), aunque siguen por confirmar la última cuenta moderadora (P-44), el re-registro tras una suspensión (P-45) y los respaldos que conservan la cuenta 7 días (P-46). P-31 sigue abierta en verificación de correo y recuperación de contraseña.
- RF-8, la baja y Mis publicaciones entraron a `main` después de la versión 0.4 de este PRD y no tienen migración. Lo mismo el rediseño de la PWA (PR #42, ADR-010), con RF-6, RF-12, las pantallas `/cuenta` y `/mis-publicaciones`, el "Sigue disponible" rediseñado y la identidad visual nueva. Todo se publicó con el segundo release (PR #45, 09-12-2026). La prueba de humo fue sin sesión: falta el recorrido con sesión en un navegador (confirmar, baja y Mis publicaciones) y en teléfonos.
- Desde el PR #44, Vercel despliega solo la rama `production`, para no agotar el cupo diario de Vercel Hobby. Si un release vuelve a quedar limitado ("Deployment rate limited"), se relanza con la API de Vercel (`create_deployment`) o desde su panel, sin otro pull request (006 quickstart, registro).
- Las capturas de E2 y `docs/mockups/` ya no muestran el aspecto actual de la PWA (ADR-010, "Consecuencias"). Las capturas del rediseño, 30 pantallas a 375 px, están en `docs/capturas/2026-12-09-rebranding/`.
- La prueba del hook `useOfertasCercanas` (consulta con el radio elegido) está pendiente: el proyecto no tiene jsdom para probar hooks de React. P-16 queda como propuesta y no bloquea.

---

## 15. Registro de cambios respecto del SRS de E1

La E4 exige presentar los requisitos finales y justificar cada cambio respecto de E1 con su causa (Rúbricas R4-C2). La E3 y la E4 piden además iteraciones con disparador, alternativas, decisión y efecto verificado (Enunciado §4.2.2); las columnas de este registro sirven de base para ellas.

| # | Cambio | E1 decía | Ahora | Disparador (evidencia) | Efecto verificado | Fuente | Pendiente |
|---|---|---|---|---|---|---|---|
| C-1 | Base de datos | Neon PostgreSQL (Free, 1 GB) | Supabase PostgreSQL + PostGIS (ADR-001) | Dimensionamiento: ~111 CU-h/mes estimadas frente a 100 gratuitas; la BD nunca se suspende con una consulta cada ~34 s (R-12) | PoC: egress 0,64 GB/mes (13 %); primera respuesta p95 2,36 s | SRS §2.3; E2 L3, L7 | Actualizar SRS §2.3, §4, §5.3, §7.4, §9.3, REF-8 |
| C-2 | Respaldos | Restauración instantánea de 6 h de Neon | `pg_dump` horario a un bucket privado de R2 (Supabase Free no respalda), solo de `usuario`, `evento_emisor` y `categoria` (ADR-007) | Consecuencia de C-1. El alcance, por P-38: un respaldo completo de 7 días incumplía la purga ≤ 25 h | Job construido (009, PR #28). En el CI, la copia trae solo las tres tablas y se restaura desde las migraciones (009 quickstart §6). Desde el 10-12-2026 corre en producción, con la copia subiendo y la retención de 7 días funcionando. RTO en producción **Por confirmar** | E2 L10, L11; ADR-001; ADR-007 | Cronometrar la restauración en producción y validar una copia real (009, T026) |
| C-3 | Pausa del proveedor | — | Supabase pausa tras 7 días de baja actividad; el job de purga y respaldo mantiene actividad (R-13) | Consecuencia de C-1 | — | Guía E2 pregunta 2 | — |
| C-4 | Restricción de costo | "Exactamente US$ 0"; excluía alternativas | El costo se puntúa (25 %, escala a 12 meses) (ADR-002) | Excluir por costo dejaba fuera a ALT-2 sin compararla | Matriz y sensibilidad de E2 | E2 L5; Guía E2 C4 | Actualizar SRS §2.6 |
| C-5 | Mapa sin cuenta | Explorador "usuario registrado / lector"; autenticación para todo | El mapa, la lista y la ficha se ven sin cuenta; la cuenta se pide para publicar, confirmar y reportar (ADR-003) | R-9 (fricción del registro) | — | Guía E2 C1, C6 | Perfiles (SRS §2.4); RNF-S-6, después de E3 |
| C-6 | ALT-4 | Monolito en VPS de US$ 6–12/mes | Evaluada en Oracle Always Free (ADR-004); queda como plan B (4,15) | Compararla con un VPS pagado no era justo | Subió a rival más cercana | E2 L4; Guía E2 C3 | — |
| C-7 | Foto | WebP < 250 KB; máx. 1280×720 | ≤ 500 KB; WebP en Android, JPEG en iPhone; lado mayor ≤ 1280 px (ADR-005) | iPhone no genera WebP en el navegador | PoC: JPEG de 298–354 KB; 860 ms en el peor caso | E2 L1, L7 | RF-1, RNF-R-2, R-8; dimensionamiento de fotos (75 MB en el pico) |
| C-8 | Aprobación previa | La oferta queda activa al publicarse | Nace `pendiente`; un USUARIO con rol `moderador` la aprueba; el mapa solo muestra `aprobada`. RF-3 "visible en ≤ 5 s" se cuenta desde la aprobación | Datos de terceros en fotos (rostros, patentes) y spam; restricción legal (T3) | — | E2 L2, L11; Guía E2 | Nuevo RF-15 (P-19); P-1 a P-4; R-15 |
| C-9 | RB-7 | Toda oferta ocultada por reportes suma advertencia | Los reportes "agotada" ocultan pero no advierten | Agotarse es mala suerte de horario, no spam | — | E2 L12; Guía E2 C6 | Confirmar y reflejar en el SRS (P-17) |
| C-10 | Registro de riesgos | R-1 a R-12 | R-12 cerrado; nuevos R-13, R-14, R-15; R-3 sube a 6; R-2 baja a 4; R-4 baja a 3; R-1 baja a 4 | C-1, C-8 y PoC | — | E2 L12; Guía E2 C6 | Actualizar SRS §12 |
| C-11 | Moderador | "Moderador Comunitario Pasivo" que confirma y reporta | Además aprueba o rechaza; es un USUARIO con rol | C-8 | — | Guía E2 C2 | P-1 |
| C-12 | Modelo de datos | Tabla relacional (SRS §5.1); `Reporte` y `Confirmacion` con `id` propio y (oferta_id, user_id) único | MER de Chen; `USUARIO.rol`; `OFERTA.estado` con pendiente/aprobada/rechazada; relación `aprueba` con `revisado_at`; PK compuesta en `reporte` y `confirmacion`; `EVENTO_EMISOR` como entidad débil | C-8 y revisión de E2 | — | E2 L2; Guía E2 C2 | — (P-4 y P-14 cerradas en §13.5) |
| C-13 | Población | Estudiantes y transeúntes del centro y del campus, ~25.000 | Jóvenes de 17 a 30 años del Gran Concepción, ~25.000 | — | — | Guía E2 C1 | P-5 |
| C-14 | Caché de borde | Caché de 30–60 s en la consulta geográfica (mitigación de R-12) | Las respuestas con ofertas no usan caché; el mapa se refresca al volver a la aplicación y con un botón (ADR-006) | Rompía los ≤ 5 s de RF-3 y el ocultamiento inmediato de RF-9 (P-36). La PoC ya había medido el egress sin caché: 0,64 GB/mes (13 %) | — | ADR-006; PRD §13.3 | Actualizar SRS §12 (R-12) |
| C-15 | Purga y respaldo fuera de la demostración de E3 | RF-10 es Must y entraba al MVP demostrable de la semana 13; el respaldo se sumó al sprint 1 en E2 (§14) | La purga (RF-10) y el `pg_dump` (RNF-D-2) no llegan a E3 y quedan comprometidos para después (§14.2). Las consultas públicas sí excluyen lo vencido a las 24 h, pero nada borra físicamente las ofertas ni sus fotos: hasta que exista la purga no se cumple el límite de 25 h | Al 12-11-2026 no había código y quedaban 5 días (§14.1). La purga exige un endpoint, el borrado de las fotos en R2 y un workflow horario: una especificación propia que no cabía antes de E3 | CI del PR #28: 235 pruebas de la API, ninguna omitida (009 quickstart §6). En producción, tras el release #35, la primera purga (a mano) borró 7 ofertas vencidas y sus 7 fotos (ejecución 48236956631) | PRD §14.2; `specs/006-despliegue-ci/research.md`, D1; `specs/009-purga-respaldo/quickstart.md` §6; constitución IV y VI | Purga implementada (PR #28) y en producción desde el 09-12-2026 (release #35); primera ejecución programada **Por confirmar**. El respaldo corre desde el 10-12-2026, con el bucket privado de R2 y sus secretos cargados (009 quickstart §6); falta validar una copia real (009, T026) |
| C-16 | Ventana del límite de publicaciones | RF-11 hablaba de "los últimos 5 min" y RB-6 y RNF-S-2, de "10 min" | Ventana deslizante única de 10 min (RF-11; §13.4) | Contradicción interna del PRD; RB-6, RNF-S-2, la 003 y TC-08 ya usaban 10 min | — | PRD §5, §13.4 | Actualizar el SRS §3.2 y §6 si se reabre |
| C-17 | Alcance final del MVP | 12 RF Must (11 de E1 más RF-15 de E2) desplegados y validados antes de E3 | Los 12 RF Must construidos e integrados a `main`, pero no antes de E3: 7 al 07-12-2026; RF-7 el 07-12-2026 (007, PR #22); RF-9, RF-11 y RF-13 el 09-12-2026 (008, PR #26), y RF-10 con RNF-D-2 el mismo día (009, PR #28). Publicados en producción con el primer release (PR #35, 09-12-2026). Ninguno validado con usuarios | E3 cerró con la línea de corte del §14.2 y el tiempo posterior no alcanzó (C-15) | — | PRD §14.2, §14.4; `specs/README.md` | RF-9, RF-10, RF-11, RF-13 y RNF-D-2 salen del backlog; la `0004` se aplicó y el release se hizo el 09-12-2026 (PR #35). El bucket de respaldos y sus secretos quedaron cargados el 10-12-2026: la copia sube y la retención funciona; falta validar una copia real, recorrer la 008 en un navegador (T018) y validar con usuarios; declararlo en E4 y E5. De la 010 (Should), RF-8, RF-6 y RF-12 se integraron y se publicaron el 09-12-2026 con el segundo release, PR #45 (C-20) |
| C-18 | Control comunitario y retención | El SRS no definía el estado de la oferta ocultada, la ventana ni la duración de la suspensión, la retención de eventos ni la purga de pendientes y rechazadas; RB-5 suspendía con dos reportes de contenido inapropiado | Estado `oculta` (P-4); advertencias en ventana deslizante de 24 h (P-12); suspensión de 7 días (P-13); `evento_emisor` retenido 90 días (P-14); pendientes y rechazadas purgadas a las 24 h (P-3); purga cada 30 min (P-39); un reporte de contenido inapropiado oculta de inmediato, pero la suspensión la decide un moderador (P-34, RB-5); el aviso a quien publica es en la app y el rechazo no suma advertencia (P-33; la vista propia se reabrió el 09-12-2026, C-22) | Preguntas abiertas de la Guía E2 que bloqueaban las especificaciones 008 y 009; la minimización de la Ley 21.719 exige una retención acotada | — | PRD §13.5; Guía E2 C2, C5, C6; constitución II y VI | Actualizar el SRS §3.2, §5.1 y §6; migración 0004 escrita e integrada (PR #26) y aplicada en Supabase el 09-12-2026, antes del release #35 (`db/migrations/README.md`) |
| C-19 | Publicación a producción | — (el SRS no definía el flujo de despliegue; RNF-P-3 del PRD: ≤ 5 min desde el merge a `main`) | Producción se publica desde la rama `production`. Un release es un pull request `main → production` que integra el dueño de la cuenta de Vercel; las migraciones se acumulan en `main` y se aplican en el release, y deben ser compatibles hacia atrás. RNF-P-3 se cuenta desde el merge a `production` (ADR-009) | El 17-11-2026 Vercel Hobby bloqueó el despliegue del pull request #18 porque su autor no es el dueño de la cuenta: con el repositorio privado (P-21), solo se despliegan sus commits (006, research D13) | Rama de producción cambiada en los dos proyectos de Vercel el 18-11-2026. Primer release el 09-12-2026 (PR #35): la API servía el código nuevo unos 56 s después del merge, cota superior de una sola muestra. Segundo release (PR #45) el mismo día: Vercel limitó los despliegues automáticos por su cupo diario y se relanzaron a mano cerca de las 20:51 UTC, así que no sirve como muestra (006 quickstart, registro) | ADR-009; `db/migrations/README.md`; `specs/006-despliegue-ci/quickstart.md` | Medir RNF-P-3 con tres muestras de despliegues automáticos (006, T017); actualizar FR-008 de la 006 y `docs/plan-desarrollo.md` §1.5 |
| C-20 | Alcance de los Should | RF-6, RF-8 y RF-12 en el sprint 3, semanas 15 y 16 (SRS Anexo D), en la API y la PWA | RF-8 construido e integrado a `main` el 09-12-2026 (010, PR #38), con sus supuestos de plan (§13.5). RF-6 y RF-12 construidos en el cliente con el rediseño de ADR-010, integrado a `main` el 09-12-2026 (PR #42) | El sprint 3 no se ejecutó (C-17). La 010 se acotó a RF-8 para no chocar con el rediseño, que ya cambia el mapa, la lista y la ficha (010, "Alcance del plan"; research D2) | CI del PR #38: 23 pruebas en `test_confirmaciones.py` (corrida 48248817474). RF-6 y RF-12: Vitest 258 de 258 en el PR #42, con pruebas de filtros y búsqueda (ADR-010, "Efecto verificado") | 010 spec y research; PR #38 y #42; ADR-010 | Marcar el recorrido (010, T008); probar el hook `useOfertasCercanas` (sin jsdom); recorrer con sesión en producción y en teléfonos |
| C-21 | Baja voluntaria de cuenta | SRS §5.3 promete la baja de cuenta; el MVP no la construía (§14.4, versión 0.4) | `DELETE /auth/cuenta` con la contraseña: borra física e inmediatamente la cuenta, sus ofertas con sus fotos, sus reportes, sus confirmaciones y sus eventos. La pantalla de perfil, `/cuenta`, llegó con el rediseño (ADR-010, PR #42) | La Ley 21.719, vigente desde el 01-12-2026, da el derecho de supresión, y el §8.4 declaraba un plazo ("hasta la baja voluntaria") que el sistema no podía cumplir (011, Historia 1) | CI del PR #39: 22 pruebas en `test_baja_cuenta.py` (corrida 48247279174). Recorrido en local a 375 px en el PR #42; sin probar el 503 cuando falla R2 | 011 spec y research; PR #39 y #42 | P-44, P-45 y P-46; cuerpo del `DELETE` en Vercel por confirmar; marcar el recorrido (011, T014); recorrer con sesión en producción |
| C-22 | Vista de las propias publicaciones (P-33) | RB-7 dice "se notifica" sin canal; C-18 (07-12-2026) fijó solo el aviso en la app, sin vista propia | `GET /cuenta/ofertas`: las ofertas propias de menos de 25 h, en cualquier estado, con `en_revision` y `vigente`. Sin motivo de rechazo; el rechazo sigue sin advertir. La pantalla `/mis-publicaciones` llegó con el rediseño (ADR-010, PR #42) | P-33 se reabrió el 09-12-2026: quien publica no tenía cómo saber si su oferta se aprobó, se rechazó o se ocultó (012, Historia 1; §13.5) | CI del PR #40: 17 pruebas en `test_mis_ofertas.py` (corrida 48248415461) | 012 spec y research; PR #40; §13.5 | Tope de 100 e índice por `user_id` por confirmar (012 D5 y D7); marcar el recorrido (012, T007); recorrer con sesión en producción |
| C-23 | Identidad visual y flujo de la PWA | E2 mostró el aspecto de los mockups de Google Stitch (ADR-008): primario rojo ladrillo, Inter y el glifo "Radar" de Lucide | Paleta nueva con los mismos tokens (tinta `#0f1d14`, lima `#c6f135`, coral `#d6391a` para las ofertas), Bricolage Grotesque en títulos y marca propia; publicar en tres pasos; ingresar vuelve a la pantalla de origen; chips en el mapa; RF-6 y RF-12 en el cliente; pantallas `/cuenta` y `/mis-publicaciones`. Integrado a `main` el 09-12-2026 (PR #42, merge `4409c82`) y publicado con el segundo release (PR #45, 09-12-2026). ADR-010 sigue en "Propuesta" y quién decide está **Por confirmar (equipo)** | Pedido del equipo del 09-12-2026 de renovar la identidad y mejorar el flujo: el flujo de publicar no mostraba el paso, el mapa apilaba avisos y el registro siempre volvía al mapa. No hay medición con usuarios detrás (ADR-010, "Contexto" y "Disparador") | Contraste calculado con WCAG 2.1: el par más bajo es blanco sobre coral, 4,71:1 (cumple 4,5:1). Vitest 258 de 258 y build correcto; el JavaScript pasa de 129,61 a 146,20 kB gzip y el CSS de 12,29 a 16,95 kB gzip, más 41,34 kB de la fuente. Recorrido en local a 375 px (ADR-010, "Efecto verificado"; PR #42) | ADR-010; PR #42; `docs/capturas/2026-12-09-rebranding/` | Que el equipo decida ADR-010; validar el flujo con 3 a 5 usuarios con esta versión; probar el hook `useOfertasCercanas` (sin jsdom); reemplazar las capturas de E2 y `docs/mockups/`, que ya no reflejan el aspecto |

Cambios que no son de diseño pero sí de cifras: la contingencia de ~US$ 12/mes (Neon Launch) del SRS §7.4 y §9.3 quedó obsoleta; el escenario de pago ahora es Supabase Pro a US$ 25/mes (Guía E2 pregunta 1).

---

## 16. Observaciones recibidas y su respuesta

### 16.1 Corrección de E1 (SRS)

Texto de la corrección entregado por D. Soto el 12-11-2026. Los criterios C1 a C8 son los de la rúbrica R1; no se recibió observación para C5. La columna "Estado" refleja lo que hay en el repositorio a esa fecha; ninguna acción se da por hecha sin evidencia.

| Criterio | Observación (resumen) | Estado al 12-11-2026 | Acción pendiente | Relacionado |
|---|---|---|---|---|
| C1 · Problema | La evidencia es indirecta: no mide cuántas rebajas quedan sin publicar ni cuánto pierden los consumidores. EV-3 y EV-4 siguen como hipótesis | Abierta. Los resultados de la encuesta y la observación no están en los documentos | Incorporar los resultados si existen; si no se ejecutaron, declararlo y decidir si se hacen antes de E4 | P-18; §1.3 |
| C1 · Problema | Los componentes 1 (falta de repositorio georreferenciado) y 3 (falta de caducidad automática) describen la ausencia de la solución, no el problema | Abierta. El §1.2 los repite tal como están en el SRS | Reformularlos como partes del problema (por ejemplo: la información no llega a quien está cerca; la que circula queda obsoleta sin que nadie lo note). Redacción **por confirmar** con el equipo | §1.2 |
| C2 · Delimitación | El dimensionamiento se apoya en supuestos sin fuente: ~25.000 personas "por verificar", 2 % de adopción, DAU/MAU 0,2 y 0,5 publicaciones por usuario | Abierta. E2 mantuvo los cuatro supuestos | Respaldar la población con el anuario de matrícula que el SRS comprometió; respaldar las tasas con referencias o con la validación de uso, y recalcular la cadena | P-5, P-18; §2.3 |
| C3 · RF | RF-13 y RF-14 son Must y no tienen bloque de detalle | Abierta | Escribir el detalle (actores, precondiciones, flujo, alternos, criterios) de RF-13 y RF-14, y el de RF-15 | P-30, P-31 |
| C4 · RNF | Los umbrales necesitan justificación explícita: referencia o vínculo con el calendario de demostraciones. El texto recibido no dice a qué umbrales se refiere | Abierta. **Por confirmar** qué umbrales señala la corrección completa | Identificar los umbrales observados y agregar su justificación en el §6 | P-42; §6 |
| C6 · Legal | La enumeración de derechos del titular omite la portabilidad | Abierta | Definir el procedimiento de portabilidad y el correo de contacto | P-27; §11 |
| C6 · Legal | No hay plazo de eliminación para cuentas inactivas | Abierta. El §8.4 dice "mientras estén activas o hasta la baja voluntaria" | Fijar el plazo de inactividad y el procedimiento de borrado | P-43; §8.4 |
| C7 · Planificación | Incoherencia temporal: la Gantt ubica el levantamiento en las semanas 3 a 5; SRS §2.3 y el Anexo A lo planifican para octubre (semanas 9 a 10) | Abierta | Corregir la Gantt al replanificar | §14.1; P-18 |
| C7 · Planificación | El valor hora de $15.000 es un supuesto "por respaldar" | Abierta | Citar una fuente de remuneraciones | P-7 |
| C8 · Estructura | Las tablas del cuerpo no tienen número ni título; el Anexo E remite a un Anexo H que no existe; revisar inconsistencias | Abierta. Aplica al SRS; el informe final (E4) debe evitarlo | Numerar y titular las tablas en E4; corregir la referencia al anexo | E4 |

### 16.2 Observaciones de la comisión en E2

Al 12-11-2026 la comisión no ha entregado observaciones de E2 (informado por D. Soto). No hay nada que responder todavía; si llegan antes de E3, se registran aquí con su acción y fundamentación, porque la E3 pide ese cuadro (Enunciado §6, E3; Rúbricas R3-C1). Mientras tanto, la respuesta a la revisión anterior se apoya en la corrección de E1 (§16.1).
