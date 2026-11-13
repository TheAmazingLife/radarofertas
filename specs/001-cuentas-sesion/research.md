# Research: Cuentas y sesión

Decisiones técnicas del plan, con su razón y las alternativas descartadas. Ninguna cifra de rendimiento aquí está medida; lo que haya que medir se indica.

## D1. Hash de contraseñas: Argon2id

- **Decision**: Argon2id con la biblioteca `argon2-cffi` y sus parámetros por defecto. La verificación reemplaza el hash si los parámetros cambian en el futuro (`check_needs_rehash`).
- **Rationale**: el PRD admite "bcrypt o Argon2" (RNF-S-1, CI-2). Argon2id es la primera recomendación vigente de OWASP para contraseñas, no tiene el límite de 72 bytes de bcrypt y la biblioteca trae binarios para Linux, macOS y Windows, así que se instala igual en Vercel y en los computadores del equipo.
- **Alternatives considered**: bcrypt (válido y más liviano; exige cuidar el límite de 72 bytes); PBKDF2 de la biblioteca estándar (sin dependencia, pero más débil frente a hardware dedicado); Supabase Auth (resuelve también el correo de verificación, pero mueve las cuentas fuera de la tabla `usuario` del MER y cambia la arquitectura de E2: exigiría un ADR).
- **Por medir**: la latencia del registro y del inicio de sesión en Vercel. Si el hash resulta demasiado lento en la función serverless, se bajan los parámetros hasta el mínimo que recomienda OWASP y se anota el valor medido.
- **Nota**: el registro de riesgos nombra "bcrypt" en la mitigación de R-11 (E2 L12). Al adoptar Argon2id hay que actualizar ese texto en el PRD. Aplicar CI-2 exige además poder explicar el esquema elegido, la amenaza que aborda y sus límites (Enunciado §4.2.3).

## D2. Sesión: token firmado (JWT) de 7 días

- **Decision**: JWT firmado con HS256 mediante `PyJWT`. Contiene solo el identificador de la cuenta (`sub`), la emisión (`iat`) y el vencimiento (`exp`) a 7 días. La clave va en la variable de entorno `JWT_SECRET`.
- **Rationale**: el PRD y E2 ya comprometen JWT (PRD §9.2; CI-2), y los 7 días son la decisión de P-10 (PRD §13.3). El token no lleva correo ni rol: el correo es un dato personal y el rol puede cambiar.
- **Alternatives considered**: sesiones guardadas en la base de datos (permiten revocar, pero agregan una tabla y una escritura por inicio de sesión; la API dejó de ser "sin estado" en E2); token de corta duración con token de refresco (más seguro ante robo, pero es más código del que cabe antes de E3).

## D3. El token viaja en la cabecera `Authorization`, guardado en el navegador

- **Decision**: el cliente guarda el token en `localStorage` y lo envía como `Authorization: Bearer`. Cerrar sesión borra el token en el cliente; no hay endpoint de cierre.
- **Rationale**: la PWA y la API se publican como proyectos separados en subdominios de `vercel.app`, que los navegadores tratan como sitios distintos; una cookie de sesión sería de terceros y Safari iOS la bloquea. La cabecera funciona igual en local y en producción.
- **Alternatives considered**: cookie `HttpOnly` (protege el token ante XSS, pero necesita que la PWA y la API compartan dominio; se puede lograr con una reescritura en el despliegue, que es decisión de la especificación 006).
- **Riesgo asumido**: un script inyectado podría leer el token. Lo mitigan React, que escapa el texto por defecto, y la validación de entradas (RNF-S-5). Si 006 deja ambos bajo un mismo dominio, conviene migrar a cookie `HttpOnly`.

## D4. La cuenta se lee de la base de datos en cada solicitud protegida

- **Decision**: la dependencia `cuenta_actual` valida el token y luego consulta `usuario` por su identificador. `cuenta_activa` exige estado `activo`; `moderador` exige además el rol.
- **Rationale**: cumple FR-008 (el estado se consulta aunque la sesión siga abierta) y evita el problema que señaló la Guía E2: un JWT no se revoca solo cuando la cuenta se suspende. De paso, un cambio de rol hecho en la base de datos rige de inmediato y una cuenta borrada deja de autenticar.
- **Alternatives considered**: llevar rol y estado dentro del token (ahorra una consulta, pero quedan obsoletos hasta 7 días). El volumen del piloto (PRD §2.3) no justifica ese ahorro.

## D5. Códigos de respuesta

- **Decision**: 401 cuando falta el token o es inválido, vencido o de una cuenta que ya no existe; 403 cuando la cuenta está suspendida o no tiene el rol; 409 cuando el correo ya está registrado; 422 ante datos mal formados.
- **Rationale**: es la convención de HTTP y coincide con la secuencia de E2 (cuenta suspendida → 403; PRD §9.3).

## D6. Correo y contraseña

- **Decision**: el correo se guarda sin espacios alrededor y en minúsculas; su formato se valida con `email-validator`, sin consultar el DNS. La contraseña acepta de 8 a 128 caracteres.
- **Rationale**: el índice único de la migración ya compara en minúsculas; normalizar al guardar evita duplicados y simplifica las consultas. El máximo de 128 impide que una contraseña gigante se use para sobrecargar el hash. El mínimo de 8 es el supuesto declarado en la especificación.
- **Alternatives considered**: reglas de composición (mayúsculas, símbolos): agregan fricción y las guías actuales no las recomiendan.

## D7. No revelar qué correos existen al iniciar sesión

- **Decision**: el inicio de sesión responde el mismo 401 y el mismo mensaje para un correo inexistente y para una contraseña incorrecta, y calcula un hash de relleno cuando el correo no existe, para que el tiempo de respuesta no lo delate.
- **Rationale**: escenario 2 de la historia 2 de la especificación.
- **Límite conocido**: el registro sí revela que un correo existe (responde 409 y sugiere iniciar sesión), como pide la especificación. Evitarlo exigiría un correo de verificación, que está fuera de alcance (P-31).

## D8. Pruebas de integración contra PostGIS real

- **Decision**: las pruebas de los endpoints corren contra una base PostGIS con las migraciones aplicadas: la de `docker compose` en local y un contenedor de servicio en GitHub Actions. Cada prueba limpia la tabla `usuario`.
- **Rationale**: el índice único en minúsculas y los `check` de la tabla son parte del comportamiento que se prueba; un doble de la base de datos no los ejerce. Las especificaciones 003, 004 y 005 necesitan lo mismo (PostGIS), así que el servicio del CI se configura una vez.
- **Alternatives considered**: SQLite en memoria (no tiene PostGIS ni `gen_random_uuid`); simular la conexión (prueba el simulacro, no el SQL).

## D9. Rutas en la PWA

- **Decision**: `react-router-dom` con las rutas `/` (mapa), `/registro`, `/ingresar`, `/terminos` y `/privacidad`.
- **Rationale**: las pantallas de 003 y 004 también necesitan rutas; decidirlo aquí evita que cada rama lo resuelva distinto. Los términos y la política deben ser páginas enlazables (PRD §11).
- **Pendiente fuera de este plan**: el texto de los términos y de la política de privacidad. Las páginas se crean con un aviso de "texto por redactar"; el equipo debe publicarlo antes del 01-12-2026.

## Fuera de alcance, anotado para después

- Límite de intentos de inicio de sesión. Sin él, la contraseña mínima de 8 caracteres es la única defensa contra el ensayo masivo. Una API sin estado necesita guardar los intentos en la base de datos; se evalúa junto con RF-11.
- Verificación de correo, recuperación de contraseña y baja de cuenta (P-31); eliminación de cuentas inactivas (P-43).
