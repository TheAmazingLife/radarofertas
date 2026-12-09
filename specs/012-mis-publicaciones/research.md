# Research: Mis publicaciones (API)

**Fecha**: 2026-12-09 · **Especificación**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Decisiones de plan. Lo que el PRD ya decidió se cita y no se reabre: P-4 y P-34 (§13.5), la purga de la 009 y el precio en la descripción (003 D12). P-33 se reabre solo en lo de la vista propia (spec, Contexto).

## D1. Ruta `GET /cuenta/ofertas` en un router propio

- **Decisión**: `GET /cuenta/ofertas`, sin parámetros, en `apps/api/app/routers/mis_ofertas.py` (prefijo `/cuenta`). `main.py` solo suma el import y un `include_router`.
- **Razón**:
  - `GET /ofertas/mias` chocaría con `GET /ofertas/{oferta_id}` de la 007: FastAPI resuelve por orden de registro y `consultas.py` responde 404 a un id que no es UUID. Funcionaría registrando el router antes, pero dependería del orden de `main.py`, que tres ramas tocan a la vez (010, 011 y esta).
  - `/cuenta/...` no tiene rutas hoy. La 011 usa `DELETE /auth/cuenta`, otro camino.
  - El archivo no se llama `cuenta.py` porque la 011 (rama `011-baja-cuenta`) ya crea `routers/cuenta.py`; así las dos ramas no editan el mismo archivo.
- **Alternativas**: `GET /auth/yo/ofertas` (mezcla la sesión con el contenido y `auth.py` lo toca la 011); `GET /ofertas?mias=1` (choca con el estilo de la 005, que usa `POST /ofertas/cercanas`).

## D2. Qué ofertas: las de la cuenta creadas hace menos de 25 h

- **Decisión**: `where o.user_id = <cuenta> and o.created_at > now() - interval '25 hours'`, en cualquier estado.
- **Razón**: la purga (009) borra lo vencido (`expires_at` pasado o 24 h desde la creación) cada 30 min, así que en la práctica la condición coincide con "lo que la purga todavía no borró". El corte explícito en 25 h garantiza la constitución IV aunque la purga se atrase o falle: la vista nunca muestra algo que debió borrarse.
- **Vencidas no purgadas**: entre las 24 h y la purga, la oferta sigue en la lista con `vigente = false` (D6). Así la persona ve que su oferta terminó en vez de verla desaparecer sin aviso.
- **Alternativas**: filtrar `expires_at > now()` (oculta las vencidas, que todavía son información útil para quien publicó); no filtrar por tiempo (depende de que la purga corra a tiempo).

## D3. Acepta cuentas suspendidas

- **Decisión**: la dependencia es `cuenta_actual`, no `cuenta_activa`.
- **Razón**: la suspensión es de publicar (RF-11 EX-1, RF-13). Una cuenta suspendida es justo la que más necesita ver qué ofertas se ocultaron. Igual criterio que el reporte en la 008 (D2) y la baja en la 011.

## D4. Forma de la respuesta

- **Decisión**: arreglo JSON plano, como `GET /moderacion/cola` (004). Cada elemento: `id`, `descripcion`, `categoria` (`id`, `nombre`, `icono_slug`, como la 005/007), `foto_url` (con `url_publica`, `FOTOS_URL_BASE`), `lat`, `lon` (como la ficha de la 007), `estado`, `en_revision`, `vigente`, `created_at`, `expires_at`.
- **`en_revision`**: `estado = 'oculta' and revision_pendiente`. La condición sobre `estado` evita marcar una oferta restaurada si la marca quedara en `true` por un error; la 008 la pasa a `false` al decidir.
- **Qué no va, y por qué**:
  - `user_id`, `revisado_por`, `revisado_at`: identifican cuentas o al moderador (constitución II; 004 FR-008).
  - `n_reportes` y los motivos de los reportes: no son de otra cuenta, pero con pocos reportes ayudan a adivinar quién reportó. Lo que la persona necesita saber está en `estado` y `en_revision`. Si el equipo quiere mostrar el conteo, se agrega sin romper el contrato (**Por confirmar**).
  - Motivo de rechazo: no existe en el modelo (P-33).
  - Precio aparte: va en la descripción y `precio_ref` queda nulo (003 D12).
  - Nombre o dirección del local: el modelo no los tiene (PRD §8).

## D5. Orden y tope

- **Decisión**: `order by created_at desc, id desc` y `limit 100`.
- **Razón**: lo reciente es lo que la persona busca. El tope evita una respuesta sin cota. Con RF-11 (3 publicaciones en 10 min) el máximo teórico en 25 h es 450; en un uso normal no se llega a 100. **Valor propuesto, no medido; Por confirmar**. Sin paginación: no se justifica para el piloto.

## D6. `vigente` lo calcula la base

- **Decisión**: `vigente = expires_at > now()` en el `select`.
- **Razón**: no depende del reloj del teléfono, como `espera_segundos` en la 004. El cliente igual recibe `expires_at` para mostrar cuánto falta.

## D7. Sin migración; índice por `user_id` Por confirmar

- **Decisión**: no se crea migración (la `0005` queda libre). Las columnas necesarias existen desde la `0001` y la `0004`.
- **Índice**: `oferta` no tiene índice por `user_id`; la consulta recorre la tabla. Con el volumen esperado (pico de 150 ofertas vivas, PRD §2.3) no debería notarse, pero no se ha medido. Un `create index oferta_user_id_idx on oferta (user_id)` queda **Por confirmar**: si se adopta, va en una migración nueva, compatible hacia atrás (ADR-009). También serviría a la baja de la 011 y al borrado en cascada de una cuenta.

## D8. Errores y logs

- **Decisión**: 401 con el texto de `cuenta_actual` ("Inicia sesión para continuar."); 503 "No pudimos cargar tus publicaciones. Inténtalo de nuevo." si la base falla en la consulta. El log de error lleva solo el tipo de la excepción, como `consultas.py`. `Cache-Control: no-store` en la respuesta 200 (ADR-006).
- **Límite conocido**: si la base falla dentro de `cuenta_actual` (antes de la consulta), la API responde 500, igual que el resto de las rutas con sesión. No se cambia aquí: `identidad.py` es de la 001.
