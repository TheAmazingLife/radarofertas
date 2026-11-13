-- 0002 · Cerrar el acceso directo a las tablas
--
-- Supabase publica el esquema `public` por su API de datos (PostgREST), que
-- acepta la clave anónima del proyecto. Sin seguridad por filas, cualquiera
-- con esa clave podría leer `usuario` (correos y hashes) sin pasar por la API
-- de RadarOfertas.
--
-- Al activar la seguridad por filas sin definir ninguna política, los roles de
-- esa API (anon, authenticated) no pueden leer ni escribir nada. La API propia
-- se conecta como dueña de las tablas, que no está sujeta a estas reglas, así
-- que sigue funcionando igual. En el entorno local no cambia nada.
--
-- Toda tabla nueva debe activar la seguridad por filas en su migración.

alter table usuario       enable row level security;
alter table categoria     enable row level security;
alter table oferta        enable row level security;
alter table reporte       enable row level security;
alter table confirmacion  enable row level security;
alter table evento_emisor enable row level security;
