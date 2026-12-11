#import "../e4.typ": *

#pagebreak()

#heading(level: 1, numbering: none)[Anexos] <anexos>

#guia(
  criterio: [C4, C7, C10 y C12.],
  exige: [Bitácora de decisiones de diseño, registros de restricciones y riesgos, instrumentos y datos de las instancias de validación, manuales y declaración de uso de IA generativa (enunciado §6, E4). La bitácora semanal del equipo también se adjunta en E4 (§8.2).],
)



// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo A · Tabla de correspondencia con la definición ABET] <anexo-abet>

#guia(
  criterio: [C12 · 3 % (KPI 3.1, 3.3). Destacado: tabla «completa y exacta, con localización verificable de cada elemento». En desarrollo si «remite a secciones que no contienen lo que declaran».],
  exige: [La rúbrica la llama «Anexo F.2», pero no hay formato oficial: el formato lo define el equipo. Se arma con la definición pública de ABET (criterios 2025–2026: definición de _engineering design_, Student Outcome 2 y Criterio 5).],
  fuentes: [@abet-2025; las citas en inglés son textuales. Completar «Evidencia concreta» con la tabla, figura o medición exacta, no solo la sección.],
)

La tabla relaciona cada elemento de la definición de diseño de ingeniería de ABET con la sección del informe que lo evidencia. Se basa en los criterios de acreditación 2025–2026 @abet-2025: la definición de _engineering design_, el Student Outcome 2 y el Criterio 5. Los siete artefactos del enunciado §4.1 se localizan en @tab-artefactos.

#v(6pt)

#tabla([Correspondencia del informe con la definición ABET de diseño de ingeniería])[
  #data-table(
    columns: (22%, 30%, 14%, 34%),
    header: ([Elemento ABET], [Texto de referencia @abet-2025], [Sección], [Evidencia concreta]),
    [Satisfacer necesidades y especificaciones], [«a process of devising a system, component, or process to meet desired needs and specifications within constraints»], [@problema-evidencia, @rf-finales, @rnf-finales], [Requisitos finales en @tab-rf y @tab-rnf; veredicto por objetivo en @tab-cumplimiento (12 de 12 RF Must en producción, @tab-alcance)],
    [Dentro de restricciones], [«within constraints»; ejemplos: _cost, schedule, legal considerations, usability, maintainability_…], [@restricciones], [Registro final en @tab-restricciones; su evolución desde E1 en @tab-evol-restricciones (Anexo C)],
    [Proceso iterativo y de toma de decisiones], [«an iterative, creative, decision-making process»], [@iteraciones, @matriz], [Iteraciones con disparador, alternativas, decisión y efecto verificado en @tab-iteraciones; bitácora ADR-001 a ADR-010 en @tab-adr (Anexo B)],
    [Aplicación de ciencias básicas, matemática y ciencias de la ingeniería], [«the basic sciences, mathematics, and engineering sciences are applied to convert resources into solutions»], [@ciencia-1, @ciencia-2], [CI-1, Haversine contra `ST_Distance`: error máximo 0,20 % con meta ≤ 0,5 %; CI-2, Argon2id y JWT: 15 de 15 pruebas],
    [Identificar oportunidades], [Actividad del proceso de diseño], [@problema-evidencia, @estado-arte], [Caso del problema con fuentes y mapa de partes interesadas (@partes-interesadas); EV-3 y EV-4 siguen como hipótesis],
    [Desarrollar requisitos], [Actividad del proceso de diseño], [@rf-finales, @rnf-finales, @evolucion], [@tab-rf, @tab-rnf y @tab-evolucion, con cada cambio C-1 a C-19 respecto de E1 y su causa],
    [Análisis y síntesis], [Actividad del proceso de diseño], [@arquitectura, @dimensionamiento], [Modelos C4 y de secuencia en @arquitectura; dimensionamiento del piloto en @tab-dimensionamiento; componentes construidos en @tab-componentes],
    [Generar múltiples soluciones], [Actividad del proceso de diseño], [@alternativas], [Cuatro alternativas descritas al mismo nivel: ALT-1 a ALT-4 (E2; ADR-004)],
    [Evaluar soluciones frente a los requisitos], [Actividad del proceso de diseño], [@matriz, @medicion-rnf], [Matriz ponderada con pesos justificados (ADR-002): ALT-1 4,35 frente a ALT-4 4,15 (ADR-004); RNF medidos en @tab-medicion-rnf],
    [Considerar riesgos], [Actividad del proceso de diseño], [@riesgos], [Registro vigente en @tab-riesgos; evolución E1 → E4 en @tab-evol-riesgos (Anexo C)],
    [Asumir intercambios], [Actividad del proceso de diseño], [@intercambios], [Intercambios «se sacrificó X para obtener Y, por la restricción Z» en @tab-intercambios],
    [Salud pública, seguridad y bienestar], [Student Outcome 2: «with consideration of public health, safety, and welfare»], [@factores, @etica], [@tab-factores; datos personales tratados en @tab-datos-personales (Ley 21.719)],
    [Factores globales, culturales, sociales, ambientales y económicos], [Student Outcome 2: «global, cultural, social, environmental, and economic factors»], [@factores, @costo-beneficio], [@tab-factores; presupuesto en @tab-presupuesto-rol y @tab-presupuesto-item],
    [Estándares de ingeniería y restricciones múltiples], [Criterio 5: «incorporates appropriate engineering standards and multiple constraints»], [@restricciones], [@tab-restricciones; licencias en @tab-licencias; contrato OpenAPI en el #link(<anexo-api>)[Anexo G]],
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
    [ADR-009], [18-11-2026], [Producción se publica desde la rama `production` con releases manuales], [Aceptada el 10-12-2026; aplicada en los releases PR \#35, \#45 y \#50],
    [ADR-010], [09-12-2026], [Identidad visual nueva y rediseño del flujo de la PWA], [Propuesta; integrada en `main` (PR \#42) y en producción desde el segundo release (PR \#45)],
  )
] <tab-adr>

Sigue una síntesis de cada ADR (disparador, alternativas, decisión, consecuencias y efecto verificado); ADR-001, ADR-004 y ADR-005 se desarrollan como iteraciones en @tab-iteraciones, y ADR-009 y ADR-010 en @despliegue y @tab-alcance. El texto completo está en `docs/adr/`. Un ADR aceptado no se edita: si otro reemplaza una parte, el anterior lo indica en su estado.


*ADR-002 · El costo se minimiza y se reponderan los criterios (19-10-2026; A. Bustos).* _Disparador_: el informe y la presentación de E2 trataban distinto «exactamente US\$ 0». _Alternativas_: filtro eliminatorio, costo 1 a quien la incumpla, un tope o minimizar con escala absoluta. _Decisión_: objetivo US\$ 0 en equivalente mensual a 12 meses, escala fijada antes de puntuar y costo y fricción al 25 %. _Consecuencias_: ALT-1 gana con ambos pesos; su ventaja sobre ALT-4 viene casi entera del costo. _Efecto_: con los puntajes de la PoC, ALT-1 sigue primera (4,35).

*ADR-003 · El Explorador consulta sin cuenta (19-10-2026; A. Bustos).* _Disparador_: el SRS registraba al Explorador como usuario, contra la mitigación de R-9. _Alternativas_: sin cuenta, cuenta obligatoria o detalles solo con cuenta. _Decisión_: consultar sin cuenta y pedirla al publicar, confirmar o reportar; límite de 60 consultas/min por IP y caché de borde (reemplazada por ADR-006). _Consecuencias_: menos datos tratados; lecturas anónimas expuestas al _scraping_ hasta el límite por IP. _Efecto_: pendiente; la validación del concepto no se registró.



*ADR-006 · Las respuestas con ofertas no usan caché de borde (decisión del 12-11-2026, registrada el 15-11-2026; D. Soto).* _Disparador_: la caché de ADR-003 impedía los 5 s de RF-3 y el ocultamiento inmediato de RF-9. _Alternativas_: mantener la caché o quitarla en las respuestas con ofertas. _Decisión_: sin caché en las respuestas con ofertas; el mapa se actualiza al volver y con un botón. _Consecuencias_: R-13 pierde una mitigación. _Efecto_: pendiente; el egress sin caché ya estaba medido (13 %).

*ADR-007 · El respaldo incluye solo lo que persiste (15-11-2026; A. Bustos).* _Disparador_: un respaldo completo de 7 días conservaría ofertas purgadas, contra la purga en 25 h. _Alternativas_: solo lo que persiste, todo con retención corta o todo con la excepción declarada. _Decisión_: el `pg_dump` lleva solo datos de `usuario`, `evento_emisor` y `categoria`; el esquema sale de las migraciones. _Consecuencias_: una restauración pierde las ofertas vigentes; las copias tienen correos y hashes. _Efecto_ (CI, 09-12-2026, PR \#28): partiendo con una oferta en la base, la copia restaurada queda con 1, 1 y 7 filas y `oferta` vacía. La copia real, su tamaño y el RTO siguen sin medir.

*ADR-008 · Tailwind CSS para los estilos de la PWA (16-11-2026, aceptada el 02-12-2026; A. Bustos, a propuesta de D. Soto).* _Disparador_: los mockups, escritos con clases de Tailwind (no cuenta como iteración). _Alternativas_: Tailwind en el build con migración completa, CSS plano, migración por pantalla o CDN. _Decisión_: Tailwind 4 en el build y migración completa; de los mockups solo el aspecto. _Efecto_ (16-11-2026): lint, tipos, 120 de 120 pruebas y build correctos; CSS +3,86 kB y JavaScript +7,61 kB gzip. Contraste y teléfonos sin resultado registrado.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo C · Evolución de los registros de restricciones y riesgos] <anexo-registros>

#guia(
  exige: [Registros de restricciones y riesgos (enunciado §6, E4). La versión final está en @tab-restricciones y @tab-riesgos; aquí va cómo cambiaron entre E1, E2, E3 y E4, para que se pueda reconstruir la evolución (R4-C2).],
  fuentes: [SRS §2.6 y §12; PRD §10, §12 y §15 (C-4, C-10).],
)

Las tablas muestran cómo cambiaron los registros entre E1, E2 y el cierre; el detalle vigente está en @tab-restricciones, @tab-riesgos y @tab-alcance.

#tabla([Evolución del registro de restricciones de diseño (E1 → E4)])[
  #data-table(
    columns: (14%, 29%, 31%, 26%),
    header: ([Restricción], [E1], [E2 y E3], [Al cierre (E4)]),
    [Costo], [«Exactamente US\$ 0» mensuales; excluía alternativas], [Costo minimizado con objetivo US\$ 0 y puntuado en la matriz al 25 % (ADR-002; C-4). Se cambia Neon por Supabase sin salir del nivel gratuito (ADR-001; C-1)], [Facturación en US\$ 0, sin tarjeta asociada, verificada el 10-12-2026 (@tab-presupuesto-item)],
    [Calendario], [Todos los RF Must desplegados y validados antes de E3 (semana 14); 10 h/semana por integrante], [E2 agrega RF-15 sin asignarlo a un sprint. Al 12-11-2026 no hay código; se adopta la línea de corte de E3], [12 de 12 RF Must en producción el 09-12-2026, un día antes de la entrega; validación diseñada no ejecutada, solo un cuestionario breve con 10 personas (C-17)],
    [Legal], [Leyes 19.628 y 21.719; solo correo y credencial cifrada; bcrypt o Argon2], [La aprobación previa responde a los datos de terceros en las fotos (T-3; C-8). Se elige Argon2id], [Solo correo y hash Argon2id; política publicada con datos por completar y términos sin texto (@tab-alcance)],
    [Interoperabilidad], [Ruta delegada a apps de navegación por URI (`geo:`, Google Maps, Waze)], [Sin cambio], [«Ir al local» construido (RF-7) y recorrido en un navegador; sin probar en Android ni iPhone],
    [Usabilidad], [Publicar con una mano en menos de 30 s; controles ≥ 48 × 48 px], [Sin cambio; tarea 1 de la validación de uso], [Tiempo sin medir: la validación de uso no se ejecutó. En el cuestionario breve, 9 de 10 la encontraron fácil de usar (@validacion)],
    [Sustentabilidad], [100 % de lo vencido invisible a las 24 h y borrado en ≤ 25 h; fotos en WebP], [Foto ≤ 500 KB, WebP o JPEG (ADR-005; C-7). El respaldo solo guarda lo que persiste, para no burlar la purga (ADR-007; C-2). La purga queda fuera de E3 (C-15)], [Purga en producción; las 25 h no están garantizadas (@tab-alcance)],
    [Constructibilidad], [Tecnología crítica dominada o aprendible en ≤ 2 semanas; inventario por completar antes de E2], [Inventario sin completar], [Inventario sin completar. Se agregó Tailwind CSS (ADR-008); ver @tab-aprendizaje],
  )
] <tab-evol-restricciones>

En el registro de riesgos, la exposición es probabilidad × impacto con Baja 1, Media 2 y Alta 3. Para E1 se calcula con la probabilidad y el impacto del SRS; el SRS no la publicaba.

#tabla([Evolución del registro de riesgos (E1 → E4)])[
  #data-table(
    columns: (34%, 13%, 17%, 36%),
    header: ([Riesgo], [E1 (P · I)], [E2 (exposición)], [Al cierre (E4)]),
    [R-1 · Denegación de GPS], [M · A (6)], [4], [Mitigado: pin manual construido],
    [R-2 · Ofertas falsas o spam], [M · A (6)], [4], [Abierto; sus mitigaciones están en producción],
    [R-3 · Validación sin voluntarios], [B · M (2)], [6], [*Materializado*],
    [R-4 · Fotos con rostros o patentes], [M · A (6)], [3], [Mitigado en el diseño],
    [R-5 · Sobrecarga académica], [M · M (4)], [4], [*Materializado*],
    [R-6 · Bloqueo de teselas OSM], [B · M (2)], [No reevaluado], [Mitigado; CARTO sin clave (D-19)],
    [R-7 · Cámara en Safari iOS], [M · M (4)], [No reevaluado], [Mitigado en el diseño; sin prueba en iPhone],
    [R-8 · Cuota de almacenamiento], [B · M (2)], [No reevaluado], [Abierto],
    [R-9 · El registro espanta usuarios], [M · M (4)], [Mitigado], [Mitigado; límite por IP sin construir],
    [R-10 · Cambio de condiciones de un proveedor], [B · A (3)], [No reevaluado], [Mitigado en parte],
    [R-11 · Incumplimiento de la Ley 21.719], [M · M (4)], [4], [Abierto y agravado],
    [R-12 · Neon excede 100 CU-h], [M · A (6)], [Cerrado], [Cerrado por ADR-001],
    [R-13 · Supabase restringe o pausa el proyecto], [—], [3 (nuevo)], [Abierto, sin activación],
    [R-14 · Pérdida de datos sin respaldos], [—], [2 (nuevo)], [Mitigado en parte],
    [R-15 · Demora en la aprobación], [—], [9 (nuevo)], [Abierto],
    [N-1 · Se agota la cuota de GitHub Actions], [—], [— (nuevo en E4)], [Abierto],
    [N-2 · Un `schedule` atrasado deja una oferta más de 25 h], [—], [— (nuevo en E4)], [*Activado*],
    [Pooler de Supabase en producción], [—], [— (nuevo en E3)], [*Materializado* y corregido: el pooler en modo transacción no admite sentencias preparadas; se desactivaron en la conexión (commit `f977ae4`)],
  )
] <tab-evol-riesgos>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo D · Instrumentos y datos de la validación con usuarios] <anexo-validacion>

#guia(
  exige: [Los instrumentos empleados y los datos obtenidos de las dos instancias de validación (enunciado §8.3), y la constancia del consentimiento informado. Datos anonimizados.],
  fuentes: [SRS, Anexos A y B (instrumentos del levantamiento); E3, lámina «Validación»; respuestas y registros de observación.],
)

*Ninguna de las instancias de validación diseñadas se ejecutó*. Se dejan los instrumentos diseñados y el cuestionario breve aplicado en su lugar, con sus respuestas anonimizadas.

#tabla([Instrumentos de levantamiento y validación, y su estado])[
  #data-table(
    columns: (22%, 48%, 30%),
    header: ([Instancia], [Instrumento (fuente)], [Estado y datos]),
    [Levantamiento: observación], [Pauta de observación no participante en 15 locales del centro de Concepción (5 farmacias, 5 supermercados _express_, 5 minimarkets), con cuatro variables], [No se aplicó. Sin datos],
    [Levantamiento: encuesta], [Siete preguntas cerradas, n esperado 40 o más, a estudiantes y transeúntes del Barrio Universitario y Plaza Perú], [No se aplicó. Sin datos],
    [Validación del concepto (semana 10)], [Guion de 20 min con 5 personas sin vínculo con el equipo: preguntas abiertas, recorrido del prototipo y ordenamiento de 8 tarjetas], [Sin registro (ADR-003, efecto verificado)],
    [Validación de uso (semana 13)], [Dos tareas cronometradas con 3 a 5 personas; tareas, métricas y criterios de éxito en @validacion], [No ejecutada. Sin datos],
    [Cuestionario SUS], [Diez afirmaciones con escala de 1 a 5, en traducción del equipo del cuestionario de Brooke @brooke-sus; puntaje de 0 a 100], [No aplicado. Sin datos],
    [Cuestionario breve de percepción (09 y 10-12-2026)], [Cinco afirmaciones propias con escala de 1 a 5 y un comentario opcional, en un formulario en línea; lo aplicó C. Figueroa a quienes usaron la aplicación publicada], [Aplicado: 10 respuestas (@tab-respuestas-cuestionario)],
    [Uso registrado en producción (10-12-2026)], [Conteo de cuentas creadas (`usuario`) y publicaciones (`evento_emisor`) durante el cuestionario, sin las cuentas del equipo; solo totales (`docs/e4/mediciones/usabilidad/uso-produccion.sql`)], [6 cuentas nuevas; 5 publicaciones desde 5 cuentas. No se asocian a las respuestas],
    [Consentimiento informado], [Texto del SRS: sesión de unos 20 min, sin registrar el nombre en los resultados ni grabar rostro o voz, participación voluntaria y retiro con eliminación de las respuestas], [Protocolo diseñado: sin firmas, no hubo participantes. Cuestionario breve: las 10 personas dieron su consentimiento por chat privado antes de recibir el enlace],
  )
] <tab-instrumentos-validacion>

*Respuestas del cuestionario breve.* P1 a P10 en orden de respuesta; el formulario original, que registra el correo, no se incluye. Las afirmaciones (1) a (5) son las de @tab-cuestionario, en el mismo orden; escala de 1 (muy en desacuerdo) a 5 (muy de acuerdo). Fuente: `docs/e4/mediciones/usabilidad/`.

#tabla([Respuestas anonimizadas del cuestionario breve])[
  #data-table(
    columns: (16%, 18%, 13%, 13%, 13%, 13%, 14%),
    header: ([Participante], [Fecha], [(1)], [(2)], [(3)], [(4)], [(5)]),
    [P1], [09-12-2026], [5], [3], [5], [1], [5],
    [P2], [09-12-2026], [5], [1], [5], [1], [5],
    [P3], [10-12-2026], [3], [4], [2], [1], [3],
    [P4], [10-12-2026], [5], [5], [5], [1], [5],
    [P5], [10-12-2026], [5], [2], [4], [1], [5],
    [P6], [10-12-2026], [5], [2], [5], [1], [5],
    [P7], [10-12-2026], [5], [4], [4], [1], [4],
    [P8], [10-12-2026], [5], [2], [5], [1], [4],
    [P9], [10-12-2026], [5], [1], [5], [1], [5],
    [P10], [10-12-2026], [5], [1], [5], [1], [5],
  )
] <tab-respuestas-cuestionario>

Comentarios, textuales salvo las viñetas de P3, unidas por punto y coma:

- P3: «La iniciativa es buena, y la interfaz es agradable. Pero quedan pulir detalles: la búsqueda es muy lenta, +5segs para que cargue la lista; considerar en algún momento otro mapa; al crear un aviso se puede considerar la opcion de escribir la ubicación; al cancelar un aviso y al entrar de nuevo aparece el borrador de lo anterior, se espera que al cancelar se empiece desde 0, para no borrar todo a mano.»
- P10: «Muy buena iniciativa chicos, mi única recomendación u opinión es que los precios deberían salir en la publicación al tocarla.»


// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo E · Manual de instalación] <anexo-instalacion>

#guia(
  criterio: [C6: «el repositorio permite instalar el sistema siguiendo el manual»; C10: traspaso.],
  exige: [Instalación desde cero en local y despliegue en los servicios gratuitos, con variables de entorno (sin secretos) y verificación final. Probarlo con alguien que no lo haya instalado antes.],
  fuentes: [AGENTS.md, «Comandos»; `docker-compose.yml`; `apps/*/.env.example`; `specs/006-despliegue-ci/quickstart.md`.],
)

El manual resume `AGENTS.md` («Comandos»), `docker-compose.yml`, los `.env.example` de cada aplicación y el contrato de entornos de la 006 (`specs/006-despliegue-ci/contracts/entornos.md`). Ningún valor secreto aparece aquí ni en el repositorio.

*E.1 Requisitos.* Git, Docker con Docker Compose, Python 3.12 o superior y Node 22 o superior. Para producción: cuentas en Vercel (Hobby), Supabase (Free) y Cloudflare (R2), y acceso al repositorio, que es privado.

*E.2 Entorno local completo, con Docker.* Desde la raíz del repositorio:

```bash
docker compose up --build    # PostGIS en :5432, API en :8000 y PWA en :5173
```

La base aplica sola las migraciones de `db/migrations/` al crear el volumen; para reaplicarlas, `docker compose down -v`. El servicio `api` trae una clave de sesión de uso exclusivamente local. La PWA queda en `http://localhost:5173`.

*E.3 API y PWA fuera de Docker (para desarrollar).* Con la base levantada (`docker compose up db`):

```bash
cd apps/api
python -m venv .venv
.venv/bin/python -m pip install -r requirements-dev.txt   # Windows: .venv/Scripts/python
cp .env.example .env          # completar JWT_SECRET (32 caracteres o más)
.venv/bin/python -m uvicorn app.main:app --reload

cd ../web
npm install
cp .env.example .env.local
npm run dev
```

`JWT_SECRET` se genera con `python -c "import secrets; print(secrets.token_urlsafe(48))"`. Con `FOTOS_BACKEND=local` las fotos quedan en disco y la API las sirve en `/ofertas/fotos`.

*E.4 Verificación local.* `curl http://localhost:8000/health` responde `{"status":"ok"}`; en la PWA se puede crear una cuenta, publicar una oferta y verla en la cola de moderación. Para dar el rol de moderador no hay interfaz: se hace con una sentencia en la base, como indica `specs/004-cola-aprobacion/quickstart.md`:

```bash
docker compose exec db psql -U radar radarofertas -c "update usuario set rol = 'moderador' where email = '<correo>'"
```

Las pruebas se corren con `python -m flake8` y `python -m pytest --cov=app` en `apps/api`, y con `npm run lint`, `npm run typecheck`, `npm test` y `npm run build` en `apps/web`. Sin la base arriba, las pruebas de integración de la API se omiten en local. El tiempo de instalación en una máquina limpia no se midió (meta de 15 min; RNF-P-1).

*Datos de demostración (solo local).* `db/seeds/demo.sql` (PR \#31) crea 3 cuentas ficticias (explorador, publicador y moderador) y 23 ofertas sintéticas, 20 aprobadas y 3 pendientes, con fechas relativas a la carga; aborta si detecta los roles de Supabase y nunca se carga en Supabase ni en el CI. Comandos y contraseña de prueba en `db/seeds/README.md`.

*E.5 Despliegue en los servicios gratuitos.* El orden y las opciones vienen de `contracts/entornos.md` y del registro de la 006:

+ *Base de datos.* Crear el proyecto de Supabase en la región `sa-east-1`. Aplicar a mano, en orden, cada archivo de `db/migrations/` en el editor SQL y anotarlo en el registro de `db/migrations/README.md`. Las migraciones activan la seguridad por filas en todas las tablas. La `0004` se aplica *antes* de desplegar una API que incluya la 008: sin ella, reportar y la revisión del moderador responden 503 (PR \#26).
+ *Fotos.* Crear un bucket de R2 con acceso público de lectura y un token de API limitado a ese bucket.
+ *API.* Proyecto de Vercel con directorio raíz `apps/api`, sin framework ni build, región `gru1` (declarada en `apps/api/vercel.json`), con acceso a las variables de sistema activado y los despliegues de _preview_ desactivados.
+ *PWA.* Proyecto de Vercel con directorio raíz `apps/web`, framework Vite, build `npm ci && npm run build` y salida `dist`, con los _preview_ desactivados.
+ *Respaldos.* Crear un segundo bucket de R2, privado y distinto del de fotos, y un token limitado a ese bucket. Se recomienda una regla de ciclo de vida de 7 días en el panel de Cloudflare.
+ Cargar las variables de la @tab-variables en Vercel y los secretos del workflow en GitHub (_Settings_, _Secrets and variables_, _Actions_), y publicar con un release `main → production` que integra el dueño de la cuenta de Vercel, después de aplicar en Supabase las migraciones pendientes (ADR-009; `db/migrations/README.md`). Los `schedule` del workflow de purga y respaldo solo corren desde `main`.

#tabla([Variables de entorno de producción (sin valores secretos)])[
  #data-table(
    columns: (24%, 12%, 64%),
    header: ([Variable], [¿Secreta?], [Valor en producción y origen]),
    [`DATABASE_URL` (API)], [Sí], [Cadena del pooler de Supabase en modo transacción, puerto 6543 (panel de Supabase, _Connect_)],
    [`JWT_SECRET` (API)], [Sí], [Clave propia de 32 caracteres o más, distinta de la local],
    [`CORS_ORIGINS` (API)], [No], [Dirección pública de la PWA],
    [`FOTOS_BACKEND` (API)], [No], [`r2`. Con `local`, la API publicada responde 503 a propósito],
    [`FOTOS_URL_BASE` (API)], [No], [Dirección pública del bucket de R2],
    [`R2_ENDPOINT_URL`, `R2_BUCKET` (API)], [No], [Endpoint S3 de la cuenta de Cloudflare y nombre del bucket],
    [`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` (API)], [Sí], [Token de API de R2 limitado al bucket],
    [`PURGA_TOKEN` (API)], [Sí], [Cadena aleatoria de 32 caracteres o más; el workflow la envía al llamar a `/purga`. Redesplegar la API después de cargarla],
    [`CRON_SECRET` (API)], [Sí], [Otra cadena aleatoria, que Vercel envía en el cron diario a `/purga`. Sin ella el cron recibe 401],
    [`VITE_API_URL` (PWA)], [No], [Dirección pública de la API. Se incrusta en el build: cambiarla exige volver a desplegar],
    [`PURGA_URL` (GitHub)], [No], [Dirección completa de `/purga` en la API publicada],
    [`PURGA_TOKEN` (GitHub)], [Sí], [El mismo valor cargado en Vercel],
    [`RESPALDO_DATABASE_URL` (GitHub)], [Sí], [Cadena del pooler de Supabase en modo sesión (puerto 5432 del pooler), porque los runners de GitHub no tienen IPv6],
    [`R2_RESPALDO_ENDPOINT`, `R2_RESPALDO_BUCKET` (GitHub)], [No], [Endpoint S3 de la cuenta y nombre del bucket privado de respaldos],
    [`R2_RESPALDO_ACCESS_KEY_ID`, `R2_RESPALDO_SECRET_ACCESS_KEY` (GitHub)], [Sí], [Token de R2 con lectura y escritura solo sobre el bucket de respaldos],
  )
] <tab-variables>

*E.6 Verificación del despliegue.* Según `specs/006-despliegue-ci/quickstart.md`: `/health` responde 200, la PWA carga por HTTPS, una oferta publicada guarda su foto en R2 y nace `pendiente`, y la API rechaza orígenes fuera de `CORS_ORIGINS` (comprobado el 17-11-2026). Para el respaldo, `specs/009-purga-respaldo/quickstart.md` §4 pide listar una copia con `pg_restore --list`, restaurarla cronometrando y contar las copias a los 7 días: no se ha hecho. Tampoco se ha comprobado la PWA instalable en un teléfono.

*E.7 Limitaciones conocidas.* Con el repositorio privado, Vercel Hobby solo despliega los commits del dueño de la cuenta; la protección de `main` no está configurada, y GitHub envía el correo de falla a quien modificó por última vez el `cron`. El manual no se probó con alguien que no haya instalado el sistema.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo F · Manual de usuario] <anexo-usuario>

#guia(
  exige: [Uso por perfil: explorar sin cuenta, crear cuenta y publicar, confirmar o reportar, y moderar la cola. Con capturas del sistema final.],
  fuentes: [PRD §2.2 (perfiles), §5 (RF); `docs/mockups/` solo como referencia: las capturas deben ser del sistema real.],
)

El manual describe, por perfil, los flujos principales del sistema en producción, con los nombres de botones y pantallas de la PWA.

*F.1 Explorar sin cuenta.* Al abrir la PWA se ve el mapa con las ofertas aprobadas y vigentes cerca de la posición del teléfono, agrupadas cuando están juntas (RF-4). Sin permiso de ubicación, el mapa se recorre a mano. «Lista» muestra las mismas ofertas de la más cercana a la más lejana, en 5 km (RF-5). Un pin o una fila abre la ficha, con foto, descripción, antigüedad y tiempo restante; «Ir al local» abre la aplicación de navegación (RF-7). Las ofertas nuevas aparecen al volver o con «Recargar» (ADR-006).

*F.2 Crear una cuenta e ingresar.* «Crear cuenta» pide solo un correo, una contraseña de 8 a 128 caracteres y la aceptación de los términos y de la política de privacidad (RF-14). «Ingresar» abre una sesión que dura 7 días.

*F.3 Publicar una rebaja.* Con la sesión abierta, «Publicar» guía en tres pasos (RF-1 a RF-3):
+ _Foto_: «Tomar foto» abre la cámara; si no está disponible, el teléfono ofrece la galería. La foto se reduce y se limpia de metadatos en el propio teléfono antes de enviarse. No se deben fotografiar rostros ni patentes.
+ _Ubicación_: el pin se ubica con el GPS; si la precisión es mala o el GPS no responde, se arrastra el pin hasta el local y se confirma con «Confirmar ubicación». El local debe estar dentro del Gran Concepción.
+ _Datos_: categoría y una descripción o precio de hasta 140 caracteres. «Publicar», en el tercer paso, envía la oferta, que queda «en revisión» hasta que un moderador la apruebe. Cada oferta dura 24 h desde su publicación.
Se pueden publicar hasta 3 ofertas en 10 minutos; la cuarta recibe el aviso «Llegaste al límite de 3 publicaciones en 10 minutos. Podrás publicar de nuevo en …», con los minutos que faltan (RF-11).

*F.4 Reportar y confirmar.* Con sesión, «Reportar esta oferta» ofrece cuatro motivos («Agotada», «Precio falso», «Spam» y «Contenido inapropiado»); no se puede reportar una oferta propia ni dos veces la misma. Con tres reportes de cuentas distintas la oferta se oculta, y uno por contenido inapropiado la oculta de inmediato hasta que un moderador decida (RF-9; RB-5). «Sigue disponible» suma una confirmación, una por cuenta y no en ofertas propias (RF-8).

*F.5 Advertencias y suspensión.* Cada oferta propia ocultada por reportes suma una advertencia, salvo que todos digan «Agotada» (RB-7). Con dos en 24 h, «Publicar» lo avisa; la tercera suspende la publicación 7 días, con la fecha de término a la vista, y se levanta sola. La cuenta suspendida puede seguir explorando y reportando (RF-13).

*F.6 Moderar.* El rol se asigna en la base (Anexo E.4). «Moderación» muestra las pendientes de la más antigua a la más nueva; «Aprobar» la publica y «Rechazar» la descarta sin aviso ni advertencia. Se rechaza si la foto muestra rostros o patentes o no es una rebaja (RF-15). Al final, «Ocultas por contenido inapropiado» lista las reportadas con ese motivo: «Suspender a quien publicó» suspende la cuenta 7 días y «Restaurar» devuelve la oferta al mapa, salvo que tenga tres reportes que cuentan.

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo G · Contrato de la API] <anexo-api>

#guia(
  exige: [Si se declara OpenAPI como estándar técnico (@restricciones), adjuntar el contrato o su resumen por ruta.],
  fuentes: [FastAPI genera el contrato en `/openapi.json`; rutas en `apps/api/app/routers/`.],
)

FastAPI publica el contrato OpenAPI completo en `/openapi.json` (documentación en `/docs`), y cada especificación guarda el de sus rutas en `specs/*/contracts/`. La @tab-anexo-api resume las 22 operaciones de `main` (commit `691aa32`), todas en producción desde el PR \#45.

#tabla([Rutas de la API en `main`])[
  #data-table(
    columns: (45%, 15%, 40%),
    header: ([Ruta], [Sesión], [Para qué]),
    [`POST /auth/registro`, `POST /auth/sesion`], [No], [Crear cuenta e iniciar sesión (RF-14)],
    [`GET /auth/yo`], [Sí], [Cuenta propia, advertencias y suspensión (RF-13)],
    [`DELETE /auth/cuenta`], [Sí], [Baja voluntaria de la cuenta (011)],
    [`GET /cuenta/ofertas`], [Sí], [«Mis publicaciones» (012)],
    [`POST /ofertas`], [Sí], [Publicar una oferta con su foto (RF-3, RF-11)],
    [`GET /ofertas/categorias`], [No], [Catálogo de categorías],
    [`POST /ofertas/cercanas`], [No], [Ofertas aprobadas en un radio, en GeoJSON (RF-4, RF-5)],
    [`GET /ofertas/{id}`], [No], [Ficha de una oferta (RF-7)],
    [`GET /ofertas/fotos/{clave}`], [No], [Foto, solo con el almacenamiento local (desarrollo y CI)],
    [`POST`, `GET /ofertas/{id}/confirmaciones`], [Para confirmar], [«Sigue disponible» y su conteo (RF-8, 010)],
    [`POST /ofertas/{id}/reportes`], [Sí], [Reportar una oferta (RF-9)],
    [`GET /moderacion/cola`; `POST …/ofertas/{id}/aprobar`, `…/rechazar`], [Moderador], [Cola de aprobación (RF-15)],
    [`GET /moderacion/revisiones`; `POST …/revisiones/{id}/suspender`, `…/restaurar`], [Moderador], [Ofertas ocultas por contenido inapropiado (RF-9, RF-13)],
    [`POST`, `GET /purga`], [Token propio], [Purga de lo vencido (RF-10); el `GET` es para el cron de Vercel],
    [`GET /health`], [No], [Estado de la API, sin consultar la base],
  )
] <tab-anexo-api>


// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo H · Bitácora semanal del equipo y actas de reunión] <anexo-bitacora>

#guia(
  exige: [Registro de acuerdos, responsables, plazos y estado (enunciado §8.2). Además, las actas: cada integrante condujo al menos dos reuniones.],
  fuentes: [SRS, Anexo C (bitácora hasta E1); actas posteriores.],
)

La bitácora de E1 tiene tres reuniones con quién las condujo. Después de E1 no hubo actas: la tabla reúne los acuerdos con fecha que registran el PRD, los ADR, el plan de desarrollo y las especificaciones, sin poder acreditar quién condujo cada reunión.

#tabla([Bitácora semanal del equipo])[
  #data-table(
    columns: (12%, 46%, 16%, 12%, 14%),
    header: ([Fecha], [Acuerdo], [Responsable], [Plazo], [Estado]),
    [02-10-2026], [Restricciones del proyecto, diseño de la encuesta y secciones iniciales de E1. Condujo A. Bustos], [A. Ibacache], [04-10-2026], [Hecho],
    [04-10-2026], [Revisión del diagrama C4, matriz MoSCoW y primeros RF y RNF. Condujo C. Figueroa], [C. Figueroa], [06-10-2026], [Hecho],
    [08-10-2026], [Consolidación de E1, presupuesto, Gantt y formato. Condujo M. Figueroa], [D. Soto], [08-10-2026], [Hecho],
    [18 y 19-10-2026], [Supabase reemplaza a Neon; costo minimizado, explorar sin cuenta, hosting gratuito de ALT-3 y ALT-4 y foto de 500 KB (ADR-001 a ADR-005)], [A. Bustos], [—], [Hecho],
    [12-11-2026], [Línea de corte para E3 (flujo principal desplegado; RF-7, RF-9, RF-10, RF-11 y RF-13 después) y un dueño por cada especificación 001 a 006], [Equipo], [17-11-2026], [Hecho el tramo de E3 (las seis en `main` el 16-11-2026); lo posterior, integrado y desplegado el 09-12-2026 (PR \#26, \#28 y \#35)],
    [12-11-2026], [Decisiones sobre quién modera, desde cuándo corre la vigencia de 24 h, región de Supabase, dirección pública de las fotos, duración de la sesión, área de servicio, retorno a quien publica, refresco del mapa y dónde se calcula Haversine], [D. Soto], [—], [Hecho],
    [12-11-2026], [Datos de prueba; plan de pruebas y medición de los RNF; protocolo de validación con SUS (con D. Soto)], [A. Ibacache], [E3], [Datos solo para la base local, el 09-12-2026 (PR \#31). RNF medidos en parte desde el 09-12-2026, sin disponibilidad, RTO real ni máquina limpia. Validación no ejecutada; cuestionario breve con 10 personas el 09 y 10-12-2026 (C. Figueroa)],
    [12-11-2026], [Turnos de moderación (R-15); texto de los términos y de la política de privacidad], [D. Soto; por asignar], [E3; 01-12-2026], [Turnos a cargo de C. Figueroa desde el 10-12-2026, sin calendario. Política en producción el 10-12-2026 (PR \#25 y \#50) con marcadores por completar; términos pendientes],
    [15-11-2026], [ADR-006 y ADR-007; límite por IP, ubicación de los documentos de E2 y alcance del respaldo; el repositorio queda privado], [A. Bustos; equipo], [—], [Hecho],
    [17-11-2026], [Proyectos de Vercel y despliegue], [J. San Martín], [14-11-2026], [Hecho con 3 días de atraso],
    [19-11-2026], [Compromisos de E3: RF-7, RF-9, RF-10, RF-11 y RF-13 y cobertura ≥ 75 % hasta el 30-11; mediciones desde el 01-12; política de privacidad antes del 01-12], [Equipo], [30-11-2026], [Con atraso: RF-7 en `main` el 09-12-2026; RF-9, RF-10, RF-11 y RF-13 en `main` el 09-12-2026 y desplegados ese día (PR \#26, \#28 y \#35). Cobertura de la API de 96 % en el CI. Mediciones parciales el 09-12-2026. Política de privacidad publicada el 10-12-2026 (PR \#25 y \#50), con marcadores por completar],
    [02-12-2026], [ADR-008 aceptada; no cuenta como iteración (ADR-008)], [Equipo], [—], [Hecho],
    [07-12-2026], [Ventana de RF-11 y decisiones sobre la purga de pendientes y rechazadas, el estado `oculta`, la ventana de advertencias, la duración de la suspensión, la retención de eventos, el retorno a quien publica y los reportes por contenido inapropiado; especificaciones de backlog 007 a 010], [D. Soto], [—], [Hecho],
    [09-12-2026], [Integrar la 008, la 009, la PWA instalable y los datos de demostración (PR \#26 a \#31) y publicar el primer release (PR \#35); integrar la 010 a la 012 y el rediseño (PR \#38 a \#42) y publicar el segundo release (PR \#45, con los PR \#37 a \#44), relanzado a mano por el cupo diario de Vercel (@despliegue)], [Merge: cuenta `TheAmazingLife`, de J. San Martín. Relanzamiento y prueba de humo: Claude Code, a pedido del equipo], [E4], [Hecho; falta el recorrido con sesión (@tab-alcance)],
    [10-12-2026], [Tercer release `main → production` (PR \#50), con la política de privacidad, el aviso de primera visita y la corrección del pin (PR \#25 y \#46 a \#49), sin migraciones], [Merge: cuenta `TheAmazingLife`, de J. San Martín], [—], [Hecho: desplegado 23 s (API) y 28 s (PWA) después del merge. Falta el recorrido con sesión],
  )
] <tab-bitacora>

// ---------------------------------------------------------------------
#heading(level: 2, numbering: none)[Anexo I · Declaración de uso de IA generativa] <anexo-ia>

#guia(
  exige: [Qué herramientas se emplearon, en qué componentes y con qué propósito (enunciado §9.1). El equipo responde íntegramente por el contenido entregado. Cada integrante agrega sus filas.],
  fuentes: [Formato de la declaración del informe E2.],
)

El uso de IA generativa está permitido y es de declaración obligatoria (enunciado §9.1). La tabla agrupa por tipo de trabajo el uso que consta en el repositorio: la configuración de los asistentes (`.claude/skills/`, `.opencode/commands/` y `.specify/`), los commits que declaran co-autoría de un modelo y los registros que nombran a un agente. Cuentas de git: `TheAmazingLife` y «Joaquin San Martin Vargas» (J. San Martín); `diss17`, «Daniel» y «Daniel Soto» (D. Soto); `Ado-do` y «adodo» (A. Bustos); `Krozzito` (C. Figueroa); `martinfigue30` (M. Figueroa); `alanyur` (A. Ibacache). El equipo responde íntegramente por el contenido entregado, incluido el generado con estas herramientas. Fuera de lo que muestra la tabla, ningún integrante declaró otro uso de IA generativa.

#tabla([Declaración de uso de IA generativa])[
  #data-table(
    columns: (20%, 25%, 55%),
    header: ([Trabajo y herramienta], [Componente o sección], [Propósito y control humano]),
    [*Código y especificaciones.* Claude (Anthropic) mediante Claude Code, en local y en la web (modelos Claude Fable 5.2 y Claude Opus 5.5); Spec Kit con las integraciones de Claude Code y OpenCode], [Código de la API y de la PWA, pruebas, CI, especificaciones 001 a 012 (`spec.md`, `plan.md`, `research.md`, `tasks.md`, `quickstart.md`), PRD, ADR y documentación del repositorio; especificaciones 008 a 012, PWA instalable, datos de demostración y rediseño (PR \#26 a \#48, de J. San Martín)], [Generación y refactorización de código, pruebas y documentación con el flujo de Spec Kit, un conjunto de plantillas y comandos que un asistente ejecuta para especificar, planificar, generar tareas e implementar (`AGENTS.md`). 91 commits, entre el 12-11-2026 y el 10-12-2026, declaran co-autoría de Claude: 47 de D. Soto, 40 de A. Bustos y 4 de J. San Martín (`git log --all`, línea `Co-Authored-By`). J. San Martín usó Claude Code en local y en la web y la mayoría de sus commits no la declara; las ramas `claude/…` de los PR \#26, \#27 y \#29 son las que crea Claude Code en la web. D. Soto integró OpenCode el 15-11-2026 (commit `809ef01`) y lo usó principalmente cuando no tenía acceso a Claude Code. Control: la CI en cada pull request, pero solo 2 de los 50 pull requests (\#18 y \#20) tienen una revisión registrada en GitHub; los demás los integró su autor u otro integrante sin revisión formal, y J. San Martín revisó sus propios pull requests],
    [*Documentos de las entregas.* Claude (Anthropic) mediante Claude Code, con búsqueda y lectura web, y mediante un _artifact_ de tipo Slides de claude.ai], [SRS de E1 (resumen ejecutivo, detalle de RF, justificación de RNF, protección de datos, alternativas, anexos B, D y H, y diagrama C4); láminas de E3 (`docs/e3/`); informe E4: estructura (02-12-2026), redacción (09-12-2026), cierre y reducción del texto (10-12-2026)], [*E1*: revisión contra la rúbrica y el enunciado, búsqueda de fuentes públicas y propuesta de redacción; el equipo verificaría las fuentes contra el original (SRS, Anexo E). *E3*: J. San Martín generó con IA la base de las 12 láminas y la consolidó con iteraciones y cambios manuales (`docs/e3/README.md`). *E4*: ordenar los capítulos según el enunciado §6 y la rúbrica R4, redactar las guías, armar las tablas vacías, la tabla ABET (con citas textuales de abet.org) y el índice de ADR, y pasar REF-1 a REF-11 a `refs.yml` (estructura aprobada por J. San Martín, que revisó e integró el PR \#20, commit `25835fd`); redactar cada sección desde los documentos del repositorio, citando la fuente y marcando «Por confirmar» lo que no tiene evidencia; investigar y cruzar fuentes públicas (matrícula del SIES; valor hora con mifuturo.cl, cuyas cifras A. Bustos consultó directamente, y la Ley 21.561); actualizar las cifras al corte final con `gh` y `git log`, comprobar en el JavaScript publicado que el PR \#50 llevó la política a producción, y, a pedido de A. Bustos, resumir las secciones más extensas y agrupar las filas de esta tabla. No generó mediciones ni resultados de validación. El equipo no respondió el cuestionario de reflexión: A. Bustos, responsable del informe, revisó y aprobó las evaluaciones de @conclusiones y el texto completo, incluida la reducción],
    [*Verificaciones como agente.* Claude Code], [Despliegue del 17-11-2026; relanzamiento y prueba de humo del segundo release (09-12-2026, Anexo H); recorridos de la 008 y la 010 en local, egress de Supabase y cuestionario breve (10-12-2026)], [*A pedido del equipo*: consultas de lectura y `curl` contra la API publicada, revisión de la foto publicada, de CORS y de secretos en el historial (el registro identifica al agente como autor de esas filas); relanzar con la API de Vercel el despliegue del segundo release, limitado por el cupo diario, y hacer su prueba de humo sin sesión; el merge del release lo hizo la cuenta de J. San Martín. *A pedido de A. Bustos*: escribir y ejecutar el script de los recorridos (Playwright contra una base local con datos sintéticos) y registrar el resultado de cada paso; contrastar las cifras de egress con las capturas del panel; anonimizar las respuestas del cuestionario y calcular medianas e intervalos de Wilson. Las capturas del egress y las respuestas las aportó el equipo],
    [*Imágenes y mockups.* Gemini (Google); Google Stitch], [Siete fotos de los datos de demostración (`db/seeds/fotos/`, PR \#31); mockups de cuatro vistas de la PWA (`docs/mockups/`)], [Fotos generadas con IA, una por categoría, sin personas, marcas ni texto y sin metadatos EXIF; no son de locales reales y se usan solo en la base local (`db/seeds/README.md`). De los mockups de mapa, lista, ficha y publicar se tomó solo el aspecto, no las funciones (ADR-008)],
    [*Revisión adversarial.* Gemini 4 Neon (Google), mediante Antigravity CLI], [Informe E4 (09-12-2026)], [Usado por A. Bustos solo como revisor: busca objeciones que luego se contrastan con el repositorio (commit `67e2cce`)],
  )
] <tab-ia>
