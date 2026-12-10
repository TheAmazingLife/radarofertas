# Data Model: Confirmación "Sigue disponible" (RF-8)

Modelo del PRD §8. Solo se describe lo que la Historia 2 usa. **Sin migración** (research D1).

## `confirmacion` (sin cambios)

Relación `confirma` del PRD §8.2, creada en `db/migrations/0001_esquema_inicial.sql`; seguridad por filas activada en la `0002`.

| Campo | Tipo | Regla |
|---|---|---|
| `user_id` | `uuid`, FK `usuario (id)` `on delete cascade` | La cuenta que confirma. Nunca sale en una respuesta (constitución II) |
| `oferta_id` | `uuid`, FK `oferta (id)` `on delete cascade` | Solo una oferta `aprobada` y vigente al momento de insertar (research D3) |
| `created_at` | `timestamptz`, `default now()` | Atributo de la relación (§8.2). No se expone |

PK (`user_id`, `oferta_id`): una cuenta confirma una oferta una sola vez (RF-8; FR-004). El segundo `insert` falla con `UniqueViolation` y la API responde 409.

Retención: muere con la oferta. La purga de la 009 borra la oferta y `confirmacion` cae por la cascada (PRD §8.4; `apps/api/app/purga.py`).

## Contador (derivado, no se guarda)

```text
n_confirmaciones(oferta)   = count(*) de confirmacion con oferta_id = oferta
confirmada(oferta, cuenta) = existe confirmacion con user_id = cuenta y oferta_id = oferta   (null sin sesión)
```

Se calcula en la misma consulta que comprueba que la oferta esté `aprobada` y vigente (research D2 y D3).

## `oferta` (sin cambios)

Se leen `estado`, `expires_at` y `user_id` (este último, para rechazar la autoconfirmación, research D4). Confirmar no cambia ninguna columna: ni `expires_at` ni `estado`.

## `usuario` (sin cambios)

Se usa `cuenta_actual` (`apps/api/app/identidad.py`): basta una sesión válida, aunque la cuenta esté suspendida (research D4).
