#import "../e4.typ": *

= Ciencias aplicadas y construcción <construccion>

#guia(
  criterio: [C5 · 10 % (KPI 1.2). Destacado: dos o más aplicaciones «con formulación, supuestos, procedimiento, resultados y su efecto verificado sobre el sistema», al nivel de ingeniería civil informática y «no de un uso instrumental de bibliotecas: se entiende qué se calculó, con qué validez y con qué límites».],
  exige: [Desarrollo de las dos aplicaciones de matemática o ciencias de la ingeniería, con supuestos y resultados (enunciado §6, E4; §4.2.3). Cada una sigue los mismos cinco apartados: formulación, supuestos, procedimiento, resultados, efecto y límites.],
  fuentes: [PRD §9.6 (CI-1, CI-2 y la ley de Little); SRS §2.7; informe E2, «Dimensionamiento» y «Aplicación de ciencias de la ingeniería»; E3, lámina «Ciencias».],
)

El SRS comprometió dos aplicaciones de ciencias de la ingeniería (SRS §2.7) y E2 las mantuvo junto con el dimensionamiento por teoría de colas (E2, lámina 3; PRD §9.6). Este capítulo desarrolla las dos primeras con el código que quedó en `main` y separa lo verificado de lo que falta medir. La tercera, la ley de Little, sostiene el dimensionamiento de @dimensionamiento.

== Aplicación 1: distancia ortodrómica e índice espacial <ciencia-1>

#guia(
  exige: [CI-1: fórmula de Haversine y consulta espacial con PostGIS + índice GiST, O(log n + k) frente a O(n). Validar con el error relativo ≤ 0,5 % frente a `ST_Distance` sobre `geography` y tiempos con 10², 10³ y 10⁴ ofertas, con y sin índice (PRD §9.6).],
  fuentes: [`apps/web/src/mapa/haversine.ts` y su prueba; REF-10 (Sinnott) en `refs.yml`.],
)

=== Formulación

El problema tiene dos partes. La lista (RF-5) debe ordenar las ofertas por cercanía y mostrar la distancia con un error relativo de 0,5 % o menos frente a la distancia geodésica (PRD §5, RF-5). El mapa y la lista deben recibir solo las ofertas aprobadas y vigentes dentro de un radio de 1, 3, 5 o 10 km (RB-8).

*Distancia en el cliente.* Para dos puntos de latitud $phi_1, phi_2$ y longitud $lambda_1, lambda_2$ (en radianes) sobre una esfera de radio $R$, la fórmula de Haversine @sinnott-haversine da la distancia del arco de círculo máximo:

$ h = sin^2((Delta phi) / 2) + cos phi_1 cos phi_2 sin^2((Delta lambda) / 2), quad d = 2 R arcsin(min(1, sqrt(h))) $ <eq-haversine>

con $R =$ 6 371 008,8 m, el radio medio de la Tierra que usa el código (`apps/web/src/mapa/haversine.ts`; spec 005, research D5). El `min(1, …)` evita un `NaN` por redondeo cuando los puntos son casi antípodas. La fórmula se prefirió a la ley esférica de los cosenos porque, para distancias cortas, esta resta dos números casi iguales y pierde precisión; Haversine trabaja con el seno del semiángulo y se mantiene estable (@sinnott-haversine). En el piloto todas las distancias son de metros a pocos kilómetros, justo el caso en que esa diferencia importa.

*Selección en el servidor.* La API resuelve el radio con PostGIS sobre el tipo `geography` (spec 005, research D3; `apps/api/app/routers/consultas.py`):

```sql
where o.estado = 'aprobada' and o.expires_at > now()
  and ST_DWithin(o.ubicacion, p.punto, %(radio_m)s)
order by distancia_m, o.id   -- distancia_m = ST_Distance(o.ubicacion, p.punto)
limit 500
```

`ST_Distance` sobre `geography` calcula la distancia sobre el elipsoide WGS 84, así que la respuesta trae en `distancia_m` una referencia geodésica para cada oferta (spec 005, research D2). La columna `oferta.ubicacion` tiene un índice GiST desde la migración `0001` (`oferta_ubicacion_gist`). Sin índice, la consulta evalúa el predicado en las $n$ filas: $O(n)$. Con el índice, que organiza las cajas envolventes de los puntos en un árbol de tipo R, `ST_DWithin` descarta las ramas cuya caja no toca el radio y solo revisa las $k$ ofertas candidatas: $O(log n + k)$ en el caso esperado (SRS §2.7; PRD §9.6).

El reparto quedó así por la decisión P-40 (PRD §13.3): el servidor filtra y entrega la geodésica; el cliente calcula Haversine para mostrar y ordenar la lista. Así CI-1 valida una fórmula que el sistema usa de verdad y no una función de biblioteca.

=== Supuestos y límites de validez

#tabla([Supuestos y límites de CI-1])[
  #data-table(
    columns: (30%, 70%),
    header: ([Supuesto], [Validez y límite]),
    [La Tierra es una esfera de radio $R$], [Es la aproximación de Haversine. El error frente al elipsoide WGS 84 es menor que 0,5 % según la literatura (SRS §2.7) y depende de la dirección: a la latitud de Concepción la esfera de radio medio no coincide con los radios de curvatura del elipsoide en sentido norte–sur ni este–oeste, así que un tramo puede quedar sobreestimado y otro subestimado. Los resultados de abajo muestran los dos signos.],
    [La referencia es `ST_Distance` sobre `geography`], [Es la distancia geodésica que entrega PostGIS 3.3.7 en Supabase (`apps/web/src/mapa/haversine.test.ts`). CI-1 mide el modelo esférico contra esa referencia, no contra una medición en terreno.],
    [La posición de entrada es exacta], [No lo es: el GPS del teléfono tiene un error propio y la PWA pide ajustar el pin cuando la precisión es peor que 50 m (RF-2). Ese error domina sobre el del modelo: el 0,5 % de 300 m es 1,5 m.],
    [El orden de la lista coincide con el del servidor], [La API ordena por la geodésica desde el punto consultado; la lista vuelve a ordenar por Haversine desde la persona o desde el centro predefinido (`apps/web/src/lista/Lista.tsx`; spec 005, research D7). Dos ofertas a distancias casi iguales pueden quedar en orden distinto, y una oferta al borde del radio puede mostrarse con una distancia levemente mayor que el radio. Es aceptable para el uso: la diferencia está dentro de la tolerancia de RF-5.],
    [El índice GiST conviene], [Con ~150 ofertas en el pico (PRD §2.3) el índice puede no aportar: el planificador puede preferir recorrer la tabla. Por eso el PRD lo deja como provisional hasta medir (PRD §8.3).],
  )
] <tab-ci1-supuestos>

=== Procedimiento y resultados

La prueba `apps/web/src/mapa/haversine.test.ts` corre en Vitest en cada pull request (`.github/workflows/ci.yml`). Tiene dos grupos de casos:

- *Propiedades de la esfera*, sin datos externos: distancia cero de un punto consigo mismo; un grado de meridiano y un grado de ecuador miden $R pi \/ 180$; un grado de paralelo fuera del ecuador es más corto; la función es simétrica; entre polos opuestos mide media circunferencia.
- *Precisión frente a PostGIS*: tres distancias de referencia desde el centro predefinido (−36,827; −73,0503), obtenidas con `ST_Distance(geography, geography)` en la base de desarrollo de Supabase el 15-11-2026, con tolerancia de 0,5 % (spec 005, FR-007 y SC-005).

#tabla([CI-1: Haversine frente a la geodésica de PostGIS])[
  #data-table(
    columns: (32%, 22%, 22%, 24%),
    header: ([Destino (lat; lon)], [`ST_Distance` (m)], [Haversine (m)], [Error relativo]),
    [−36,8243; −73,0503 (norte)], [299,63], [300,23], [+0,20 %],
    [−36,8314; −73,0383 (sureste)], [1 176,63], [1 174,77], [−0,16 %],
    [−36,7922; −73,0175 (noreste)], [4 845,69], [4 847,73], [+0,04 %],
  )
] <tab-ci1-resultados>

La columna `ST_Distance` está en la prueba. Las columnas Haversine y error se obtienen aplicando @eq-haversine a esos mismos puntos; coinciden con el error máximo de 0,20 % que el equipo informó en E3 (E3, lámina 6, «Ciencias»). Las tres quedan bajo la tolerancia de 0,5 %, con los dos signos que anticipa el supuesto de la esfera.

La segunda mitad de CI-1, el tiempo de la consulta con 10², 10³ y 10⁴ ofertas con y sin el índice GiST, no se ha medido. E3 la dejó para las mediciones en producción (E3, lámina 6, notas). Los únicos datos sintéticos del repositorio son los de demostración del PR \#31 (`db/seeds/demo.sql`): 23 ofertas en el Gran Concepción, solo para la base local, que no alcanzan los volúmenes de la medición y no se usaron para ninguna. Resultado: #pend(body: [Por confirmar (medición): p50 y p95 de `POST /ofertas/cercanas` con 10², 10³ y 10⁴ ofertas, con y sin `oferta_ubicacion_gist`, y el plan de ejecución (`EXPLAIN ANALYZE`) de cada caso]).

=== Efecto sobre el sistema

- *RF-5 se cumple en la parte verificable*: la lista ordena por Haversine y la distancia mostrada difiere 0,20 % o menos de la geodésica en los tres casos de referencia. El formato redondea a metros bajo 1 km y a un decimal desde ahí (spec 005, research D5), una resolución más gruesa que el error del modelo.
- *El servidor no depende de Haversine*: el filtro del radio y la exclusión de ofertas no aprobadas o vencidas ocurren en la base, con la geodésica. Un error del cliente no puede mostrar ofertas que no correspondan.
- *El refresco del mapa reutiliza la fórmula*: al mover el mapa, la PWA consulta de nuevo solo si el centro sale del círculo ya cargado, medido con Haversine (spec 005, research D7). Eso evita consultas innecesarias y cuida el egress, la cuota crítica (@dimensionamiento).
- *Límite que queda*: sin la medición con y sin índice no se puede afirmar que el GiST sostenga RNF-R-1 (p95 ≤ 400 ms) si el volumen crece diez veces, como sostuvo E2 (lámina 3). Su verificación queda en @medicion-rnf.

== Aplicación 2: criptografía aplicada y control de tasa <ciencia-2>

#guia(
  exige: [CI-2: hash de contraseñas (bcrypt o Argon2), firma de sesiones (JWT) y ventana deslizante. Validar: 20 POST → 3 aceptados y 17 HTTP 429; hashes no reversibles; tokens vencidos o adulterados rechazados (PRD §9.6). Indicar la amenaza que aborda cada esquema y las garantías que ofrece (enunciado §4.2.3).],
  fuentes: [`apps/api/app/seguridad.py`, `apps/api/tests/test_seguridad.py` y `test_auth.py`.],
)

=== Formulación

CI-2 reúne tres esquemas. Cada uno responde a una amenaza distinta (@tab-ci2-amenazas).

*Derivación de claves con Argon2id.* La cuenta guarda solo el correo y $H = "Argon2id"(p, s; m, t, ell)$, donde $p$ es la contraseña, $s$ una sal aleatoria propia de cada hash, $m$ la memoria, $t$ el número de pasadas y $ell$ el paralelismo. El SRS admitía bcrypt o Argon2 (RNF-S-1); la spec 001 eligió Argon2id porque es la primera recomendación vigente de OWASP para contraseñas y no tiene el límite de 72 bytes de bcrypt (spec 001, research D1; PRD §13.3). El código usa `argon2-cffi` con sus parámetros por defecto (`apps/api/app/seguridad.py`). En la versión instalada en el entorno de desarrollo (25.1.0) esos parámetros son $m = 65 space 536$ KiB, $t = 3$, $ell = 4$, sal de 16 bytes y hash de 32 bytes, y quedan escritos dentro del propio hash (`$argon2id$v=19$m=65536,t=3,p=4$…`). `requirements.txt` admite un rango de versiones (`argon2-cffi>=23.1,<26`), así que el valor exacto en producción depende de la versión que instale Vercel. Si los parámetros cambian, `check_needs_rehash` permite rehacer el hash al iniciar sesión.

*Firma de la sesión con JWT (HS256).* El token es $T = B(h) . B(c) . "HMAC-SHA256"(K, B(h) . B(c))$, con $B$ la codificación base64url, $h$ la cabecera, $c$ las afirmaciones y $K$ la variable `JWT_SECRET` (32 caracteres o más; AGENTS.md). Las afirmaciones son solo `sub` (identificador de la cuenta), `iat` y `exp`, a 7 días (P-10; spec 001, research D2). El verificador fija el algoritmo (`algorithms=["HS256"]`) y exige las tres afirmaciones.

*Límite de tasa con ventana deslizante.* Sea $E_u$ el conjunto de instantes en que la cuenta $u$ publicó, registrados en `evento_emisor`. Una publicación en el instante $t$ se acepta si

$ |{e in E_u : t - W < e <= t}| < N, quad N = 3, quad W = 600 "s" $ <eq-ventana>

y si no, se rechaza con HTTP 429 y un tiempo de espera $min{e in E_u : e > t - W} + W - t$ (RF-11, RB-6, RNF-S-2; ventana de 10 min fijada en PRD §13.4). A diferencia de una ventana fija, que con un corte en el minuto 10 admite hasta $2N$ publicaciones en un intervalo corto, la ventana deslizante garantiza como máximo $N$ en cualquier intervalo de largo $W$.

#tabla([Amenaza y garantía de cada esquema de CI-2])[
  #data-table(
    columns: (18%, 30%, 52%),
    header: ([Esquema], [Amenaza], [Garantía y límite]),
    [Argon2id], [Robo o filtración de la base: ataque de diccionario fuera de línea contra los hashes], [Cada intento le cuesta al atacante la memoria y el tiempo de $m$ y $t$; la sal impide tablas precalculadas y que dos contraseñas iguales den el mismo hash. *Límite*: una contraseña débil sigue siendo adivinable; el piso es de 8 caracteres (spec 001, research D6).],
    [Hash de relleno], [Enumeración de cuentas por el tiempo de respuesta del inicio de sesión], [Si el correo no existe se verifica contra un hash fijo, así que el inicio de sesión tarda lo mismo (spec 001, research D7). *Límite*: el registro sí revela que un correo existe (409), como pide la especificación.],
    [JWT HS256], [Suplantación o adulteración de la sesión], [Sin $K$ no se puede fabricar ni modificar un token válido; fijar el algoritmo evita que un token declare otro. *Límites*: el contenido es legible (por eso no lleva correo ni rol); un token no se revoca antes de vencer, lo que se compensa leyendo la cuenta de la base en cada solicitud (spec 001, research D4); vive en `localStorage`, expuesto a un script inyectado (spec 001, research D3).],
    [Ventana deslizante], [Publicación masiva o spam desde una cuenta], [Como máximo 3 publicaciones en cualquier intervalo de 10 min. *Límite*: no frena a quien abre varias cuentas; para eso están la aprobación previa (RF-15) y los reportes (RF-9).],
  )
] <tab-ci2-amenazas>

=== Supuestos y límites de validez

- *Secreto de la clave de firma.* Todas las garantías del JWT suponen que `JWT_SECRET` no se filtra. Vive solo en las variables del proyecto de Vercel; la revisión del 17-11-2026 no encontró secretos en el repositorio ni en su historial (spec 006, quickstart, registro, pasos 3.1 y 3.2).
- *Costo del hash en una función serverless.* Los parámetros de Argon2id fijan cuánta memoria y tiempo consume cada registro e inicio de sesión. La spec 001 dejó la latencia en Vercel por medir (research D1): #pend(body: [Por confirmar (medición): latencia de `POST /auth/registro` y `POST /auth/sesion` en Vercel]).
- *Atomicidad de la ventana.* La @eq-ventana supone que el conteo y la inserción ocurren sin otra publicación de la misma cuenta en medio. Con 20 solicitudes concurrentes en READ COMMITTED, cada transacción no ve los eventos que las otras aún no confirman: dos pueden contar 2 a la vez y pasar las dos. La spec 008 lo resuelve serializando por cuenta (research D6 y D3). El conteo se hace dos veces: primero sin bloqueo, antes de guardar la foto, para que una cuarta publicación evidente reciba 429 sin subir nada a R2; y luego dentro de la transacción que inserta la oferta, después de bloquear la fila de la cuenta en `usuario` con `select … for no key update`. Si ya hay 3 eventos en la ventana, la transacción se revierte, se borra la foto recién guardada y se responde 429. El bloqueo es por fila, así que no frena a las demás cuentas, y es `for no key update` y no `for update` para no chocar con el `for key share` que toma PostgreSQL al revisar las claves foráneas (@limitaciones, interbloqueo de la 008). El evento se marca con `clock_timestamp()` para que dos eventos de la misma cuenta no choquen en la clave primaria (`user_id`, `created_at`).
- *Reloj.* La ventana y el vencimiento del token se miden con el reloj del servidor y de la base; no dependen del reloj del teléfono.

=== Procedimiento y resultados

*Hash y tokens.* `apps/api/tests/test_seguridad.py` tiene 15 pruebas unitarias que no usan la base. Verifican que el hash empieza con `$argon2id$` y no contiene la contraseña; que dos hashes de la misma contraseña son distintos (sal); que la contraseña correcta verifica y otra no; que un hash mal formado no verifica; que el hash de relleno no verifica contraseñas reales; que el token lleva solo `sub`, `iat` y `exp` y vence a los 7 días; y que se rechazan los tokens vencidos, adulterados en un carácter, firmados con otra clave, sin vencimiento, con un `sub` que no es UUID o que no son un token. El equipo informó en E3 las 15 aprobadas (E3, lámina 6). `apps/api/tests/test_auth.py` repite la verificación contra la API y PostGIS: `/auth/yo` responde 401 con un token adulterado o vencido, la cuenta guarda solo correo y hash, y los logs no contienen correo, contraseña ni token. Ambas corren en el CI en cada pull request (`.github/workflows/ci.yml`).

*Ventana deslizante.* En E3 no estaba construida («la ventana deslizante llega con RF-11»; E3, lámina 6, notas). Se integró a `main` el 09-12-2026 con la spec 008 (PR \#26): `apps/api/app/control_cuenta.py` cuenta los eventos `publicacion` de `evento_emisor` en los últimos 10 min, con el índice (`user_id`, `created_at`) de la tabla (PRD §8.3), y `apps/api/app/routers/ofertas.py` aplica el control. La espera es la de la @eq-ventana, redondeada hacia arriba a segundos; viaja en la cabecera `Retry-After` y en el mensaje «Podrás publicar de nuevo en N min» (spec 008, research D6). `apps/api/tests/test_limite.py` (11 casos en el commit `7798140`) verifica que la cuarta publicación recibe 429 con `Retry-After` sin guardar la foto, que los eventos de hace más de 10 min no cuentan, que un reintento con el mismo `id` no consume cupo y que una cuenta suspendida recibe 403. Incluye TC-08: 20 POST concurrentes de una cuenta dan 3 respuestas 201 y 17 con HTTP 429 (spec 008, SC-003; tasks T008). Pasa contra PostGIS en el CI de `main` (corrida 48233026954, commit `7798140`, 235 pruebas aprobadas). No se ha probado en producción, donde la 008 está desplegada desde el release \#35 (@despliegue).

=== Efecto sobre el sistema

- *Minimización de datos (Ley 21.719, RNF-S-1)*: la tabla `usuario` guarda correo y hash, nada más; la prueba `test_registro_guarda_solo_correo_y_hash` lo verifica en cada cambio.
- *Suspensión inmediata*: como la API lee la cuenta en cada solicitud protegida (`apps/api/app/identidad.py`), un cambio de estado o de rol rige sin esperar a que venza el token. Es la condición que necesita RF-13 para que una cuenta suspendida reciba 403 aunque su sesión siga abierta (PRD §6.3).
- *Moderación protegida*: las rutas de `/moderacion` exigen el rol `moderador` leído de la base (spec 004).
- *Suspensión que se levanta sola*: la suspensión de RF-13 es un evento `suspension` en `evento_emisor`, y `identidad.cuenta_actual` calcula en cada solicitud si hay uno de los últimos 7 días. Una cuenta suspendida con su JWT vigente recibe 403 al publicar, y la suspensión termina sin tarea programada ni columna nueva en `usuario` (spec 008, research D7; P-13).
- *Límite que queda*: en `main` una cuenta no puede publicar más de 3 ofertas en 10 min. En producción rige desde el release \#35 (09-12-2026), que publicó la 008 con la `0004` ya aplicada; su efecto allí no se ha observado (@despliegue). Además, la ventana no frena a quien abre varias cuentas (@tab-ci2-amenazas).

== Dimensionamiento de la carga <dimensionamiento>

#guia(
  exige: [Obligatorio: «dimensionar la carga esperada» y su memoria de cálculo forman parte del artefacto 3 (enunciado §4.1, actividad 3; @tab-artefactos). Lo opcional es desarrollarlo como tercera aplicación de ciencias (ley de Little), que refuerza el nivel Destacado de C5. Cadena de dimensionamiento del piloto con sus supuestos explícitos.],
  fuentes: [Informe E2, «Dimensionamiento»; PRD §2.3. *Observación abierta de E1* (PRD §16.1, R1-C2): los supuestos de adopción del 2 % y DAU/MAU no tienen fuente.],
)

El dimensionamiento es una cadena de supuestos que termina en las cuotas de los niveles gratuitos (PRD §2.3; E2, lámina 3). Usa la ley de Little, $L = lambda W$: en un sistema estable, el número medio de elementos dentro del sistema ($L$) es la tasa de llegada ($lambda$) por el tiempo medio de permanencia ($W$). Se aplica dos veces: a las ofertas, que permanecen un día, y a las sesiones, que duran minutos.

#tabla([Memoria de cálculo del dimensionamiento del piloto])[
  #data-table(
    columns: (25%, 20%, 55%),
    header: ([Magnitud], [Valor], [Cálculo y origen]),
    [Población objetivo], [≈ 25 000], [*Hipótesis* (SRS §2.3; población por confirmar, P-5)],
    [Usuarios activos al mes (MAU)], [500], [2 % de adopción. *Hipótesis*],
    [Usuarios activos al día (DAU)], [100], [DAU/MAU = 0,2. *Hipótesis*],
    [Publicaciones por día ($lambda_o$)], [50], [La mitad de los DAU publica una vez. *Hipótesis*, la más débil],
    [Ofertas activas ($L_o$)], [≈ 50; pico 150], [Little: $L_o = lambda_o W_o = 50 "/día" times 1 "día"$. El pico de 3× es supuesto de diseño],
    [Consultas geográficas por día], [≈ 1 500], [100 DAU × 3 sesiones × 5 consultas],
    [Consultas en hora punta], [≈ 300/h ≈ 5/min], [20 % del tráfico diario entre 13 y 14 h],
    [Sesiones en hora punta ($lambda_s$)], [60/h], [300 consultas/h ÷ 5 consultas por sesión],
    [Usuarios concurrentes ($L_s$)], [5 → diseño 10, estrés 50], [Little: $L_s = 60 "/h" times 5 "min" = 5$; margen 2× para diseño],
    [Fotos], [25 MB/día; 75 MB vivos en el pico], [50 × 500 KB; 150 × 500 KB, en R2],
    [Base de datos], [< 1 MB en el pico], [150 ofertas × ≈ 1 KB, más votos y cuentas],
    [Egress de la base], [0,64 GB/mes (13 % de 5 GB)], [*Medido* en la PoC (E2, lámina 7); la carga usada en la medición sigue por confirmar (P-6)],
    [Ejecuciones de la purga], [1 440/mes], [Cada 30 min (P-39): 48 al día × 30 días (spec 009, casos límite)],
  )
] <tab-dimensionamiento>

*Consecuencias para el diseño.* Con unas 5 consultas por minuto en la hora punta, el rendimiento de la API no es el problema; lo que limita son las cuotas gratuitas (E2, lámina 3). Por cómputo se dejó Neon (≈ 111 CU-h estimadas frente a 100 gratuitas; ADR-001) y en Supabase la cuota crítica es el egress, medido en 13 %. Por eso las fotos van a R2 y no a la base (constitución I), y el mapa se refresca a pedido y no por sondeo (ADR-006; spec 005, research D7). La concurrencia de diseño (10 usuarios) y la de estrés (50) son las cargas de la prueba k6 de RNF-R-1 (PRD §6.1).

*Efecto de la aprobación previa sobre $W_o$.* Las 24 h corren desde la creación y no desde la aprobación (P-2, PRD §13.3). El tiempo que una oferta pasa visible es entonces $24 "h" - W_"espera"$, donde $W_"espera"$ es la espera en la cola de moderación. Las ofertas visibles son menos que las 50 que da Little para las ofertas en la base, y la diferencia crece con la demora de los moderadores (R-15). La base, en cambio, sí guarda las 50 (más las pendientes y rechazadas) hasta la purga.

*Validez.* Todas las cifras de la cadena salvo el egress son hipótesis. La corrección de E1 observó que la población, la adopción del 2 %, la razón DAU/MAU y la tasa de publicación no tienen fuente (PRD §16.1, R1-C2), y la observación sigue abierta: la validación con usuarios que podía contrastarlas no se ejecutó (PRD §14.4). Si un supuesto cambia, se recalcula la cadena desde ese punto. La holgura es amplia: incluso con diez veces las publicaciones, las fotos vivas en el pico serían 750 MB, bajo los 10 GB de R2 (PRD §10.1).

== Estructura de la implementación <implementacion>

#guia(
  criterio: [C6 · 10 % (KPI 1.3): «implementación descrita a nivel de componentes y responsabilidades».],
  exige: [Estructura de la implementación y tecnologías (enunciado §6, E4).],
  fuentes: [`README.md` (estructura y stack); `specs/001` a `specs/006` (una especificación por funcionalidad); `apps/api/app/routers/`, `apps/web/src/`; ADR-008 (Tailwind).],
)

=== Stack

El sistema implementa la alternativa ALT-1 de E2, PWA con API propia (PRD §9.1). Las versiones de la PWA son las del `package-lock.json`; las de la API, los rangos de `requirements.txt`.

#tabla([Tecnologías de la implementación])[
  #data-table(
    columns: (20%, 40%, 40%),
    header: ([Capa], [Tecnología y versión], [Para qué]),
    [PWA], [React 18.3.1, TypeScript 5.9.3 (`strict`), Vite 5.4.21, React Router 6.30.6, vite-plugin-pwa 2.0.0], [Interfaz y rutas; build estático; manifiesto y service worker que precachea solo el shell (PR \#30)],
    [Mapa], [Leaflet 1.9.4, react-leaflet 4.2.1, Leaflet.markercluster 1.5.3], [Mapa base OpenStreetMap (CARTO como respaldo) y agrupación de marcadores (RF-4)],
    [Estilos], [Tailwind CSS 4.3.5 (ADR-008), lucide-react 1.73.0, Inter; Bricolage Grotesque en títulos desde el rediseño (ADR-010, PR \#42)], [Estilos, íconos y tipografía],
    [Pruebas de la PWA], [Vitest 2.1.9, ESLint 9.39.5], [Pruebas unitarias y lint],
    [API], [Python 3.12, FastAPI (`>=0.115`), Pydantic Settings, psycopg 3 (`>=3.2`)], [API REST serverless en Vercel; consultas SQL parametrizadas],
    [Seguridad], [argon2-cffi (`>=23.1`), PyJWT (`>=2.9`), email-validator], [Hash de contraseñas, sesiones y validación de correos (CI-2)],
    [Fotos], [boto3 (`>=1.36`), python-multipart], [Subida a R2 por su API compatible con S3; recepción `multipart/form-data`],
    [Pruebas de la API], [Pytest, pytest-cov, httpx, Flake8], [Pruebas unitarias y de integración contra PostGIS; lint],
    [Base de datos], [PostgreSQL 17 + PostGIS (3.3.7 en Supabase, 3.5 en local)], [Esquema, tipo `geography` e índice GiST (`db/migrations/README.md`)],
    [Purga y respaldo], [GitHub Actions (`schedule`), `curl`, `pg_dump` y `pg_restore` 17 (imagen `postgres:17-alpine`), AWS CLI contra R2], [Purga cada 30 min y copia horaria a un bucket privado de R2 (spec 009, research D6 y D9)],
  )
] <tab-stack>

=== Componentes y responsabilidades

El repositorio separa la PWA (`apps/web`), la API (`apps/api`), el esquema (`db/migrations`) y la integración continua (`.github/workflows`), como fija la constitución. Dentro de cada aplicación, cada funcionalidad tiene su carpeta o su router, lo que permitió que seis personas trabajaran en ramas paralelas sin editar los mismos archivos (`docs/plan-desarrollo.md` §4).

#tabla([Componentes y responsabilidades])[
  #data-table(
    columns: (22%, 28%, 30%, 20%),
    header: ([Componente], [Ubicación en el repositorio], [Responsabilidad], [RF que atiende]),
    [Estructura de la PWA], [`apps/web/src/App.tsx`, `shell/`, `ui/`], [Rutas, encabezado, navegación inferior (Mapa, Publicar, Lista) y estilos comunes], [Todos],
    [Sesión en el cliente], [`apps/web/src/sesion/`, `paginas/Registro.tsx`, `paginas/InicioSesion.tsx`], [Registro, inicio de sesión, guarda del token y rutas que exigen cuenta o rol], [RF-14],
    [Captura], [`apps/web/src/captura/`], [Cámara o galería; redimensión a 1280 px en el lado mayor; WebP o JPEG ≤ 500 KB; detector de GPS en EXIF; geolocalización y pin], [RF-1, RF-2],
    [Publicación en el cliente], [`apps/web/src/publicar/`], [Formulario, validación (1 a 140 caracteres, categoría, área de servicio), borrador en memoria e `id` generado en el cliente], [RF-3],
    [Mapa y lista], [`apps/web/src/components/Mapa.tsx`, `mapa/`, `lista/`], [Consulta de ofertas cercanas, agrupación, teselas con respaldo, Haversine y refresco], [RF-4, RF-5],
    [Ficha], [`apps/web/src/ficha/`], [Detalle, «hace X» y «quedan Y», aviso de disponibilidad, «Ir al local» y botón «Reportar esta oferta» con los cuatro motivos (`Reportar.tsx`)], [RF-7, RF-9],
    [Cola en el cliente], [`apps/web/src/moderacion/`], [Lista de pendientes por antigüedad; aprobar o rechazar; sección «Ocultas por contenido inapropiado» con «Suspender a quien publicó» y «Restaurar» (`Revisiones.tsx`)], [RF-15, RF-9, RF-13],
    [Aviso de la cuenta], [`apps/web/src/publicar/AvisoCuenta.tsx`, `sesion/`], [Aviso con 2 advertencias en 24 h y fecha de término de la suspensión al entrar a Publicar], [RF-13],
    [Instalación como PWA], [`apps/web/src/pwa/`, `public/iconos/`, `vercel.json`], [Manifiesto con íconos, service worker sin `runtimeCaching` (API, fotos y teselas van siempre a la red) y recarga a la versión nueva solo en pantallas de consulta (PR \#30)], [Transversal],
    [Núcleo de la API], [`apps/api/app/main.py`, `config.py`, `db.py`, `registro.py`], [CORS, `/health` sin base, conexión al pooler y una línea JSON por solicitud sin datos personales (RNF-M-3)], [Transversal],
    [Identidad], [`apps/api/app/seguridad.py`, `identidad.py`, `routers/auth.py`], [Argon2id, JWT, lectura de la cuenta y de su estado efectivo (suspensión vigente) en cada solicitud; `/auth/registro`, `/auth/sesion`, `/auth/yo` con advertencias y `suspendida_hasta`], [RF-14, RF-13],
    [Control de la cuenta], [`apps/api/app/control_cuenta.py`], [Ventana de 3 publicaciones en 10 min, advertencias en 24 h y suspensión de 7 días como evento en `evento_emisor`], [RF-11, RF-13],
    [Reportes], [`apps/api/app/routers/reportes.py`], [`POST /ofertas/{id}/reportes`; ocultamiento con 3 reportes o 1 de contenido inapropiado; `GET /moderacion/revisiones`, `suspender` y `restaurar`], [RF-9, RF-13],
    [Purga], [`apps/api/app/purga.py`, `routers/purga.py`, `fotos.py`], [`GET` y `POST /purga` con token: borra ofertas vencidas en cualquier estado con sus reportes, confirmaciones y foto, eventos de más de 90 días y fotos huérfanas; responde solo conteos], [RF-10],
    [Publicación y fotos], [`apps/api/app/routers/ofertas.py`, `fotos.py`], [`POST /ofertas` multipart; valida tamaño, tipo y área; aplica la ventana de RF-11; guarda la foto (disco local o R2) y la oferta `pendiente` con su evento; sirve las categorías], [RF-3, RF-11],
    [Consultas públicas], [`apps/api/app/routers/consultas.py`], [`POST /ofertas/cercanas` (GeoJSON) y `GET /ofertas/{id}`; solo `aprobada` y vigente, sin cuenta], [RF-4, RF-5, RF-7],
    [Moderación], [`apps/api/app/routers/moderacion.py`], [`GET /moderacion/cola`, `POST /moderacion/ofertas/{id}/aprobar` y `/rechazar`; revisión única (409 al segundo)], [RF-15],
    [Esquema], [`db/migrations/0001` a `0004`], [Seis tablas con seguridad por filas, índices GiST y B-tree, siete categorías provisionales; la `0004` agrega el estado `oculta`, `n_reportes`, `revision_pendiente` e `inapropiado_desestimado`, sin tablas nuevas], [Todos],
    [Respaldo], [`db/respaldo/respaldar.sh`, `restaurar.sh`], [`pg_dump` de datos de `usuario`, `evento_emisor` y `categoria` a R2 con 7 días de retención; restauración sobre las migraciones (ADR-007)], [RNF-D-2],
    [Purga programada], [`.github/workflows/purga-respaldo.yml`; cron diario en `apps/api/vercel.json`], [Llama a `/purga` a los :17 y :47 de cada hora y respalda a los :17, en un solo job; falla y avisa por correo si hay alerta], [RF-10, RNF-D-2],
    [Integración continua], [`.github/workflows/ci.yml`], [Flake8 y Pytest contra PostGIS; respaldo y restauración de prueba; ESLint, tipos, Vitest y build], [—],
    [Entorno local], [`docker-compose.yml`, `apps/*/Dockerfile`], [PostGIS, API y PWA en contenedores, sin cuentas en la nube (RNF-P-1)], [—],
  )
] <tab-componentes>

=== Módulos por especificación

Cada funcionalidad se construyó con Spec Kit: especificación, plan con decisiones (`research.md`), tareas e implementación (AGENTS.md, «Spec Kit»). La asignación es la del PRD §14.3; el avance de la 001 a la 007, el de `specs/README.md` al 07-12-2026, y el de la 008 a la 012, el de sus `tasks.md` y los pull requests que las integraron el 09-12-2026.

#tabla([Especificaciones y estado de la construcción])[
  #data-table(
    columns: (25%, 13%, 16%, 46%),
    header: ([Especificación], [RF], [Responsable], [Estado]),
    [001 · Cuentas y sesión], [RF-14], [D. Soto], [Integrada; 31 de 33 tareas. Falta cobertura de `seguridad.py` e `identidad.py` y latencia desplegada],
    [002 · Captura de foto y ubicación], [RF-1, RF-2], [J. San Martín], [Integrada; 23 de 28. Faltan validaciones en teléfonos reales y cobertura],
    [003 · Publicar una oferta], [RF-3], [A. Bustos], [Integrada; 25 de 27. Faltan la prueba en teléfonos y comprobar el área de servicio sobre OpenStreetMap],
    [004 · Cola de aprobación], [RF-15], [A. Ibacache], [Integrada; 13 de 17. Faltan el `quickstart` contra la base local y la prueba en un teléfono],
    [005 · Mapa y lista], [RF-4, RF-5], [C. Figueroa], [Integrada; 17 de 19. Faltan el `quickstart` y el aviso de recortes],
    [006 · Despliegue e integración continua], [—], [M. Figueroa], [CI y despliegue del 17-11-2026 registrados en `main` (pull request \#18, integrado el 09-12-2026); 17 de 32 tareas. Falta, entre otras, comprobar que Vercel despliega solo al integrar a `main` (T032)],
    [007 · Ficha de detalle y ruta], [RF-7], [D. Soto], [Integrada el 07-12-2026 y validada en navegador; 16 de 17. Falta «Ir al local» en Android e iPhone. Desplegada con el release \#35 (PRD §14.4)],
    [008 · Reportes, advertencias y límites], [RF-9, RF-11, RF-13], [J. San Martín (según la autoría de los commits; el PRD §14.3 no la asigna)], [Integrada el 09-12-2026 (PR \#26) con la migración `0004`; 17 de 18 tareas. Falta el recorrido manual en un navegador (T018). Desplegada con el release \#35, con la `0004` aplicada en Supabase],
    [009 · Purga y respaldo], [RF-10; RNF-D-2], [J. San Martín (según la autoría de los commits; el PRD §14.3 no la asigna)], [Integrada el 09-12-2026 (PR \#28); 23 de 26 tareas. Faltan PostGIS local (T001; las pruebas de integración corrieron en el CI), el bucket y los secretos del respaldo (T025) y validar en producción (T026). La purga corre en producción desde el release \#35; el respaldo no],
    [010 · Filtros, confirmaciones y búsqueda], [RF-6, RF-8, RF-12 (Should)], [J. San Martín (según la autoría de los commits; el PRD §14.3 no la asigna)], [Solo RF-8: integrada el 09-12-2026 (PR \#38); 7 de 8 tareas. Falta el recorrido en un navegador (T008). RF-6 y RF-12 quedaron fuera de su plan: los construyó en el cliente el rediseño de ADR-010, integrado el 09-12-2026 (PR \#42)],
    [011 · Baja voluntaria de cuenta], [RF-14; SRS §5.3], [J. San Martín (según la autoría de los commits; el PRD §14.3 no la asigna)], [Integrada el 09-12-2026 (PR \#39), solo la API y sin migración. La pantalla `/cuenta` y su cliente pasaron al rediseño de ADR-010 (T006 a T008), integrado el 09-12-2026 (PR \#42). El PR registra un recorrido en local; T014 sigue sin marcar],
    [012 · Mis publicaciones (API)], [RF-3, RF-13; P-33], [J. San Martín (según la autoría de los commits; el PRD §14.3 no la asigna)], [Integrada el 09-12-2026 (PR \#40), solo la API y sin migración. La pantalla llegó con el rediseño de ADR-010 (PR \#42), cuyo recorrido en local usó los datos del seed; T007 sigue sin marcar y falta decidir el índice por `oferta.user_id` (T008)],
  )
] <tab-specs>

Al cierre, los 12 RF Must están construidos en `main` y sus pruebas pasan en el CI: RF-1, RF-2, RF-3, RF-4, RF-5, RF-7, RF-14 y RF-15, más RF-9, RF-11 y RF-13 (spec 008, PR \#26) y RF-10 (spec 009, PR \#28), junto con el respaldo de RNF-D-2 (spec 009). Los 12 están en producción desde el primer release (PR \#35, 09-12-2026), con la `0004` aplicada; el respaldo horario es lo único de la 009 que no corre allí (@despliegue). El mismo 09-12-2026 se integraron la 010 (solo RF-8), la 011 y la 012 (PR \#38 a \#40); con ellas, el CI de `main` pasa 299 pruebas de la API con 96 % de cobertura y 177 de la PWA (corrida 48250079898, commit `a9285db`). Ninguna de las tres está en producción. La 007, la 008 y la 009 no estaban en la asignación del PRD §14.3: se escribieron el 07-12-2026 como backlog. La 007 la implementó D. Soto y la 008 y la 009, J. San Martín, autores de sus commits en `main`.

*Spec 008: reportes, límite y advertencias (RF-9, RF-11, RF-13).* `POST /ofertas/{id}/reportes` recibe uno de los cuatro motivos («agotada», «precio falso», «spam» y «contenido inapropiado»). Tres reportes de cuentas distintas pasan la oferta a `oculta` (P-4), y un reporte por contenido inapropiado la oculta de inmediato y la deja en revisión de un moderador (RB-5, P-34), que decide «Suspender a quien publicó» (7 días) o «Restaurar». Un reporte duplicado recibe 409; uno sobre la oferta propia, 403, y uno sobre una oferta no aprobada o vencida, 404 (spec 008, research D2 a D5). Cada oferta ocultada por tres reportes suma una advertencia a quien la publicó, salvo que todos sean «agotada» (RB-7); con la tercera advertencia en 24 h deslizantes (P-12) la cuenta queda suspendida 7 días y la suspensión se levanta sola (P-13); el rechazo del moderador no advierte (P-33). `/auth/yo` devuelve las advertencias y la fecha de término de la suspensión, y la PWA avisa al entrar a Publicar. El límite de publicaciones se describe en @ciencia-2. La migración `0004_reportes_control_cuenta.sql` agrega `oculta` al check de `oferta.estado` y las columnas `n_reportes`, `revision_pendiente` e `inapropiado_desestimado`, sin tablas nuevas (research D1). Las pruebas `test_reportes.py`, `test_limite.py` y `test_advertencias.py` suman 50 casos en el commit `7798140` (@tab-inventario-pruebas). Dos puntos siguen abiertos: el recorrido manual en un navegador (T018) y la duración de la suspensión que decide el moderador, fijada en 7 días como P-13 y por confirmar con el equipo (research D5). El PRD se contradice en RF-9: el §5.1 (FA-1) suspende con un segundo reporte que ratifica, y RB-5 y P-34 (§13.5) dejan la decisión al moderador; la 008 siguió el §13.5, que rige sobre el resto (research D5).

*Spec 009: purga y respaldo (RF-10, RNF-D-2).* `POST /purga`, y `GET` para el cron de Vercel, exige `Authorization: Bearer` con `PURGA_TOKEN` o `CRON_SECRET`. Borra toda oferta con `expires_at` pasado o con 24 h desde la creación, en cualquier estado (incluida `oculta`), con sus reportes y confirmaciones en cascada y su foto en R2; borra los `evento_emisor` de más de 90 días (P-14) y barre las fotos huérfanas de más de 24 h (spec 009, research D2 y D5). Es idempotente, procesa lotes de 500 ofertas y registra solo conteos (D4, D11). La foto se borra antes que la fila: si R2 falla, la fila queda y la ejecución siguiente reintenta (D3). El workflow `.github/workflows/purga-respaldo.yml` la invoca a los :17 y :47 de cada hora en un solo job, y un cron diario de Vercel (`23 6 * * *`) la llama como respaldo (D6, D7; PRD §9.2). Si al terminar queda una oferta vencida hace más de 40 min, la respuesta trae `alerta` y el workflow falla, con lo que GitHub envía un correo (D8). A los :17 el mismo job corre `db/respaldo/respaldar.sh`: `pg_dump --format=custom --data-only` de solo `usuario`, `evento_emisor` y `categoria` (ADR-007) a un bucket privado de R2, con 7 días de retención; `restaurar.sh` aplica las migraciones y restaura los datos en una base nueva (D9, D10). Con ejecuciones cada 30 min, una oferta se borra entre 24 h y 24 h 30 min después de creada, más el atraso del cron (D2). La purga y el respaldo están construidos y probados en el CI; en producción corre la purga desde el release \#35, y el respaldo se omite con un aviso mientras falte su bucket en R2 (@despliegue).

=== Decisiones de implementación

Las decisiones que fijan el comportamiento quedaron en el `research.md` de cada especificación y, cuando precisan el PRD, en su §13.3. Las de mayor efecto sobre el diseño:

#tabla([Decisiones de implementación con efecto sobre el diseño])[
  #data-table(
    columns: (30%, 50%, 20%),
    header: ([Decisión], [Por qué], [Fuente]),
    [Argon2id en vez de bcrypt], [Recomendación vigente de OWASP; sin el límite de 72 bytes], [Spec 001, D1],
    [Token en la cabecera `Authorization`, no en cookie], [PWA y API en subdominios distintos de `vercel.app`; Safari iOS bloquea cookies de terceros], [Spec 001, D3],
    [La cuenta se lee de la base en cada solicitud], [Un JWT no se revoca al suspender la cuenta], [Spec 001, D4],
    [Formato de foto según capacidad del navegador], [WebP si el navegador lo genera, JPEG si no; no depende del `User-Agent`], [Spec 002, D3],
    [La foto viaja en `POST /ofertas` como `multipart/form-data`], [Una sola solicitud; la API valida tamaño (413) y tipo por los bytes iniciales (415)], [Spec 003, D1 y D6],
    [Dos backends de fotos, `local` y `r2`], [Desarrollo y CI sin nube; en Vercel sin `r2` la API responde 503 en vez de guardar en disco temporal], [Spec 003, D2],
    [Foto guardada antes de la transacción, con compensación], [Si la inserción falla se borra la foto; si también falla el borrado, la purga debe barrerla], [Spec 003, D4],
    [`id` de la oferta generado en el cliente], [Reintentar no duplica la oferta], [Spec 003, D9],
    [Área de servicio rectangular Tomé–Lota], [Lat. −37,15 a −36,50; lon. −73,25 a −72,85; provisional], [Spec 003, D7; P-24],
    [Revisión única por `UPDATE` condicionado], [Si dos moderadores deciden a la vez, el segundo recibe 409], [Spec 004, D3],
    [La posición viaja en el cuerpo de `POST /ofertas/cercanas`], [No queda en la URL ni en los registros de Vercel (Ley 21.719)], [Spec 005, D1; P-37],
    [Respuesta en GeoJSON con `distancia_m`], [RFC 7946 (RNF-C-2) y referencia geodésica para CI-1], [Spec 005, D2],
    [Sin caché de borde en respuestas con ofertas], [Respetar los ≤ 5 s de RF-3 y el ocultamiento inmediato de RF-9], [ADR-006],
    [Respaldo de teselas en CARTO tras 3 errores seguidos de OSM], [Mitigación de R-6], [Spec 005, D9],
    [Ficha con 404 genérico], [No revelar si una oferta existió o fue rechazada], [Spec 007, D4],
    [«Ir al local» con la URL universal de Google Maps], [Un solo enlace abre la app o el navegador en Android e iPhone], [Spec 007, D6],
    [Reporte con la oferta bloqueada y un solo `UPDATE … RETURNING`; cuenta del autor con `for no key update`], [Los reportes concurrentes no se pierden ni ocultan dos veces, y no se interbloquean al revisar la clave foránea], [Spec 008, D3],
    [Ventana de RF-11 contada dos veces, la segunda con la fila de la cuenta bloqueada], [TC-08 exige 3 aceptadas y 17 rechazadas con 20 publicaciones concurrentes], [Spec 008, D6],
    [Suspensión como evento en `evento_emisor`, no como columna], [Se levanta sola a los 7 días sin tarea programada ni dato nuevo en `usuario`], [Spec 008, D7],
    [«Restaurar» desestima el reporte de contenido inapropiado], [Un reporte malicioso no debe acercar la oferta al ocultamiento ni a su autor a una suspensión], [Spec 008, D5],
    [La purga es un endpoint de la API invocado con `curl`], [La API ya tiene la base y el bucket; GitHub no guarda las claves de fotos y cada ejecución cabe en un minuto facturable], [Spec 009, D1 y D6],
    [Criterio de purga por `expires_at` o por `created_at` + 24 h, sin mirar el estado], [El límite duro corre desde la creación y cubre `pendiente`, `rechazada` y `oculta`], [Spec 009, D2],
    [La foto se borra antes que la fila], [La fila sirve de cola de reintentos sin tabla nueva], [Spec 009, D3],
    [Respaldo de solo datos de tres tablas; el esquema sale de las migraciones], [Minimización (ADR-007): las ofertas y las fotos no se respaldan], [Spec 009, D9],
  )
] <tab-decisiones-impl>

== Despliegue reproducible y entornos <despliegue>

#guia(
  criterio: [C6 · 10 %: «despliegue reproducible y documentado, con entornos diferenciados. El repositorio permite instalar el sistema siguiendo el manual».],
  exige: [Despliegue reproducible (enunciado §6, E4). Distinguir el entorno local, el de previsualización y el de producción. El paso a paso va en el manual de instalación (Anexo E).],
  fuentes: [`specs/006-despliegue-ci/` (incluido `quickstart.md`); `docker-compose.yml`; `.github/workflows/ci.yml`; `apps/api/vercel.json`; AGENTS.md, «Comandos». El repositorio documenta `docker compose` (Docker); no hay registro de otro motor de contenedores.],
)

El sistema tiene tres entornos con la misma base de código. No hay entorno de previsualización: los despliegues de preview de Vercel se desactivaron a propósito, porque la API acepta un solo origen por entorno en `CORS_ORIGINS` y un preview tendría una dirección distinta (spec 006, research D6).

#tabla([Entornos del sistema])[
  #data-table(
    columns: (14%, 30%, 28%, 28%),
    header: ([Entorno], [Componentes], [Datos], [Cómo se levanta]),
    [Local], [`docker-compose.yml`: PostGIS 17-3.5 en `:5432`, API en `:8000` (≤ 512 MB, RNF-P-2) y PWA en `:5173`], [Base local; migraciones aplicadas al crear el volumen; fotos en disco (`FOTOS_BACKEND=local`)], [`docker compose up --build` (AGENTS.md)],
    [Integración continua], [GitHub Actions: trabajo `api` con servicio PostGIS 17-3.5 y trabajo `web`], [Base temporal con las migraciones `0001` a `0004`; clave de prueba], [En cada push a `main` y cada pull request (`.github/workflows/ci.yml`)],
    [Producción], [Vercel Hobby: proyecto `radarofertas-web` (`apps/web`) y `radarofertas-api` (`apps/api`, región `gru1`); Supabase Free en `sa-east-1`; bucket R2 `radarofertas-fotos`], [PostgreSQL 17.11 y PostGIS 3.3.7; fotos en R2 servidas por `r2.dev`], [Integración a `main` (rama de producción de los dos proyectos)],
  )
] <tab-entornos>

*Local.* `docker compose up --build` levanta los tres servicios; el de la base monta `db/migrations` en `docker-entrypoint-initdb.d`, así que el esquema se aplica solo al crear el volumen, y `docker compose down -v` lo reinicia (`db/migrations/README.md`). Es también la salida de contingencia de R-10: el mismo contenedor de la API sirve para migrar a otro proveedor (PRD §6.7). El 15-11-2026 se probó desde un volumen vacío en un computador del equipo: `/health` respondió 200 y las migraciones `0001` a `0003` quedaron aplicadas (spec 006, quickstart, registro). No se ha probado en una máquina limpia ni se midió el tiempo: tiempo de `docker compose up` en una máquina sin el repositorio, frente a la meta de 15 min de RNF-P-1: #pend(body: [Por confirmar (medición)]).

*Integración continua.* El trabajo de la API instala las dependencias con Python 3.12, aplica cada `.sql` con `psql` sobre un PostGIS de servicio y corre Flake8 y `pytest --cov=app`, y desde la 009 un paso de respaldo y restauración: con una oferta en la base, la copia trae solo `usuario`, `evento_emisor` y `categoria`, y restaurada en una base nueva desde las migraciones deja 1, 1 y 7 filas en esas tablas y 0 en `oferta` (spec 009, quickstart §6). El de la PWA corre con Node 22 `npm ci`, ESLint, `tsc --noEmit`, Vitest y el build (`.github/workflows/ci.yml`). El 15-11-2026 se comprobó que un pull request correcto pasa los dos trabajos y que una prueba que falla a propósito marca el trabajo como fallido (spec 006, quickstart, registro). La protección de `main` que haría obligatorios los dos trabajos no está configurada (AGENTS.md): con el repositorio privado en GitHub Free, la protección de ramas no estaría disponible (`docs/plan-desarrollo.md` §1.5; P-21).

*Producción.* La PWA y la API son dos proyectos de Vercel, cada uno con su directorio raíz y su `vercel.json`: la PWA reescribe toda ruta a `index.html`; la API reescribe toda ruta a la función `api/index.py`, que expone la aplicación ASGI, y se ubica en `gru1` (São Paulo), junto a la base de Supabase en `sa-east-1` (spec 006, research D2; contracts/entornos.md). Las variables se cargan en el panel de Vercel, nunca en el repositorio; las secretas son `DATABASE_URL` (pooler de Supabase, puerto 6543), `JWT_SECRET` y las dos claves de R2 (spec 006, contracts/entornos.md). Las migraciones se aplican a mano en Supabase y se registran en `db/migrations/README.md`; `0001` a `0003` están aplicadas, con fecha exacta por confirmar, y la `0004` de la 008 no (PR \#26).

El registro del despliegue está en `specs/006-despliegue-ci/quickstart.md`, integrado a `main` el 09-12-2026 con el pull request \#18 (PRD §14.4). Las direcciones públicas y la lista de variables están en AGENTS.md, «Producción»:

#tabla([Registro del despliegue en producción])[
  #data-table(
    columns: (12%, 58%, 30%),
    header: ([Fecha], [Qué se comprobó], [Quién]),
    [15-11-2026], [Base de Supabase por el pooler: seis tablas con seguridad por filas, 7 categorías, índices de `oferta`; PostgreSQL 17.11 y PostGIS 3.3.7. Bucket de R2 con la API local: 201 al publicar, foto legible por la dirección pública, bucket sin listado], [D. Soto],
    [17-11-2026], [Proyectos de Vercel creados con las variables cargadas; previews desactivados en los dos y acceso a las variables de sistema activado en la API], [J. San Martín],
    [17-11-2026], [Dos ofertas publicadas con la API desplegada, guardadas en Supabase y con la foto en R2. Por confirmar si fue desde un teléfono con datos móviles], [D. Soto],
    [17-11-2026], [`/health` 200; `GET /ofertas/categorias` devolvió las 7 categorías; `POST /ofertas/cercanas` devolvió las dos ofertas aprobadas; `/auth/yo` y `POST /ofertas` sin sesión, 401. Con `curl` desde un computador], [Agente (Claude Code), a pedido del equipo],
    [17-11-2026], [Foto servida por la dirección pública (`image/webp`, sin GPS ni EXIF de cámara); la raíz del bucket no lista objetos], [Agente (Claude Code), a pedido del equipo],
    [17-11-2026], [CORS: el origen de la PWA se acepta y `https://ejemplo.com` se rechaza; la PWA publicada apunta a la API publicada; HTTP redirige a HTTPS (308)], [Agente (Claude Code), a pedido del equipo],
    [17-11-2026], [Sin secretos en el repositorio ni en su historial; `apps/api/.env` ignorado por git], [Agente (Claude Code), a pedido del equipo],
  )
] <tab-registro-despliegue>

La producción seguía respondiendo al cierre. En la medición del 09-12-2026, diez solicitudes `GET` secuenciales desde una red doméstica en Chile a `/health` respondieron 200 todas, con mediana de 0,449 s y un máximo de 2,001 s en la primera de la serie; a `/ofertas/categorias`, 200 todas, con mediana de 0,478 s. Son tiempos de extremo a extremo que incluyen la red de quien mide; no reemplazan la prueba de carga de RNF-R-1 ni la de arranque en frío de RNF-R-4, que se discuten en @medicion-rnf. En la misma fecha, y antes de integrar el PR \#30, el build de la PWA (`npm run build`) tardó 2,3 s sin errores y produjo un `dist/` de 684 KB, con un paquete JavaScript principal de 414,30 kB (126,60 kB comprimido con gzip).

Quedan sin evidencia, y por eso no se declaran como hechos (spec 006, tasks.md; `specs/README.md`):

- *Despliegue de integraciones de otros autores.* Con un repositorio privado en Vercel Hobby, la guía de Vercel indica que solo se despliegan los commits del dueño (spec 006, research D13; T032). Por eso producción se publica desde la rama `production` con un release que integra el dueño (ADR-009), como el PR \#35; que Vercel ignore las integraciones de otros a `production` no se ha comprobado.
- *Tiempo de despliegue.* RNF-P-3 fija 5 min o menos desde la integración hasta producción, a medir con tres integraciones reales (spec 006, research D11). En el primer release, la API respondía con el código nuevo unos 56 s después del merge, cota superior de una sola muestra (spec 006, `quickstart.md`, registro): #pend(body: [Por confirmar (medición): las otras dos muestras]).
- *Vuelta atrás.* El procedimiento es promover el despliegue anterior desde el panel de Vercel (spec 006, research D7); no hay registro de que se haya probado: #pend(body: [Por confirmar (medición): fecha y resultado de la prueba de vuelta atrás, `quickstart` §5]).
- *Carga desde un teléfono con datos móviles* (T012) y *publicación real con la foto abierta en una ventana privada* (T014).
- *Facturación en US\$ 0 y sin tarjeta* en los tres proveedores (T020), incluido si Cloudflare pidió un medio de pago al activar R2.
- *Lo integrado a `main` después del primer release*: las 010 a 012 (PR \#38 a \#40), el rediseño de ADR-010 (PR \#42) y los cambios de documentación, del workflow y de Vercel (PR \#36, \#37, \#41, \#43 y \#44). Se publicaron con el segundo release (ver abajo).

*Primer release a producción (09-12-2026).* El PR \#35 (`main → production`, ADR-009) llevó a producción la 007, la 008, la 009 y la PWA instalable; lo integró el dueño de la cuenta de Vercel a las 05:32:33 UTC, y `production` quedó en `33d9bfa`. Antes de integrarlo se aplicó la `0004` en Supabase con `psql` por el pooler, y una consulta posterior confirmó `oculta` en el _check_ de `oferta.estado` y las tres columnas nuevas (`db/migrations/README.md`). A las 05:33:29 UTC la API ya respondía con el código nuevo (`POST /purga` sin token, 401), y la prueba de humo dio `/health` y `/ofertas/categorias` con 200, reportar sin sesión con 401 y el manifiesto de la PWA con sus 3 íconos (spec 006, `quickstart.md`, registro). La primera purga en producción se lanzó a mano (`workflow_dispatch`, sin respaldo): respondió 200, borró 7 ofertas vencidas y sus 7 fotos, y después `oferta` quedó sin filas; el job duró 4 s (ejecución 48236956631; spec 009, `quickstart.md` §6). Con eso, el límite de 25 h de la constitución (principio IV) se cumple en producción mientras la purga siga corriendo; su primera ejecución programada: #pend(body: [Por confirmar]).

*Lo que falta en producción.*

+ *El respaldo horario* (RNF-D-2): crear el bucket privado de respaldos en R2 y cargar en GitHub `RESPALDO_DATABASE_URL` y las credenciales `R2_RESPALDO_*` (T025; spec 009, quickstart §1). Mientras falten, el workflow omite el respaldo con un aviso en vez de fallar (PR \#37), así que producción no tiene copia de la base y no llega un correo de falla.
+ *El `CRON_SECRET` del cron diario de Vercel*: #pend(body: [Por confirmar]).
+ *Validar en producción* (T026; spec 009, quickstart §4.1 a §4.6): respaldo real contra Supabase y R2, `pg_restore --list` de una copia real, RTO cronometrado, minutos facturables por ejecución y 168 copias a los 7 días; y el recorrido manual de la 008 (T018).

La 009 declara además dos riesgos que el equipo debe decidir (research D6): con el plan Free de GitHub la purga usa entre 1.440 y 1.488 de los 2.000 min/mes y el margen total queda entre 12 y 15 % según cuánto corra el CI, y si la cuota se agota se detienen la purga, el respaldo y el CI hasta el mes siguiente; y si GitHub atrasa o salta ejecuciones más de unos 30 min seguidos, una oferta puede pasar de las 25 h, con el cron diario de Vercel como cota de unas 48 h.

*Segundo release a producción (09-12-2026).* El PR \#45 (`main → production`) se integró a las 08:15:16 UTC, con merge `a67df86`, y trajo los PR \#37 a \#44, sin migraciones: la `0005` sigue libre. Los despliegues automáticos de Vercel fallaron en los dos proyectos con «Deployment rate limited — retry in 24 hours», por el cupo diario de Vercel Hobby, y producción siguió sirviendo `33d9bfa` sin caerse. Cerca de las 20:51 UTC se relanzaron a mano con la API de Vercel (`create_deployment` sobre la rama `production`, sha `a67df86`), y a las 20:52:20 UTC la API respondía con el código nuevo. La prueba de humo (20:52 a 21:00 UTC) dio `/health` 200; `GET /cuenta/ofertas` y `DELETE /auth/cuenta` sin sesión, 401; las confirmaciones de una oferta inexistente, 404, y confirmar sin sesión, 401; `POST /ofertas/cercanas` con `radio_km` 3, 200; y `/ofertas/categorias`, 200. En la PWA cargan `/`, `/cuenta`, `/mis-publicaciones` e `/ingresar`, con `theme-color` `#0f1d14`, la paleta de ADR-010, y CORS acepta su origen (spec 006, `quickstart.md`, registro). Este release no sirve como muestra de RNF-P-3, porque su despliegue no fue automático. Falta el recorrido con sesión en un navegador y en teléfonos. La lección quedó en `AGENTS.md`: desde el PR \#44 Vercel despliega solo `production`, para no gastar el cupo en vistas previas, y si un release vuelve a quedar limitado se relanza desde el panel o con la API, sin otro pull request.

El paso a paso para instalar el sistema desde cero, local y en producción, está en el manual de instalación (@anexo-instalacion), con las variables de cada entorno en @tab-variables.
