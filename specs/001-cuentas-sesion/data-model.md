# Data Model: Cuentas y sesión

## Usuario

Tabla `usuario`, ya creada por `db/migrations/0001_esquema_inicial.sql`. **Esta funcionalidad no cambia el esquema.** Fuente: PRD §8.1.

| Campo | Tipo | Regla | Origen |
|---|---|---|---|
| `id` | uuid | Lo genera la base de datos. Es lo único que viaja en el token | — |
| `email` | texto | Obligatorio. Se guarda sin espacios alrededor y en minúsculas. Único sin distinguir mayúsculas (índice `usuario_email_uk`). Formato de correo válido | FR-002, FR-004 |
| `password_hash` | texto | Obligatorio. Hash Argon2id; nunca la contraseña | FR-003 |
| `rol` | texto | `usuario` (por defecto) o `moderador`. No se cambia desde la aplicación | FR-007 |
| `estado` | texto | `activo` (por defecto) o `suspendido` | FR-007, FR-008 |
| `created_at` | fecha y hora | La fija la base de datos al crear la cuenta. Acredita la aceptación de los términos | FR-005 |

No se agrega ningún otro dato a la cuenta (constitución II).

### Reglas de validación de entrada

| Dato | Regla |
|---|---|
| Correo | Formato válido; hasta 254 caracteres |
| Contraseña | De 8 a 128 caracteres. No se guarda ni se registra en los logs |
| Aceptación de términos | Debe venir en verdadero; si no, no se crea la cuenta. No se guarda |

### Transiciones

```text
(registro) ──► rol = usuario, estado = activo
rol:     usuario ──► moderador      solo por el equipo, en la base de datos (P-1)
estado:  activo  ──► suspendido     lo producirá RF-13, después de E3; aquí solo se respeta
```

## Sesión (no se guarda)

La sesión no es una tabla. Es un token firmado que el cliente conserva.

| Dato del token | Contenido |
|---|---|
| `sub` | `id` de la cuenta |
| `iat` | Momento de emisión |
| `exp` | Emisión + 7 días (P-10) |

El token no contiene el correo, el rol ni el estado: esos tres se leen de `usuario` en cada solicitud protegida (research.md, D4).

## Relación con otras especificaciones

- **003 (publicar)** usa `usuario.id` como `oferta.user_id` y exige estado `activo`.
- **004 (cola de aprobación)** exige rol `moderador` y estado `activo`, y usa `usuario.id` como `oferta.revisado_por`.
- El borrado de una cuenta arrastra sus ofertas, reportes, confirmaciones y eventos (`on delete cascade` en la migración). La baja de cuenta está fuera de alcance (P-31).
