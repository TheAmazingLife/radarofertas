# Research: Despliegue e integración continua

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md)

Decisiones técnicas del plan y sus alternativas. La tabla inicial la respondió el equipo el 15-11-2026; el resto son decisiones del plan. Lo que no se puede comprobar sin las cuentas creadas, o que el PRD no fija, queda escrito "Por confirmar" (constitución V).

| Tema | Decisión del 15-11-2026 |
|---|---|
| Purga (RF-10) | Queda fuera de E3; se registra como C-15 en el PRD §15 con su causa (D1) |
| Migraciones en producción | Procedimiento documentado y un registro en `db/migrations/README.md`; sin tabla de control ni script (D4) |
| Lectura de las fotos (P-9) | Bucket de R2 público por el subdominio `r2.dev`, con clave no adivinable (D5) |
| Previews de Vercel | Se desactivan: solo se despliega producción desde `main` (D6) |

## D1. La purga no entra en la 006 y se registra como C-15

**Decisión**: esta especificación no construye la purga (RF-10) ni el `pg_dump` (RNF-D-2). Quedan para después de E3, como fija el PRD §14.2, y el plan agrega una tarea para que D. Soto anote la salida del MVP como C-15 en el registro de cambios del PRD §15.

**Razón**: la constitución IV exige que la purga borre ofertas y fotos a más tardar 25 h después de la creación, sin intervención humana; la VI exige que sacar un requisito Must del MVP se anote en el PRD con su causa. Hoy no está ni lo uno ni lo otro: el §14.2 lo difiere y el §15 no lo registra. La construcción exige el endpoint de purga, el borrado de las fotos en R2 y un workflow horario, que es trabajo de una especificación propia y no cabe en los dos días que quedan.

**Consecuencia aceptada**: si durante la demostración de E3 entra una oferta real, nada la borra físicamente a las 25 h. Las consultas públicas sí la excluyen a las 24 h (`expires_at`), así que deja de verse, pero sus filas y su foto siguen en la base y en R2 hasta que exista la purga. Se dice en voz alta en E3 en vez de dar por cumplido RF-10.

**Alternativas consideradas**:

- *Purga mínima dentro de la 006*: un workflow horario que llame a un endpoint de purga. El endpoint no existe (es RF-10, de otra especificación) y construirlo en dos días compromete el flujo principal que la E3 sí evalúa. Se descarta por la línea de corte del PRD §14.2.
- *Dejarlo como está, sin C-15*: mantiene la contradicción entre la constitución y el PRD sin dejar rastro, y es justo lo que la E4 va a observar.

## D2. Dos proyectos de Vercel, uno por aplicación

**Decisión**: dos proyectos independientes en Vercel, cada uno con su directorio raíz y su `vercel.json`: uno sirve la PWA (`apps/web`, build de Vite, salida estática) y otro la API (`apps/api`, función serverless). Las direcciones quedan en el subdominio gratuito de Vercel.

**Razón**: el repositorio ya está separado en `apps/web` y `apps/api` (plan de desarrollo §4) y cada uno tiene su `vercel.json`. Separarlos deja desplegar la PWA y la API por caminos distintos, y que un cambio en la PWA no reinicie la función de la API. El proyecto de la API ya declara `regions: ["gru1"]` y el `rewrite` a `/api/index`; la PWA ya declara el `rewrite` a `/index.html`.

**Alternativas consideradas**:

- *Un solo proyecto con `rewrites` de `/api/*` al backend*: una sola dirección y un solo despliegue, pero el `vercel.json` de cada aplicación se pisa, la función y el sitio comparten configuración y un cambio de la PWA puede arrastrar la API. Además choca con los dos `vercel.json` que ya existen.

## D3. Las variables de la API en producción

**Decisión**: en el proyecto de la API se configuran, como variables de entorno del proyecto, `DATABASE_URL` (cadena del pooler de Supabase, puerto 6543), `JWT_SECRET`, `CORS_ORIGINS`, `FOTOS_BACKEND=r2` y las cuatro de R2 (`R2_ENDPOINT_URL`, `R2_BUCKET`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`). Además se habilita en el proyecto el acceso a las variables de sistema, para que exista `VERCEL` y la guardia de `fotos.py` pueda actuar.

**Razón**: `db.py` ya desactiva las sentencias preparadas porque el pooler en modo transacción no las admite (ADR-001, consecuencia negativa 2). `FOTOS_BACKEND=r2` es obligatorio: con `local`, `fotos.py` responde 503 en Vercel a propósito, porque el disco de la función es temporal y las fotos se perderían sin aviso. La opción "Enable access to System Environment Variables" no viene marcada por defecto y sin ella `VERCEL` no llega al proceso (research D2 de la 003).

**Verificado el 15-11-2026**: la cadena del pooler no necesita `?sslmode=require`; la conexión ya va cifrada sin indicarlo. El puerto tiene que ser el **6543** (modo transacción): con el mismo host, el 5432 es el pooler en modo sesión, donde cada instancia de la función retiene una conexión.

## D4. Migraciones: procedimiento y registro escrito, sin tabla de control

**Decisión**: `db/migrations/README.md` documenta el procedimiento —aplicar los `.sql` en orden alfabético, con `psql` o con el editor SQL de Supabase— y lleva una tabla con las migraciones aplicadas a producción y su fecha. Quien aplica una migración nueva agrega su fila en el mismo pull request.

**Razón**: FR-003 pide "un procedimiento documentado"; esto lo cumple sin agregar código. Una tabla de control `schema_migration` y un script idempotente serían mejores, pero agregan una migración nueva, un script que nadie más usa y una prueba, todo en dos días. El registro en el README da lo esencial —saber qué está aplicado— sin tocar el esquema.

**Límite conocido**: el caso límite de la spec pide detectar una migración fallida "antes de que la API nueva quede publicada". Con Vercel desplegando al integrar a `main`, ese orden no se puede garantizar: la migración se aplica a mano y el despliegue arranca solo. Mitigación: el CI ya aplica todas las migraciones sobre una base vacía en cada pull request, así que una migración que no compila se ve antes de integrar. Lo que queda sin cubrir es una migración válida que falle solo contra los datos de producción.

**Alternativas consideradas**:

- *Tabla `schema_migration` y script idempotente*: es el estado del arte, pero exige migración `0004`, script y pruebas; se propone como trabajo inmediatamente después de E3.
- *Job de Actions que migra antes de desplegar la API*: es lo correcto a mediano plazo, pero bloquea el despliegue de la API si la migración falla y pone en riesgo RNF-P-3 durante la demostración.

## D5. Las fotos se leen por una dirección pública con clave no adivinable

**Decisión**: el bucket de R2 se publica por el subdominio `r2.dev` que entrega Cloudflare, sin listado de objetos, y `FOTOS_URL_BASE` apunta ahí. La clave de cada foto la genera la API con un identificador aleatorio (`uuid4`), así que la dirección no se puede adivinar. `url_publica()` de la 003 ya arma la dirección concatenando la clave.

**Razón**: cierra P-9 para E3 con lo mínimo. La 003 ya asume este modelo: guarda la clave en `imagen_key` y sirve la foto en desarrollo por `GET /ofertas/fotos/{clave}`. Servir las fotos por la API en producción consumiría egress y CPU de Vercel por cada imagen y obligaría a la 005 a pasar por la API para pintar el mapa.

**Revisado el 15-11-2026**: la documentación de Cloudflare dice que el subdominio `r2.dev` tiene límite de tasa, responde 429 al excederlo y es solo para desarrollo; para producción pide conectar un dominio propio (<https://developers.cloudflare.com/r2/buckets/public-buckets/>). Alcanza para la demostración de E3; para el piloto hay que decidir el dominio propio, que hoy es un Could (PRD §4.3). **Por confirmar**: el valor del límite, y si Cloudflare pide un medio de pago para activar R2 aunque el uso sea gratuito (constitución I); se comprueba al crear el bucket (T009, T020). El bucket de respaldos (`pg_dump`, RNF-D-2) es privado y otro bucket: no se toca aquí.

**Alternativas consideradas**:

- *URLs firmadas*: más seguras frente a una filtración, pero obligan a firmar en cada respuesta del mapa y a cambiar la 003 y la 005.
- *Servir las fotos por la API*: un intermediario por imagen y egress de Vercel por cada foto vista.

## D6. Sin previews: un solo entorno por aplicación

**Decisión**: se desactivan los despliegues de preview de Vercel. Solo existen producción (desde `main`) y el entorno local. `CORS_ORIGINS` queda con un origen fijo por entorno: en producción, solo la dirección pública de la PWA; en local, `http://localhost:5173` ([contracts/entornos.md](contracts/entornos.md)). La API publicada no acepta llamadas desde un servidor de desarrollo.

**Razón**: cada preview tiene su propia dirección y el navegador la rechazaría por CORS; permitirla exigiría un comodín `*.vercel.app` en `CORS_ORIGINS`, que abre la API a cualquier vista previa. Con seis personas integrando en cinco días, un comodín es una superficie de ataque gratuita. Además, cada preview consume minutos de Actions y de compilación de Vercel, que ahora se pagan contra la cuota del repositorio privado (P-21).

**Alternativas consideradas**:

- *Comodín `*.vercel.app`*: permite probar cada pull request en la nube, a costa de abrir CORS.
- *Lista de previews por PR*: mantenimiento manual imposible con el ritmo de integración.

## D7. Vuelta atrás con el despliegue anterior de Vercel

**Decisión**: el procedimiento de vuelta atrás es promover el despliegue anterior desde el panel de Vercel ("Instant Rollback"): la versión anterior de la PWA o de la API vuelve a quedar en la dirección pública en segundos, sin recompilar. Se prueba una vez antes de E3 y se documenta en [quickstart.md](quickstart.md).

**Razón**: el caso límite de la spec pide que un despliegue que falla a medias no deje producción a medias. Con dos proyectos separados, la vuelta atrás es por aplicación y no hay que tocar el repositorio. Es la herramienta del proveedor, no código propio.

**Por confirmar**: el nombre exacto de la acción en el panel y si conserva la misma dirección pública; se comprueba en la prueba.

## D8. El chequeo de salud no consulta la base

**Decisión**: `GET /health` se mantiene como está —responde sin consultar la base— y es lo que se vigila (RNF-D-1). El monitoreo con UptimeRobot queda fuera de E3, como el resto de la observabilidad.

**Razón**: ya está implementado y probado (`tests/test_health.py`). Si `/health` consultara la base, una pausa de Supabase (R-13) se vería como caída total y el monitoreo no distinguiría el problema.

## D9. Los workflows de purga y respaldo son de otra especificación

**Decisión**: `.github/workflows/` recibe solo el CI que ya existe. La purga y el `pg_dump` (RF-10, RNF-D-2) se planifican aparte, después de E3, y esta spec lo dice en sus supuestos en vez de dejarlo implícito.

**Razón**: el título de la especificación promete "integración continua", y la constitución asocia la purga y el respaldo a GitHub Actions. Dejarlo fuera sin escribirlo haría que la 006 pareciera cubrir más de lo que cubre.

**Alternativas consideradas**: *abrir la 007 ahora*: correcto a mediano plazo, pero una especificación sin días para implementarse no aporta a la E3 y compite por atención con la 004 y la 005, que sí están en la línea de corte.

## D10. El registro de la plataforma no recibe la posición de quien consulta

**Decisión**: no se activa ningún reenvío de registros (Log Drains) en Vercel, y la 006 deja escrito que la posición de quien consulta no puede viajar en la URL de las solicitudes. La forma de la consulta del mapa es de la 005, que la resolvió el 15-11-2026: la posición viaja en el cuerpo de `POST /ofertas/cercanas` (`specs/005-mapa-lista/research.md`, D1; pull request #8). Falta que D. Soto anote la respuesta a P-37 en el PRD.

**Razón**: la constitución II prohíbe que la posición quede en la URL o en los logs. Desplegar significa que la plataforma registra la ruta de cada solicitud: si la 005 manda latitud y longitud como parámetros de una solicitud `GET`, quedan retenidas en los registros de Vercel, no solo en los de la API. La 006 es quien opera la plataforma, así que la restricción se escribe aquí y se avisa a la 005.

**Consecuencia**: si una especificación posterior manda coordenadas en la URL de un `GET`, esta decisión se incumple. La 005 ya la cumple.

## D11. El tiempo de despliegue se mide, no se estima

**Decisión**: RNF-P-3 (5 minutos desde la integración a `main` hasta producción) se mide con tres integraciones reales y se anota la marca de tiempo de la integración y la del despliegue terminado en Vercel. El valor queda en `docs/` con su fuente.

**Razón**: la constitución V prohíbe inventar mediciones. Hoy no hay ningún despliegue hecho, así que cualquier cifra sería inventada. Es además el criterio de éxito SC-003.

**Por confirmar**: el valor. Se llena al hacer la validación de [quickstart.md](quickstart.md).

## D12. `main` protegida con las verificaciones del CI

**Decisión**: se protege `main` en GitHub con las dos verificaciones del CI (`API (Flake8 y Pytest)` y `PWA (ESLint, tipos, Vitest y build)`) como obligatorias, sin permitir integración con verificaciones fallidas ni saltarse la revisión.

**Razón**: FR-007 y el escenario 2 de la historia 2. El CI ya corre en cada pull request, pero hoy nada impide integrar con el CI en rojo.

**Revisado el 15-11-2026**: según la documentación de GitHub, las ramas protegidas y los conjuntos de reglas solo están disponibles en repositorios **privados** con GitHub Pro, Team o Enterprise; con GitHub Free, solo en repositorios públicos (<https://docs.github.com/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches>). Como el repositorio es privado (P-21), FR-007 depende del plan de la cuenta dueña. **Por confirmar**: qué plan tiene esa cuenta. Si es Free, las salidas son obtener Pro (por ejemplo, con el beneficio para estudiantes), volver público el repositorio (reabre P-21) o dejar FR-007 como acuerdo del equipo sin bloqueo automático y registrarlo en el PRD. La cuota de minutos del repositorio privado también está por confirmar (P-21, §13.3 del PRD).

## D13. Vercel Hobby y el repositorio privado

**Riesgo detectado el 15-11-2026, sin decisión todavía.** La guía de Vercel indica que, con un repositorio privado, quien empuja el commit debe ser el dueño del equipo Hobby (o miembro de un equipo Pro); los commits de otros colaboradores no se despliegan (<https://vercel.com/kb/guide/commits-not-triggering-deployments>). Con seis personas integrando a `main`, FR-008 ("integrar es publicar") puede no cumplirse para las integraciones que no haga el dueño de la cuenta de Vercel.

**Por confirmar**: si una integración hecha con el botón de GitHub cuenta como commit de quien integra; se comprueba con el primer despliegue (T032).

**Salidas posibles**, para que el equipo elija:

- *Que integre a `main` siempre el dueño de la cuenta de Vercel*: no cambia nada más, pero concentra las integraciones en una persona.
- *Desplegar con la CLI de Vercel o un deploy hook*: deja de ser automático al integrar; hay que medir RNF-P-3 de otra forma.
- *Volver público el repositorio*: quita la restricción y la de D12, pero reabre P-21.
