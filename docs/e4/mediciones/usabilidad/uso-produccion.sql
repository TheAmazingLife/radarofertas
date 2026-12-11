-- Actividad en producción durante el cuestionario breve (09 y 10-12-2026).
-- Se corre en Supabase → SQL Editor. Devuelve solo totales: ningún correo ni id.
-- Ventana: 09-12 23:29 a 10-12 19:02, hora de Chile (GMT-3) = 10-12 02:29 a 22:02 UTC.
-- Las cuentas del equipo se excluyen por su correo; los correos no se guardan aquí.
with equipo as (
  select id from usuario where email in ('<correos del equipo>')
)
select
  (select count(*) from usuario
     where created_at between '2026-12-10 02:29+00' and '2026-12-10 22:02+00'
       and id not in (select id from equipo))                     as cuentas_nuevas,
  count(*) filter (where tipo = 'publicacion')                    as publicaciones,
  count(distinct user_id) filter (where tipo = 'publicacion')     as cuentas_que_publicaron
from evento_emisor
where created_at between '2026-12-10 02:29+00' and '2026-12-10 22:02+00'
  and user_id not in (select id from equipo);
