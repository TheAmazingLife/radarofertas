# Quickstart: validar Cuentas y sesión

Guía para comprobar de punta a punta que la funcionalidad cumple la especificación. El contrato está en [contracts/auth.openapi.yaml](contracts/auth.openapi.yaml) y el modelo en [data-model.md](data-model.md).

## Requisitos

- Entorno local levantado (`docker compose up --build`, ver `AGENTS.md`) con la migración aplicada.
- `JWT_SECRET` definido en `apps/api/.env`.
- La PWA corriendo con `npm run dev` en `apps/web`.

## Pruebas automatizadas

```bash
# API, desde apps/api con el entorno virtual
python -m pytest --cov=app
python -m flake8

# PWA, desde apps/web
npm test
npm run typecheck
npm run lint
```

Resultado esperado: todo en verde, también en GitHub Actions.

## Validación manual de la API

Reemplaza `$API` por `http://localhost:8000`.

| # | Acción | Resultado esperado | Requisito |
|---|---|---|---|
| 1 | `POST $API/auth/registro` con un correo nuevo, contraseña de 8 o más caracteres y `acepta_terminos: true` | 201 con `token`, `expira_en` a 7 días y `cuenta` con rol `usuario` y estado `activo` | FR-001, FR-010 |
| 2 | Repetir el registro con el mismo correo en mayúsculas | 409; no se crea otra cuenta | FR-004 |
| 3 | Registro con `acepta_terminos: false` | 422; no se crea la cuenta | FR-005 |
| 4 | Registro con contraseña de 7 caracteres | 422 | Data model |
| 5 | `POST $API/auth/sesion` con las credenciales correctas | 200 con `token` | FR-006 |
| 6 | Inicio de sesión con contraseña incorrecta, y luego con un correo inexistente | 401 con el mismo mensaje en ambos casos | FR-006 |
| 7 | `GET $API/auth/yo` con `Authorization: Bearer <token>` | 200 con la cuenta | FR-007 |
| 8 | `GET $API/auth/yo` sin cabecera, y con un token alterado en un carácter | 401 en ambos | FR-009 |
| 9 | `GET $API/health` sin token | 200: lo público no pide cuenta | FR-011 |

## Validación en la base de datos

```sql
select * from usuario;
```

Resultado esperado: seis columnas (`id`, `email`, `password_hash`, `rol`, `estado`, `created_at`); el correo en minúsculas; `password_hash` empieza con `$argon2id$`; la contraseña no aparece en ninguna parte (FR-002, FR-003, SC-001).

## Validación del estado y del rol

Estas dos comprueban que la cuenta se lee de la base de datos en cada solicitud (FR-008). Necesitan una ruta protegida de prueba que use `cuenta_activa` y otra que use `moderador`; las pruebas automatizadas las definen.

| # | Acción | Resultado esperado |
|---|---|---|
| 10 | Con una sesión abierta, ejecutar `update usuario set estado = 'suspendido' where email = '...'` y llamar a la ruta que exige cuenta activa con el mismo token | 403, sin volver a iniciar sesión |
| 11 | Con una sesión de rol `usuario`, llamar a la ruta que exige moderador; luego `update usuario set rol = 'moderador' ...` y repetir con el mismo token | Primero 403; después 200 |

## Validación en la PWA

| # | Acción | Resultado esperado |
|---|---|---|
| 12 | Abrir `/` sin sesión | Se ve el mapa; no se pide iniciar sesión (SC-005) |
| 13 | Ir a `/registro`, completar y enviar sin marcar los términos | No se envía; se indica que hay que aceptarlos |
| 14 | Completar el registro | Queda con sesión abierta y vuelve al mapa |
| 15 | Recargar la página | La sesión sigue abierta |
| 16 | Cerrar sesión | Vuelve a ofrecer "Ingresar"; el token ya no está en el navegador |
| 17 | Abrir los enlaces a términos y a política de privacidad desde el registro | Cargan `/terminos` y `/privacidad` |

## Validación de los logs

Revisar la salida de la API después de las pruebas anteriores. Resultado esperado: una línea JSON por solicitud con identificador, método, ruta, código y latencia; ningún correo, contraseña ni token (constitución II; RNF-M-3).

## Por medir al desplegar

La latencia del registro y del inicio de sesión en Vercel (research.md, D1). Anotar el valor obtenido aquí; no hay una cifra previa.
