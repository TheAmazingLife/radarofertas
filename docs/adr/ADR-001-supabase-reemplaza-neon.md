# ADR-001 · Supabase reemplaza a Neon como PostgreSQL + PostGIS

| Campo | Valor |
|---|---|
| Estado | **Aceptada**. Lo que se respalda (consecuencia negativa 1) lo reemplaza [ADR-007](ADR-007-respaldo-solo-lo-que-persiste.md) |
| Fecha | 2026-10-18 |
| Decide | Alonso Bustos (líder técnico) |
| Iteración | 1 (para E3, criterio C1) |
| Alcance | Solo el proveedor de la base de datos de ALT-1. La PWA, la API FastAPI en Vercel, Cloudflare R2 para fotos y la purga en GitHub Actions no cambian. |

## Contexto

El SRS v1.0.0 (E1) eligió **Neon Free** para PostgreSQL + PostGIS. Su plan gratuito limita el cómputo a **100 CU-h al mes por proyecto**. Si se superan, el cómputo se **suspende hasta el siguiente período**: no hay cobro, pero el servicio se cae.

El dimensionamiento del SRS (§2.3) estima **~111 CU-h/mes**:
- Hay una consulta cada ~34 s durante 14 h diarias, así que Neon nunca alcanza sus 5 min de inactividad para escalar a cero.
- Eso da 14 h × 30 días × 0,25 CU + purga.
- El resultado queda **11 % sobre la cuota**: es el riesgo **R-12** (probabilidad media, impacto alto).
- La escala a cero de Neon Free no se puede desactivar, y el plan de pago (Launch, ~US$ 12/mes) viola la restricción *cost* (US$ 0/mes).

## Disparador

Un riesgo registrado (R-12) cuya estimación ya superaba la cuota, sumado a la revisión de la documentación oficial de proveedores el 18-10-2026. **No es una medición**: la PoC aún no se ejecutaba. El efecto se verifica con la PoC (ver abajo).

> **Nota para E3:** el enunciado (§4.2.2) nombra como disparadores una medición fallida, una prueba fallida, la retroalimentación de un usuario, un riesgo *materializado* o una observación de la revisión. Aquí el disparador es una estimación que ya superaba la cuota, no un riesgo materializado.
> - Para que la iteración se sostenga en E3 hay que presentar el **efecto verificado** con mediciones de la PoC (egress, arranque en frío y respaldo).
> - También conviene mostrar la estimación de CU-h que la motivó.
> - Cuenta como diferencia respecto del diseño de la semana 8 (SRS v1.0.0), que es la referencia que fija el enunciado para E3.

## Alternativas consideradas

| Opción | Costo | Problema |
|---|---|---|
| **A. Seguir en Neon Free** y aplicar las mitigaciones de R-12: purga solo en horario comercial, caché de borde, operar días hábiles | US$ 0 | La estimación sigue sobre la cuota; las mitigaciones reducen horas de servicio o dependen de supuestos no medidos. Si fallan, el servicio se cae a fin de mes. |
| **B. Neon Launch** (pago por uso) | ~US$ 12/mes | Viola la restricción *cost*. |
| **C. Supabase Free solo como PostgreSQL** (sin Auth, Storage ni Data API de Supabase) | US$ 0 | Sin backups ni PITR; conexión directa solo IPv6; pausa tras 7 días sin actividad; 500 MB de BD. Todo es resoluble (ver Consecuencias). |
| D. Postgres en contenedor propio (VPS) | US$ 6–12/mes | Viola *cost* y obliga a administrar un servidor (es el problema de ALT-4). |

## Decisión

**Opción C.** Se usa **Supabase Free como PostgreSQL + PostGIS administrado**, en la región **São Paulo (sa-east-1)**, junto a las funciones de Vercel en `gru1`.

Supabase **no** reemplaza a la API propia: la autenticación (bcrypt/Argon2 + JWT), la moderación y el límite de tasa siguen en FastAPI. Así se mantienen CI-2 y el control total de la lógica (criterios de la matriz).

La diferencia con ALT-2 (descartada) es que ALT-2 usaba Supabase como backend completo de una app móvil en tiendas; aquí es solo el motor de base de datos.

## Consecuencias

**Positivas**
- **R-12 queda cerrado.** Supabase Free no limita horas de cómputo: la instancia (Nano: CPU compartida, 0,5 GB de RAM) queda encendida mientras el proyecto no se pause.
- **RNF-R-4 (≤ 3 s en frío) mejora.** La BD no escala a cero, así que el único arranque en frío que queda es el de la función en Vercel.
- **La purga puede correr cada hora, las 24 h.** Desaparece la tensión entre "purga horaria" (C4) y "purgar solo en horario comercial" (mitigación de R-12).
- **Matriz:** el costo de ALT-1 sube de 4† a 5†.
  - Informe: total 4,05 → 4,25 y margen mínimo de sensibilidad 0,15 → 0,25.
  - Láminas: total 3,75 → 3,95.
- **El cambio confirma la mitigación de R-10** (API sin estado + Postgres estándar → migrar en < 1 día): solo cambian la cadena de conexión y el script del esquema.

**Negativas y cómo se resuelven (condiciones de la decisión)**

1. **Sin backups ni PITR en Free → incumpliría RNF-D-2 (RPO ≤ 60 min).**
   - El job horario de GitHub Actions que dispara la purga ejecuta además `pg_dump -Fc` y sube el archivo a un **bucket privado de R2**.
   - El bucket lleva una **regla de ciclo de vida de 7 días** y un token de acceso limitado a ese bucket.
   - El respaldo contiene correos y hashes de contraseña, que son datos personales según la Ley 21.719.
   - El job debe considerar tres detalles:
     - Los runners de GitHub no tienen IPv6, así que el job se conecta por el **pooler en modo sesión (puerto 5432, IPv4)**.
     - El `pg_dump` de `ubuntu-latest` puede ser más antiguo que el servidor (PG17), por lo que hay que **instalar `postgresql-client-17`**.
     - GitHub puede **atrasar** los cron programados. El RPO de 60 min es nominal; se agenda en un minuto distinto de :00 (por ejemplo :17).
2. **Conexión directa solo por IPv6; IPv4 es un add-on de pago.** Vercel se conecta por el **pooler Supavisor en modo transacción (puerto 6543)** con `prepare_threshold=None` en psycopg 3, igual que con el `-pooler` de Neon. Las migraciones van por el puerto 5432 (modo sesión).
3. **Pausa tras 7 días con poca actividad.**
   - No aplica durante el piloto, que tiene tráfico diario.
   - Después del semestre, el job horario genera actividad real en la BD.
   - Riesgo residual: en un repositorio **público**, GitHub desactiva los workflows programados tras **60 días sin actividad en el repo**. Se declara en el plan de operación (E4).
4. **Egress de 5 GB/mes que incluye el tráfico de la BD.** Estimación:
   - Consultas: 1.500/día × ~15 KB × 30 días ≈ 0,7 GB.
   - Respaldos: 720/mes × ≤ 1 MB ≈ 0,7 GB.
   - Total ≈ **1,4 GB (~28 % de la cuota)**. Se mide en la PoC.
5. **BD de 500 MB (Neon: 1 GB).** RNF-R-3 fija ≤ 100 MB, que es el 20 % del límite y no el 10 % que dice el SRS. Al superarlo, Supabase deja la BD en solo lectura.
6. **Data API (PostgREST) expuesta por defecto sobre el esquema `public`.** Se **desactiva la Data API** o se activa **RLS sin políticas** en todas las tablas. La API propia se conecta con el rol dueño de las tablas, que no queda sujeto a RLS.
7. **Riesgos nuevos** (reemplazan a R-12, que se cierra):
   - **R-13:** Supabase restringe o pausa el proyecto por cuota o inactividad.
   - **R-14:** pérdida de datos por falla del respaldo propio.
8. **PostGIS 3.3.x** (Neon: 3.5.x). No afecta: se usan `geography`, `ST_DWithin`, `ST_Distance` y GiST, disponibles desde hace muchas versiones.
9. **Por confirmar al crear el proyecto:** que el selector del plan Free ofrezca sa-east-1. La región no se puede cambiar después.

## Efecto esperado y verificación

| Efecto esperado | Cómo se verifica | Cuándo |
|---|---|---|
| Egress de la BD ≤ 2,5 GB/mes (50 % de la cuota) con el perfil del piloto | PoC, prueba 4: k6 con el perfil del SRS + panel *Usage* de Supabase; extrapolación declarada | Antes de E2 |
| Primera respuesta tras 30 min sin tráfico ≤ 3 s, sin despertar de la BD | PoC, prueba 3: 20 muestras; desglose `db_connect_ms` / `db_query_ms` / función fría | Antes de E2 |
| Respaldo horario factible: dump de ≤ 1 MB en ≤ 60 s | PoC: `herramientas/respaldo.sh` | Antes de E2 |
| RTO ≤ 30 min (RNF-D-2) | Restaurar un respaldo en un proyecto nuevo y cronometrar. El respaldo es del esquema `public` y PostGIS vive en `extensions`, así que antes de `pg_restore` hay que ejecutar `CREATE EXTENSION postgis WITH SCHEMA extensions;` | Sprint 1–2 |
| El proyecto no se pausa durante el piloto | Ausencia del correo de aviso de pausa | Semanas 12–14 |

## Efecto verificado (completar en E3)

Actualizado el 22-10-2026 con la prueba de concepto (`E2-pdr/poc/resultados.md`, datos crudos en `E2-pdr/poc/datos/`). Lo que todavía no se puede medir queda como *Pendiente*, con su fecha.

| Medición | Resultado | Veredicto |
|---|---|---|
| Egress extrapolado | **0,64 GB/mes** (13 % de 5 GB): 0,59 de consultas (12,7 KB por respuesta × 1.500/día × 30) + 0,05 de respaldos (72 KB × 720). Proyección desde 5 respuestas, sin k6 ni panel *Usage* (desviación declarada) | **Cumple** (≤ 2,5 GB/mes) |
| Arranque en frío p95 | **2,36 s** (p50 1,83 s; n = 10 en vez de 20, 10/10 con la función fría). La BD aporta ≈ 0,45 s (conexión al pooler p95 148 ms + consulta p95 388 ms): no tuvo que despertar | **Cumple** (≤ 3 s) |
| Tamaño y tiempo del respaldo | Postergado al sprint 1. Cota del tamaño: 72 KB de tablas con los datos de prueba | *Pendiente* (sprint 1) |
| RTO medido | — | *Pendiente* (sprint 1–2) |
| Aviso de pausa durante el piloto | — | *Pendiente* (semanas 12–14) |

## Documentos afectados

| Documento | Cambio | Estado |
|---|---|---|
| `E2-pdr/informe/main.typ` | §2.2, §3, §4, §5, §6 y §7 actualizados | Hecho (18-10-2026) |
| `E2-pdr/poc/` | Kit adaptado a Supabase; scripts de Neon marcados como obsoletos | Hecho (18-10-2026) |
| Presentación E2 (Google Slides; versión del 17-10 en `E2-pdr/presentacion_e2_17-10.pdf`) | Láminas 1, 3, 4, 5, 6, 7, 9, 10, 11, 12 y 13 (lista en `E2-pdr/registro_lider_tecnico.md`) | Pendiente (el PDF no tiene fuente editable aquí) |
| SRS v1.0.0 → v1.1 | §2.3 (dimensionamiento), RNF-R-3, RNF-R-4, §8.1 (ALT-1), §9 (presupuesto), riesgos R-10/R-12/R-13/R-14, DPA (§11) y REF-8 | Pendiente para después de E2 (pendientes §9) |

## Fuentes (consultadas el 18-10-2026)

- Supabase, precios y límites del plan Free (500 MB, 5 GB de egress, pausa tras 1 semana, 2 proyectos activos, sin backups): https://supabase.com/pricing
- Supabase, instancias de cómputo (Nano: CPU compartida, 0,5 GB de RAM, 60 conexiones, 200 clientes en el pooler): https://supabase.com/docs/guides/platform/compute-and-disk
- Supabase, pausa de proyectos Free (7 días, aviso por correo, restauración manual): https://supabase.com/docs/guides/platform/free-project-pausing
- Supabase, egress (incluye la BD; "Shared Pooler Egress"): https://supabase.com/docs/guides/platform/manage-your-usage/egress
- Supabase, qué pasa al exceder cuotas (período de gracia y luego restricción con HTTP 402): https://supabase.com/docs/guides/platform/billing-faq
- Supabase, conexión a Postgres (directa solo IPv6; pooler en 5432/6543; sin prepared statements en modo transacción): https://supabase.com/docs/guides/database/connecting-to-postgres
- Supabase, add-on IPv4 (solo planes de pago): https://supabase.com/docs/guides/platform/ipv4-address
- Supabase, backups (solo Pro y superiores; recomendación de exportar en Free): https://supabase.com/docs/guides/platform/backups
- Supabase, PostGIS: https://supabase.com/docs/guides/database/extensions/postgis
- Supabase, regiones (sa-east-1): https://supabase.com/docs/guides/platform/regions
- Supabase, seguridad (AES-256, TLS, SOC 2 Type 2): https://supabase.com/security · DPA: https://supabase.com/legal/dpa
- Neon, planes (100 CU-h/proyecto, suspensión al exceder, escala a cero no desactivable, 1 GB): https://neon.com/docs/introduction/plans · https://neon.com/pricing
- Vercel, región de funciones (Hobby: una región; `gru1`): https://vercel.com/docs/functions/configuring-functions/region
- Supabase (mantenedor), psycopg 3 con `prepare_threshold=None` en modo transacción: https://github.com/orgs/supabase/discussions/28239
