#import "../e4.typ": *

= Ciencias aplicadas y construcción <construccion>

#guia(
  criterio: [C5 · 10 % (KPI 1.2). Destacado: dos o más aplicaciones «con formulación, supuestos, procedimiento, resultados y su efecto verificado sobre el sistema», al nivel de ingeniería civil informática y «no de un uso instrumental de bibliotecas: se entiende qué se calculó, con qué validez y con qué límites».],
  exige: [Desarrollo de las dos aplicaciones de matemática o ciencias de la ingeniería, con supuestos y resultados (enunciado §6, E4; §4.2.3). Cada una sigue los mismos cinco apartados: formulación, supuestos, procedimiento, resultados, efecto y límites.],
  fuentes: [PRD §9.6 (CI-1, CI-2 y la ley de Little); SRS §2.7; informe E2, «Dimensionamiento» y «Aplicación de ciencias de la ingeniería»; E3, lámina «Ciencias».],
)

El SRS comprometió dos aplicaciones de ciencias de la ingeniería y E2 las mantuvo junto con el dimensionamiento por teoría de colas. Este capítulo desarrolla las dos primeras con el código que quedó en `main` y separa lo verificado de lo que falta medir. La tercera, la ley de Little, sostiene el dimensionamiento de @dimensionamiento.

== Aplicación 1: distancia ortodrómica e índice espacial <ciencia-1>

#guia(
  exige: [CI-1: fórmula de Haversine y consulta espacial con PostGIS + índice GiST, O(log n + k) frente a O(n). Validar con el error relativo ≤ 0,5 % frente a `ST_Distance` sobre `geography` y tiempos con 10², 10³ y 10⁴ ofertas, con y sin índice (PRD §9.6).],
  fuentes: [`apps/web/src/mapa/haversine.ts` y su prueba; REF-10 (Sinnott) en `refs.yml`.],
)

=== Formulación

El problema tiene dos partes. La lista (RF-5) debe ordenar las ofertas por cercanía y mostrar la distancia con un error relativo de 0,5 % o menos frente a la distancia geodésica (RF-5). El mapa y la lista deben recibir solo las ofertas aprobadas y vigentes dentro de un radio de 1, 3, 5 o 10 km (RB-8).

*Distancia en el cliente.* Para dos puntos de latitud $phi_1, phi_2$ y longitud $lambda_1, lambda_2$ (en radianes) sobre una esfera de radio $R$, la fórmula de Haversine @sinnott-haversine da la distancia del arco de círculo máximo:

$ h = sin^2((Delta phi) / 2) + cos phi_1 cos phi_2 sin^2((Delta lambda) / 2), quad d = 2 R arcsin(min(1, sqrt(h))) $ <eq-haversine>

con $R =$ 6 371 008,8 m, el radio medio de la Tierra que usa el código. El `min(1, …)` evita un `NaN` por redondeo cuando los puntos son casi antípodas. La fórmula se prefirió a la ley esférica de los cosenos porque, para distancias cortas, esta resta dos números casi iguales y pierde precisión; Haversine trabaja con el seno del semiángulo y se mantiene estable (@sinnott-haversine). En el piloto todas las distancias son de metros a pocos kilómetros, justo el caso en que esa diferencia importa.

*Selección en el servidor.* La API resuelve el radio con PostGIS sobre el tipo `geography`:

```sql
where o.estado = 'aprobada' and o.expires_at > now()
  and ST_DWithin(o.ubicacion, p.punto, %(radio_m)s)
order by distancia_m, o.id   -- distancia_m = ST_Distance(o.ubicacion, p.punto)
limit 500
```

`ST_Distance` sobre `geography` calcula la distancia sobre el elipsoide WGS 84, así que la respuesta trae en `distancia_m` una referencia geodésica para cada oferta. La columna `oferta.ubicacion` tiene un índice GiST desde la migración `0001` (`oferta_ubicacion_gist`). Sin índice, la consulta evalúa el predicado en las $n$ filas: $O(n)$. Con el índice, que organiza las cajas envolventes de los puntos en un árbol de tipo R, `ST_DWithin` descarta las ramas cuya caja no toca el radio y solo revisa las $k$ ofertas candidatas: $O(log n + k)$ en el caso esperado.

El reparto quedó así por decisión del equipo: el servidor filtra y entrega la geodésica; el cliente calcula Haversine para mostrar y ordenar la lista. Así CI-1 valida una fórmula que el sistema usa de verdad y no una función de biblioteca.

=== Supuestos y límites de validez

#tabla([Supuestos y límites de CI-1])[
  #data-table(
    columns: (30%, 70%),
    header: ([Supuesto], [Validez y límite]),
    [La Tierra es una esfera de radio $R$], [Es la aproximación de Haversine. El error frente al elipsoide WGS 84 es menor que 0,5 % según la literatura y depende de la dirección: a la latitud de Concepción la esfera de radio medio no coincide con los radios de curvatura del elipsoide en sentido norte–sur ni este–oeste, así que un tramo puede quedar sobreestimado y otro subestimado. Los resultados de abajo muestran los dos signos.],
    [La referencia es `ST_Distance` sobre `geography`], [Es la distancia geodésica que entrega PostGIS 3.3.7 en Supabase. CI-1 mide el modelo esférico contra esa referencia, no contra una medición en terreno.],
    [La posición de entrada es exacta], [No lo es: el GPS del teléfono tiene un error propio y la PWA pide ajustar el pin cuando la precisión es peor que 50 m (RF-2). Ese error domina sobre el del modelo: el 0,5 % de 300 m es 1,5 m.],
    [El orden de la lista coincide con el del servidor], [La API ordena por la geodésica desde el punto consultado; la lista vuelve a ordenar por Haversine desde la persona o desde el centro predefinido. Dos ofertas a distancias casi iguales pueden quedar en orden distinto, y una oferta al borde del radio puede mostrarse con una distancia levemente mayor que el radio. Es aceptable para el uso: la diferencia está dentro de la tolerancia de RF-5.],
    [El índice GiST conviene], [Con ~150 ofertas en el pico el índice puede no aportar: el planificador puede preferir recorrer la tabla. Por eso el PRD lo deja como provisional hasta medir.],
  )
] <tab-ci1-supuestos>

=== Procedimiento y resultados

La prueba `apps/web/src/mapa/haversine.test.ts` corre en Vitest en cada pull request. Tiene dos grupos de casos:

- *Propiedades de la esfera*, sin datos externos: distancia cero de un punto consigo mismo; un grado de meridiano y un grado de ecuador miden $R pi \/ 180$; un grado de paralelo fuera del ecuador es más corto; la función es simétrica; entre polos opuestos mide media circunferencia.
- *Precisión frente a PostGIS*: tres distancias de referencia desde el centro predefinido (−36,827; −73,0503), obtenidas con `ST_Distance(geography, geography)` en la base de desarrollo de Supabase el 15-11-2026, con tolerancia de 0,5 %.

#tabla([CI-1: Haversine frente a la geodésica de PostGIS])[
  #data-table(
    columns: (32%, 22%, 22%, 24%),
    header: ([Destino (lat; lon)], [`ST_Distance` (m)], [Haversine (m)], [Error relativo]),
    [−36,8243; −73,0503 (norte)], [299,63], [300,23], [+0,20 %],
    [−36,8314; −73,0383 (sureste)], [1 176,63], [1 174,77], [−0,16 %],
    [−36,7922; −73,0175 (noreste)], [4 845,69], [4 847,73], [+0,04 %],
  )
] <tab-ci1-resultados>

La columna `ST_Distance` está en la prueba. Las columnas Haversine y error se obtienen aplicando @eq-haversine a esos mismos puntos; coinciden con el error máximo de 0,20 % que el equipo informó en E3. Las tres quedan bajo la tolerancia de 0,5 %, con los dos signos que anticipa el supuesto de la esfera.

La segunda mitad de CI-1, el tiempo de la consulta con 10², 10³ y 10⁴ ofertas con y sin el índice GiST, se midió el 09-12-2026 en la base local, con la consulta de la API importada sin cambios y ofertas sintéticas generadas por un script, no con los datos de demostración del PR \#31, que tienen 23. El resultado está en @tab-gist: con 10² ofertas el índice no cambia el tiempo (p95 de 0,19 ms con y sin él); con 10⁴, el recorrido secuencial sube a un p95 de 18,14 ms y el índice lo deja en 2,72 ms. El plan confirma el modelo O(log n + k) frente a O(n): sin índice, PostgreSQL recorre todas las filas y el tiempo crece con n; con índice, crece con k, las filas dentro del radio. Para el volumen del piloto (150 ofertas en el pico) el índice no es necesario; se mantiene para que la consulta escale si el volumen crece, sin cambiar el código.

#tabla([Consulta de ofertas cercanas con y sin índice GiST (CI-1)])[
  #data-table(
    columns: (16%, 18%, 33%, 33%),
    header: ([Ofertas], [En el radio de 5 km], [Con GiST: p50 / p95], [Sin GiST (recorrido secuencial): p50 / p95]),
    [10²], [1], [0,12 / 0,19 ms], [0,17 / 0,19 ms],
    [10³], [34], [0,23 / 0,27 ms], [1,35 / 1,56 ms],
    [10⁴], [299], [2,22 / 2,72 ms], [14,08 / 18,14 ms],
  )
] <tab-gist>

Son tiempos de la base local (PostgreSQL 17.5 con PostGIS 3.5), 200 repeticiones por caso tras 20 de calentamiento, sin la red de por medio.

=== Efecto sobre el sistema

- *RF-5 se cumple en la parte verificable*: la lista ordena por Haversine y la distancia mostrada difiere 0,20 % o menos de la geodésica en los tres casos de referencia. El formato redondea a metros bajo 1 km y a un decimal desde ahí, una resolución más gruesa que el error del modelo.
- *El servidor no depende de Haversine*: el filtro del radio y la exclusión de ofertas no aprobadas o vencidas ocurren en la base, con la geodésica. Un error del cliente no puede mostrar ofertas que no correspondan.
- *El refresco del mapa reutiliza la fórmula*: al mover el mapa, la PWA consulta de nuevo solo si el centro sale del círculo ya cargado, medido con Haversine. Eso evita consultas innecesarias y cuida el egress, la cuota crítica (@dimensionamiento).
- *Escalabilidad verificada*: con 10⁴ ofertas, cien veces el volumen del piloto, la consulta con índice tarda 2,7 ms de p95 (@tab-gist), muy por debajo de los 400 ms de RNF-R-1.

== Aplicación 2: criptografía aplicada y control de tasa <ciencia-2>

#guia(
  exige: [CI-2: hash de contraseñas (bcrypt o Argon2), firma de sesiones (JWT) y ventana deslizante. Validar: 20 POST → 3 aceptados y 17 HTTP 429; hashes no reversibles; tokens vencidos o adulterados rechazados (PRD §9.6). Indicar la amenaza que aborda cada esquema y las garantías que ofrece (enunciado §4.2.3).],
  fuentes: [`apps/api/app/seguridad.py`, `apps/api/tests/test_seguridad.py` y `test_auth.py`.],
)

=== Formulación

CI-2 reúne tres esquemas. Cada uno responde a una amenaza distinta (@tab-ci2-amenazas).

*Derivación de claves con Argon2id.* La cuenta guarda solo el correo y $H = "Argon2id"(p, s; m, t, ell)$, donde $p$ es la contraseña, $s$ una sal aleatoria propia de cada hash, $m$ la memoria, $t$ el número de pasadas y $ell$ el paralelismo. El SRS admitía bcrypt o Argon2 (RNF-S-1); la especificación 001 eligió Argon2id porque es la primera recomendación vigente de OWASP para contraseñas y no tiene el límite de 72 bytes de bcrypt. El código usa `argon2-cffi` con sus parámetros por defecto. En la versión instalada en el entorno de desarrollo (25.1.0) esos parámetros son $m = 65 space 536$ KiB, $t = 3$, $ell = 4$, sal de 16 bytes y hash de 32 bytes, y quedan escritos dentro del propio hash (`$argon2id$v=19$m=65536,t=3,p=4$…`). `requirements.txt` admite un rango de versiones (`argon2-cffi>=23.1,<26`), así que el valor exacto en producción depende de la versión que instale Vercel. Si los parámetros cambian, `check_needs_rehash` permite rehacer el hash al iniciar sesión.

*Firma de la sesión con JWT (HS256).* El token es $T = B(h) . B(c) . "HMAC-SHA256"(K, B(h) . B(c))$, con $B$ la codificación base64url, $h$ la cabecera, $c$ las afirmaciones y $K$ la variable `JWT_SECRET` (32 caracteres o más; AGENTS.md). Las afirmaciones son solo `sub` (identificador de la cuenta), `iat` y `exp`, a 7 días. El verificador fija el algoritmo (`algorithms=["HS256"]`) y exige las tres afirmaciones.

*Límite de tasa con ventana deslizante.* Sea $E_u$ el conjunto de instantes en que la cuenta $u$ publicó, registrados en `evento_emisor`. Una publicación en el instante $t$ se acepta si

$ |{e in E_u : t - W < e <= t}| < N, quad N = 3, quad W = 600 "s" $ <eq-ventana>

y si no, se rechaza con HTTP 429 y un tiempo de espera $min{e in E_u : e > t - W} + W - t$ (RF-11, RB-6, RNF-S-2; ventana de 10 min fijada el 07-12-2026, C-16). A diferencia de una ventana fija, que con un corte en el minuto 10 admite hasta $2N$ publicaciones en un intervalo corto, la ventana deslizante garantiza como máximo $N$ en cualquier intervalo de largo $W$.

#tabla([Amenaza y garantía de cada esquema de CI-2])[
  #data-table(
    columns: (18%, 30%, 52%),
    header: ([Esquema], [Amenaza], [Garantía y límite]),
    [Argon2id], [Robo o filtración de la base: ataque de diccionario fuera de línea contra los hashes], [Cada intento le cuesta al atacante la memoria y el tiempo de $m$ y $t$; la sal impide tablas precalculadas y que dos contraseñas iguales den el mismo hash. *Límite*: una contraseña débil sigue siendo adivinable; el piso es de 8 caracteres.],
    [Hash de relleno], [Enumeración de cuentas por el tiempo de respuesta del inicio de sesión], [Si el correo no existe se verifica contra un hash fijo, así que el inicio de sesión tarda lo mismo. *Límite*: el registro sí revela que un correo existe (409), como pide la especificación.],
    [JWT HS256], [Suplantación o adulteración de la sesión], [Sin $K$ no se puede fabricar ni modificar un token válido; fijar el algoritmo evita que un token declare otro. *Límites*: el contenido es legible (por eso no lleva correo ni rol); un token no se revoca antes de vencer, lo que se compensa leyendo la cuenta de la base en cada solicitud; vive en `localStorage`, expuesto a un script inyectado.],
    [Ventana deslizante], [Publicación masiva o spam desde una cuenta], [Como máximo 3 publicaciones en cualquier intervalo de 10 min. *Límite*: no frena a quien abre varias cuentas; para eso están la aprobación previa (RF-15) y los reportes (RF-9).],
  )
] <tab-ci2-amenazas>

=== Supuestos y límites de validez

- *Secreto de la clave de firma.* Todas las garantías del JWT suponen que `JWT_SECRET` no se filtra. Vive solo en las variables del proyecto de Vercel; la revisión del 17-11-2026 no encontró secretos en el repositorio ni en su historial.
- *Costo del hash en una función serverless.* Los parámetros de Argon2id fijan cuánta memoria y tiempo consume cada registro e inicio de sesión. La especificación 001 dejó la latencia en Vercel por medir. En local, con 20 solicitudes a cada ruta, el registro tardó una mediana de 66 ms (p95 69 ms) y el inicio de sesión 64 ms (p95 67 ms), hash incluido. Un correo inexistente tarda lo mismo porque se verifica contra un hash de relleno (`hash_de_relleno` en `app/routers/auth.py`). En Vercel sigue sin medir: una función puede tener menos CPU que el computador de la medición.
- *Atomicidad de la ventana.* La @eq-ventana supone que el conteo y la inserción ocurren sin otra publicación de la misma cuenta en medio. Con solicitudes concurrentes, dos transacciones podrían contar 2 a la vez y pasar las dos; la especificación 008 lo evita bloqueando la fila de la cuenta antes del segundo conteo, de modo que las publicaciones de una misma cuenta se serializan sin frenar a las demás.
- *Reloj.* La ventana y el vencimiento del token se miden con el reloj del servidor y de la base; no dependen del reloj del teléfono.

=== Procedimiento y resultados

*Hash y tokens.* `apps/api/tests/test_seguridad.py` tiene 15 pruebas unitarias que no usan la base. Verifican que el hash empieza con `$argon2id$` y no contiene la contraseña; que dos hashes de la misma contraseña son distintos (sal); que la contraseña correcta verifica y otra no; que un hash mal formado no verifica; que el hash de relleno no verifica contraseñas reales; que el token lleva solo `sub`, `iat` y `exp` y vence a los 7 días; y que se rechazan los tokens vencidos, adulterados en un carácter, firmados con otra clave, sin vencimiento, con un `sub` que no es UUID o que no son un token. El equipo informó en E3 las 15 aprobadas. `apps/api/tests/test_auth.py` repite la verificación contra la API y PostGIS: `/auth/yo` responde 401 con un token adulterado o vencido, la cuenta guarda solo correo y hash, y los logs no contienen correo, contraseña ni token. Ambas corren en el CI en cada pull request.

*Ventana deslizante.* En E3 no estaba construida («la ventana deslizante llega con RF-11»). Se integró a `main` el 09-12-2026 con la especificación 008 (PR \#26): `apps/api/app/control_cuenta.py` cuenta los eventos `publicacion` de `evento_emisor` en los últimos 10 min, con el índice (`user_id`, `created_at`) de la tabla, y `apps/api/app/routers/ofertas.py` aplica el control. La espera es la de la @eq-ventana, redondeada hacia arriba a segundos; viaja en la cabecera `Retry-After` y en el mensaje «Podrás publicar de nuevo en N min». `apps/api/tests/test_limite.py` (11 casos en el commit `7798140`) verifica que la cuarta publicación recibe 429 con `Retry-After` sin guardar la foto, que los eventos de hace más de 10 min no cuentan, que un reintento con el mismo `id` no consume cupo y que una cuenta suspendida recibe 403. Incluye TC-08: 20 POST concurrentes de una cuenta dan 3 respuestas 201 y 17 con HTTP 429. Pasa contra PostGIS en el CI; en producción no se ha observado (D-4).

=== Efecto sobre el sistema

- *Minimización de datos (Ley 21.719, RNF-S-1)*: la tabla `usuario` guarda correo y hash, nada más; la prueba `test_registro_guarda_solo_correo_y_hash` lo verifica en cada cambio.
- *Suspensión inmediata*: como la API lee la cuenta en cada solicitud protegida, un cambio de estado o de rol rige sin esperar a que venza el token. Es la condición que necesita RF-13 para que una cuenta suspendida reciba 403 aunque su sesión siga abierta.
- *Moderación protegida*: las rutas de `/moderacion` exigen el rol `moderador` leído de la base.
- *Suspensión que se levanta sola*: la suspensión de RF-13 es un evento `suspension` en `evento_emisor`, y `identidad.cuenta_actual` calcula en cada solicitud si hay uno de los últimos 7 días. Una cuenta suspendida con su JWT vigente recibe 403 al publicar, y la suspensión termina sin tarea programada ni columna nueva en `usuario`.
- *Límite que queda*: la ventana no frena a quien abre varias cuentas (@tab-ci2-amenazas).

== Dimensionamiento de la carga <dimensionamiento>

#guia(
  exige: [Obligatorio: «dimensionar la carga esperada» y su memoria de cálculo forman parte del artefacto 3 (enunciado §4.1, actividad 3; @tab-artefactos). Lo opcional es desarrollarlo como tercera aplicación de ciencias (ley de Little), que refuerza el nivel Destacado de C5. Cadena de dimensionamiento del piloto con sus supuestos explícitos.],
  fuentes: [Informe E2, «Dimensionamiento»; PRD §2.3. *Observación abierta de E1* (PRD §16.1, R1-C2): los supuestos de adopción del 2 % y DAU/MAU no tienen fuente.],
)

El dimensionamiento es una cadena de supuestos que termina en las cuotas de los niveles gratuitos. Usa la ley de Little, $L = lambda W$: en un sistema estable, el número medio de elementos dentro del sistema ($L$) es la tasa de llegada ($lambda$) por el tiempo medio de permanencia ($W$). Se aplica dos veces: a las ofertas, que permanecen un día, y a las sesiones, que duran minutos.

#tabla([Memoria de cálculo del dimensionamiento del piloto])[
  #data-table(
    columns: (25%, 20%, 55%),
    header: ([Magnitud], [Valor], [Cálculo y origen]),
    [Población objetivo], [≈ 25 000], [*Hipótesis* (población por confirmar)],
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
    [Egress de la base], [0,64 GB/mes (13 % de 5 GB)], [*Medido* en la PoC; la carga usada en la medición sigue por confirmar],
    [Ejecuciones de la purga], [1 440/mes], [Cada 30 min: 48 al día × 30 días],
  )
] <tab-dimensionamiento>

*Consecuencias para el diseño.* Con unas 5 consultas por minuto en la hora punta, el rendimiento de la API no es el problema; lo que limita son las cuotas gratuitas. Por cómputo se dejó Neon (≈ 111 CU-h estimadas frente a 100 gratuitas; ADR-001) y en Supabase la cuota crítica es el egress, medido en 13 %. Por eso las fotos van a R2 y no a la base (constitución I), y el mapa se refresca a pedido y no por sondeo (ADR-006). La concurrencia de diseño (10 usuarios) y la de estrés (50) son las cargas de la prueba k6 de RNF-R-1.

*Efecto de la aprobación previa sobre $W_o$.* Las 24 h corren desde la creación y no desde la aprobación. El tiempo que una oferta pasa visible es entonces $24 "h" - W_"espera"$, donde $W_"espera"$ es la espera en la cola de moderación. Las ofertas visibles son menos que las 50 que da Little para las ofertas en la base, y la diferencia crece con la demora de los moderadores (R-15). La base, en cambio, sí guarda las 50 (más las pendientes y rechazadas) hasta la purga.

*Validez.* Todas las cifras de la cadena salvo el egress son hipótesis. La corrección de E1 observó que la población, la adopción del 2 %, la razón DAU/MAU y la tasa de publicación no tienen fuente, y la observación sigue abierta: la validación con usuarios que podía contrastarlas no se ejecutó. Si un supuesto cambia, se recalcula la cadena desde ese punto. La holgura es amplia: incluso con diez veces las publicaciones, las fotos vivas en el pico serían 750 MB, bajo los 10 GB de R2.

== Estructura de la implementación <implementacion>

#guia(
  criterio: [C6 · 10 % (KPI 1.3): «implementación descrita a nivel de componentes y responsabilidades».],
  exige: [Estructura de la implementación y tecnologías (enunciado §6, E4).],
  fuentes: [`README.md` (estructura y stack); `specs/001` a `specs/006` (una especificación por funcionalidad); `apps/api/app/routers/`, `apps/web/src/`; ADR-008 (Tailwind).],
)

=== Stack

El sistema implementa la alternativa ALT-1 de E2, PWA con API propia. Las versiones de la PWA son las del `package-lock.json`; las de la API, los rangos de `requirements.txt`.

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
    [Purga y respaldo], [GitHub Actions (`schedule`), `curl`, `pg_dump` y `pg_restore` 17 (imagen `postgres:17-alpine`), AWS CLI contra R2], [Purga cada 30 min y copia horaria a un bucket privado de R2],
  )
] <tab-stack>

=== Componentes y responsabilidades

El repositorio separa la PWA (`apps/web`), la API (`apps/api`), el esquema (`db/migrations`) y la integración continua (`.github/workflows`), como fija la constitución. Dentro de cada aplicación, cada funcionalidad tiene su carpeta o su router, lo que permitió que seis personas trabajaran en ramas paralelas sin editar los mismos archivos.

#tabla([Componentes y responsabilidades])[
  #data-table(
    columns: (20%, 27%, 38%, 15%),
    header: ([Componente], [Ubicación], [Responsabilidad], [RF]),
    [Captura y publicación], [`apps/web/src/captura/`, `publicar/`], [Foto ≤ 500 KB sin GPS, ubicación y pin; formulario, validación e `id` generado en el cliente para no duplicar al reintentar], [RF-1 a RF-3],
    [Mapa, lista y ficha], [`apps/web/src/mapa/`, `lista/`, `ficha/`], [Consulta por radio, agrupación, Haversine, filtros, detalle, ruta, reportes y confirmaciones], [RF-4 a RF-9, RF-12],
    [Sesión y cuenta], [`apps/web/src/sesion/`, `cuenta/`, `paginas/`], [Registro, inicio de sesión, rutas protegidas, baja y «Mis publicaciones»], [RF-13, RF-14],
    [Moderación en el cliente], [`apps/web/src/moderacion/`], [Cola por antigüedad; aprobar, rechazar; revisar ocultas por contenido inapropiado], [RF-15, RF-9],
    [Identidad y seguridad], [`apps/api/app/seguridad.py`, `identidad.py`, `routers/auth.py`], [Argon2id, JWT y lectura de la cuenta y su suspensión en cada solicitud], [RF-14, RF-13],
    [Publicación y fotos], [`apps/api/app/routers/ofertas.py`, `fotos.py`, `control_cuenta.py`], [Recepción multipart, validación, ventana de 3 en 10 min, foto en R2 y oferta `pendiente`], [RF-3, RF-11],
    [Consultas, moderación y reportes], [`apps/api/app/routers/consultas.py`, `moderacion.py`, `reportes.py`, `confirmaciones.py`], [Ofertas cercanas en GeoJSON; aprobación con revisión única; ocultamiento y suspensión], [RF-4 a RF-9, RF-13, RF-15],
    [Purga y respaldo], [`apps/api/app/purga.py`; `db/respaldo/`; `.github/workflows/purga-respaldo.yml`], [Borrado de lo vencido con su foto cada 30 min; copia horaria de lo que persiste (ADR-007)], [RF-10, RNF-D-2],
    [Esquema], [`db/migrations/0001` a `0004`], [Seis tablas con seguridad por filas, índice GiST y categorías], [Todos],
    [CI y entorno local], [`.github/workflows/ci.yml`; `docker-compose.yml`], [Lint, pruebas contra PostGIS y build; entorno local sin nube (RNF-P-1)], [—],
  )
] <tab-componentes>

=== Módulos por especificación

Cada funcionalidad se construyó con Spec Kit: especificación, plan con sus decisiones, tareas e implementación, una carpeta por funcionalidad en `specs/`. Son doce especificaciones, que el informe nombra por su número: 001 cuentas y sesión (RF-14), 002 foto y ubicación (RF-1, RF-2), 003 publicación (RF-3), 004 aprobación (RF-15), 005 mapa y lista (RF-4, RF-5), 006 despliegue y CI, 007 ficha y ruta (RF-7), 008 reportes, límite y advertencias (RF-9, RF-11, RF-13), 009 purga y respaldo (RF-10, RNF-D-2), 010 confirmaciones (RF-8), 011 baja de cuenta y 012 «Mis publicaciones». RF-6 y RF-12 llegaron con el rediseño de la PWA (ADR-010). El estado de cada una está en @tab-alcance.

=== Decisiones de implementación

Cada especificación registra sus decisiones de implementación. Estas son las que cambian el diseño o la operación:

#tabla([Decisiones de implementación con efecto sobre el diseño])[
  #data-table(
    columns: (30%, 50%, 20%),
    header: ([Decisión], [Por qué], [Especificación]),
    [Argon2id en vez de bcrypt], [Recomendación vigente de OWASP; sin el límite de 72 bytes], [001],
    [Token en la cabecera `Authorization`, no en cookie], [PWA y API en subdominios distintos de `vercel.app`; Safari iOS bloquea cookies de terceros], [001],
    [La cuenta se lee de la base en cada solicitud], [Un JWT no se revoca al suspender la cuenta], [001],
    [Formato de foto según capacidad del navegador], [WebP si el navegador lo genera, JPEG si no; no depende del `User-Agent`], [002],
    [Dos backends de fotos, `local` y `r2`], [Desarrollo y CI sin nube; en Vercel sin `r2` la API responde 503 en vez de guardar en disco temporal], [003],
    [`id` de la oferta generado en el cliente], [Reintentar no duplica la oferta], [003],
    [La posición viaja en el cuerpo de `POST /ofertas/cercanas`], [No queda en la URL ni en los registros de Vercel (Ley 21.719)], [005],
    [Sin caché de borde en respuestas con ofertas], [Respetar los ≤ 5 s de RF-3 y el ocultamiento inmediato de RF-9], [ADR-006],
    [Suspensión como evento en `evento_emisor`, no como columna], [Se levanta sola a los 7 días sin tarea programada ni dato nuevo en `usuario`], [008],
    [La purga es un endpoint de la API invocado con `curl`], [La API ya tiene la base y el bucket; GitHub no guarda las claves de fotos y cada ejecución cabe en un minuto facturable], [009],
    [Criterio de purga por `expires_at` o por `created_at` + 24 h, sin mirar el estado], [El límite duro corre desde la creación y cubre `pendiente`, `rechazada` y `oculta`], [009],
    [Respaldo de solo datos de tres tablas; el esquema sale de las migraciones], [Minimización (ADR-007): las ofertas y las fotos no se respaldan], [009],
  )
] <tab-decisiones-impl>

== Despliegue reproducible y entornos <despliegue>

#guia(
  criterio: [C6 · 10 %: «despliegue reproducible y documentado, con entornos diferenciados. El repositorio permite instalar el sistema siguiendo el manual».],
  exige: [Despliegue reproducible (enunciado §6, E4). Distinguir el entorno local, el de previsualización y el de producción. El paso a paso va en el manual de instalación (Anexo E).],
  fuentes: [`specs/006-despliegue-ci/` (incluido `quickstart.md`); `docker-compose.yml`; `.github/workflows/ci.yml`; `apps/api/vercel.json`; AGENTS.md, «Comandos». El repositorio documenta `docker compose` (Docker); no hay registro de otro motor de contenedores.],
)

El sistema tiene tres entornos con la misma base de código. No hay entorno de previsualización: los despliegues de preview de Vercel se desactivaron a propósito, porque la API acepta un solo origen por entorno en `CORS_ORIGINS` y un preview tendría una dirección distinta.

#tabla([Entornos del sistema])[
  #data-table(
    columns: (14%, 30%, 28%, 28%),
    header: ([Entorno], [Componentes], [Datos], [Cómo se levanta]),
    [Local], [`docker-compose.yml`: PostGIS 17-3.5 en `:5432`, API en `:8000` (≤ 512 MB, RNF-P-2) y PWA en `:5173`], [Base local; migraciones aplicadas al crear el volumen; fotos en disco (`FOTOS_BACKEND=local`)], [`docker compose up --build` (AGENTS.md)],
    [Integración continua], [GitHub Actions: trabajo `api` con servicio PostGIS 17-3.5 y trabajo `web`], [Base temporal con las migraciones `0001` a `0004`; clave de prueba], [En cada push a `main` y cada pull request (`.github/workflows/ci.yml`)],
    [Producción], [Vercel Hobby: proyecto `radarofertas-web` (`apps/web`) y `radarofertas-api` (`apps/api`, región `gru1`); Supabase Free en `sa-east-1`; bucket R2 `radarofertas-fotos`], [PostgreSQL 17.11 y PostGIS 3.3.7; fotos en R2 servidas por `r2.dev`], [Release `main → production` (ADR-009)],
  )
] <tab-entornos>

*Local.* `docker compose up --build` levanta los tres servicios y aplica las migraciones al crear el volumen; `docker compose down -v` lo reinicia. Es también la salida de contingencia de R-10: el mismo contenedor de la API sirve para migrar de proveedor. El 15-11-2026 se probó desde un volumen vacío. Para las mediciones del 09-12-2026 (@medicion-rnf) se usaron por separado, con Podman, la imagen de PostGIS y la de la API que define ese archivo, sin correr `docker compose`; el arranque completo en una máquina limpia (meta de 15 min, RNF-P-1) no se midió.

*Integración continua.* En cada pull request, el trabajo de la API aplica las migraciones sobre un PostGIS temporal y corre Flake8, Pytest y una prueba de respaldo y restauración; el de la PWA corre ESLint, la verificación de tipos, Vitest y el build (`.github/workflows/ci.yml`). Una prueba que falla a propósito marcó el trabajo como fallido. Falta hacer obligatorios los dos trabajos antes de integrar (protección de `main`).

*Producción.* La PWA y la API son dos proyectos de Vercel; la API corre en `gru1` (São Paulo), junto a la base de Supabase en `sa-east-1`. Las variables secretas se cargan en el panel de Vercel, nunca en el repositorio (@tab-variables); las migraciones se aplican a mano en Supabase y se registran en `db/migrations/README.md`.

*Releases.* Integrar a `main` no publica nada: producción se publica desde la rama `production` con un pull request `main → production` que integra el dueño de la cuenta de Vercel, porque Vercel Hobby solo despliega sus commits en un repositorio privado (ADR-009, en propuesta). Antes de integrarlo se aplican en Supabase las migraciones pendientes; la vuelta atrás es _Instant Rollback_ de Vercel, que no revierte la base. El primer release fue el PR \#35 (09-12-2026). La comprobación del despliegue paso a paso está en `specs/006-despliegue-ci/quickstart.md`; lo que falta probar (tiempo de despliegue, vuelta atrás) está en la deuda técnica (@tab-deuda).

*Segundo release a producción (09-12-2026).* El PR \#45 (`main → production`) se integró a las 08:15:16 UTC, con merge `a67df86`, y trajo los PR \#37 a \#44, sin migraciones: la `0005` sigue libre. Los despliegues automáticos de Vercel fallaron en los dos proyectos con «Deployment rate limited — retry in 24 hours», por el cupo diario de Vercel Hobby, y producción siguió sirviendo `33d9bfa` sin caerse. Cerca de las 20:51 UTC se relanzaron a mano con la API de Vercel (`create_deployment` sobre la rama `production`, sha `a67df86`), y a las 20:52:20 UTC la API respondía con el código nuevo. La prueba de humo (20:52 a 21:00 UTC) dio `/health` 200; `GET /cuenta/ofertas` y `DELETE /auth/cuenta` sin sesión, 401; las confirmaciones de una oferta inexistente, 404, y confirmar sin sesión, 401; `POST /ofertas/cercanas` con `radio_km` 3, 200; y `/ofertas/categorias`, 200. En la PWA cargan `/`, `/cuenta`, `/mis-publicaciones` e `/ingresar`, con `theme-color` `#0f1d14`, la paleta de ADR-010, y CORS acepta su origen. Este release no sirve como muestra de RNF-P-3, porque su despliegue no fue automático. Falta el recorrido con sesión en un navegador y en teléfonos. La lección quedó en `AGENTS.md`: desde el PR \#44 Vercel despliega solo `production`, para no gastar el cupo en vistas previas, y si un release vuelve a quedar limitado se relanza desde el panel o con la API, sin otro pull request.

El paso a paso para instalar el sistema desde cero, local y en producción, está en el manual de instalación (#link(<anexo-instalacion>)[Anexo E]), con las variables de cada entorno en @tab-variables.
