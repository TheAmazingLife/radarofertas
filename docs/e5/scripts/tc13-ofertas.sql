-- TC-13: 150 ofertas sintéticas aprobadas y vigentes para la prueba de carga.
-- SOLO PARA LA BASE LOCAL (psql -U radar -d radarofertas -f tc13-ofertas.sql).
-- Posiciones al azar con random() SIN semilla: otra corrida no repite los mismos
-- puntos. Área urbana de Concepción y Talcahuano; categorías 1 a 7 de la 0003.
-- Para borrarlas: delete from usuario where email = 'carga@example.com';

insert into usuario (email, password_hash) values ('carga@example.com', 'x');

insert into oferta (descripcion, ubicacion, imagen_key, estado, categoria_id, user_id, expires_at)
select 'oferta sintética ' || g,
       ST_SetSRID(ST_MakePoint(-73.13 + random() * 0.15, -36.88 + random() * 0.12), 4326)::geography,
       'carga.jpg', 'aprobada', 1 + (g % 7),
       (select id from usuario where email = 'carga@example.com'),
       now() + interval '23 hours'
from generate_series(1, 150) g;

select count(*) as total,
       count(*) filter (where ST_DWithin(ubicacion, ST_MakePoint(-73.0503, -36.8270)::geography, 5000)) as en_5km
from oferta;
