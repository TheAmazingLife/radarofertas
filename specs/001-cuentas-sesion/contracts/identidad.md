# Contrato interno de identidad

Lo que las especificaciones 003 (publicar) y 004 (cola de aprobación) reciben de esta. Es el contrato que conviene integrar a `main` primero.

## En la API

El módulo `app/identidad.py` expone tres dependencias de FastAPI. Las tres devuelven la cuenta leída de la base de datos en esa misma solicitud, nunca datos del token.

| Dependencia | Exige | Si no se cumple |
|---|---|---|
| `cuenta_actual` | Un token válido de una cuenta que existe | 401 |
| `cuenta_activa` | Lo anterior y estado `activo` | 401, o 403 si la cuenta está suspendida |
| `moderador` | Lo anterior y rol `moderador` | 401, o 403 si falta el rol o la cuenta está suspendida |

La cuenta que devuelven tiene `id`, `rol` y `estado`. No incluye el correo ni el hash: quien necesite el correo usa `GET /auth/yo`.

Uso previsto:

| Quién | Dependencia | Para qué |
|---|---|---|
| 003 · publicar una oferta | `cuenta_activa` | `oferta.user_id = cuenta.id`; una cuenta suspendida recibe 403 (PRD §9.3) |
| 004 · ver la cola, aprobar y rechazar | `moderador` | `oferta.revisado_por = cuenta.id` |
| 005 · mapa y lista | Ninguna | Las consultas públicas no piden cuenta (ADR-003) |

Reglas para quien las use:

- No leer el token directamente ni confiar en un rol que venga del cliente.
- No escribir en los logs el `id` de la cuenta junto a datos que permitan perfilarla, ni el correo.

## En la PWA

El módulo `src/sesion/` expone el estado de sesión a toda la aplicación.

| Elemento | Qué entrega |
|---|---|
| `useSesion()` | `cuenta` (o `null` si no hay sesión), `iniciar`, `registrar` y `cerrar` |
| `cuenta.rol` | Para mostrar u ocultar el acceso a la cola (004). Es solo presentación: quien autoriza es la API |
| Cliente de la API | Agrega la cabecera `Authorization` a las solicitudes protegidas y, ante un 401, cierra la sesión local y lleva a `/ingresar` |

Reglas para quien lo use:

- Una pantalla que exige cuenta (publicar, cola) redirige a `/ingresar` si no hay sesión y, al volver, no debe perder lo que la persona ya hizo (especificación 003, historia 3).
- Las pantallas públicas (mapa, lista) no llaman a `useSesion()` para decidir si muestran contenido.

## Cuenta de prueba mientras esto no esté integrado

Mientras `identidad.py` no esté en `main`, 003 y 004 pueden avanzar con una dependencia de reemplazo que devuelva una cuenta fija sembrada en la base local. Debe tener la misma forma (`id`, `rol`, `estado`) para que el cambio sea de una línea.
