-- Datos sintéticos de la demo de RadarOfertas
--
-- SOLO PARA LA BASE LOCAL. Nunca se cargan en Supabase ni en el CI
-- (db/migrations/README.md; plan de desarrollo §7). Instrucciones de carga en
-- db/seeds/README.md.
--
-- Contenido: 3 cuentas sintéticas (explorador, publicador, moderador), 20
-- ofertas aprobadas en Concepción centro, Barrio Universitario y Talcahuano,
-- en las 7 categorías de la 0003, y 3 ofertas pendientes para la cola de
-- moderación. Los locales, los precios y las cuentas son ficticios: ningún
-- dato personal real (Ley 21.719). Los correos usan el dominio reservado
-- example.com (RFC 2606).
--
-- Se puede recargar cuantas veces se quiera: primero borra las cuentas de la
-- demo, y con ellas, en cascada, sus ofertas, votos y eventos. Las fechas son
-- relativas a now(), así que al recargar las ofertas vuelven a quedar vigentes
-- (viven 24 h desde su creación, como las que crea la API).
--
-- Requiere las migraciones 0001 a 0003 aplicadas.

begin;

-- Freno de mano: Supabase crea estos roles y la base local no los tiene.
do $$
begin
    if exists (
        select 1 from pg_roles
        where rolname in ('supabase_admin', 'authenticator', 'service_role')
    ) then
        raise exception 'db/seeds/demo.sql es solo para la base local: esta base parece ser de Supabase';
    end if;
end
$$;

-- En Supabase y en la 0001, PostGIS vive en el esquema `extensions`.
set local search_path = public, extensions;

-- Cuentas de la demo ------------------------------------------------------

-- Se borran por id y por correo: si alguien registró a mano uno de estos
-- correos, el índice único de `usuario` impediría volver a insertarlo.
delete from usuario
 where id in ('d0000000-0000-4000-8000-000000000001',
              'd0000000-0000-4000-8000-000000000002',
              'd0000000-0000-4000-8000-000000000003')
    or lower(email) in ('explorador@example.com',
                        'publicador@example.com',
                        'moderador@example.com');

-- Hash Argon2id de la contraseña de prueba documentada en db/seeds/README.md,
-- generado con app.seguridad.hash_password (argon2-cffi, parámetros por
-- defecto). La API lo acepta sin pedir rehash.
insert into usuario (id, email, password_hash, rol, estado, created_at) values
    ('d0000000-0000-4000-8000-000000000001', 'explorador@example.com',
     '$argon2id$v=19$m=65536,t=3,p=4$UROybUdcrBj0Wt4/z8CO6g$cdAftQaPKVJGBbXopo4zV5BE7FAIpHNQF4N27+8j+sc',
     'usuario', 'activo', now() - interval '20 days'),
    ('d0000000-0000-4000-8000-000000000002', 'publicador@example.com',
     '$argon2id$v=19$m=65536,t=3,p=4$UROybUdcrBj0Wt4/z8CO6g$cdAftQaPKVJGBbXopo4zV5BE7FAIpHNQF4N27+8j+sc',
     'usuario', 'activo', now() - interval '15 days'),
    ('d0000000-0000-4000-8000-000000000003', 'moderador@example.com',
     '$argon2id$v=19$m=65536,t=3,p=4$UROybUdcrBj0Wt4/z8CO6g$cdAftQaPKVJGBbXopo4zV5BE7FAIpHNQF4N27+8j+sc',
     'moderador', 'activo', now() - interval '30 days');

-- Ofertas ------------------------------------------------------------------

-- Una foto de muestra por categoría (db/seeds/fotos/). Las claves tienen el
-- formato de app.fotos.nueva_clave: 22 caracteres base64 de URL + extensión.
create temporary table foto_demo (categoria_id smallint primary key, clave text not null)
    on commit drop;
insert into foto_demo values
    (1, 'GIcZzs7dRfObbtvEWZ3nCg.webp'),  -- abarrotes
    (2, 'QQvhfx2tqpPt9k6WrjJDjg.webp'),  -- frutas y verduras
    (3, 'xscrTXshFisnmjevFLuTRg.webp'),  -- carnes y lácteos
    (4, 'oTdwK05TFJ1VbpKzdxqmhA.webp'),  -- panadería
    (5, 'bWtlMkn44G4UYIIZjvNGAQ.webp'),  -- farmacia y cuidado personal
    (6, 'KiqAGWblohnjO5IqelYW1w.webp'),  -- hogar y limpieza
    (7, '2i-IoFnDbOcwyaQT4HBw8Q.webp');  -- otros

-- `hace_min`: minutos desde la publicación. La oferta vence 24 h después, como
-- fija la API (P-2). Las publicaciones quedan separadas por más de 10 minutos,
-- para no tocar el tope de RF-11 cuando se implemente.
create temporary table oferta_demo (
    n           smallint primary key,
    estado      text not null,
    categoria   smallint not null,
    lat         double precision not null,
    lon         double precision not null,
    precio      integer,
    hace_min    integer not null,
    descripcion text not null
) on commit drop;

insert into oferta_demo values
    -- Concepción centro, en torno a la Plaza de la Independencia
    ( 1, 'aprobada', 4, -36.8262, -73.0478, 1490,   20, 'Panadería La Espiga del Biobío: marraqueta a $1.490 el kilo, solo por hoy.'),
    ( 2, 'aprobada', 2, -36.8251, -73.0539, 2990,   75, 'Frutería Los Tres Robles: palta hass a $2.990 el kilo.'),
    ( 3, 'aprobada', 1, -36.8289, -73.0521,  990,  120, 'Almacén El Copihue Azul: arroz grado 2 de 1 kg a $990, máximo 4 por persona.'),
    ( 4, 'aprobada', 3, -36.8236, -73.0497, 7990,  180, 'Carnicería Don Anselmo: posta negra a $7.990 el kilo por cierre de jornada.'),
    ( 5, 'aprobada', 5, -36.8294, -73.0468, 5990,  240, 'Botica del Puente: protector solar FPS 50 de 200 ml a $5.990. Quedan pocas unidades.'),
    ( 6, 'aprobada', 6, -36.8275, -73.0555, 3490,  300, 'Aseo La Escoba Feliz: detergente líquido de 3 litros a $3.490.'),
    ( 7, 'aprobada', 7, -36.8247, -73.0519, 2500,  360, 'Librería Papel y Lápiz: cuadernos universitarios de 100 hojas, 3 por $2.500.'),
    ( 8, 'aprobada', 4, -36.8281, -73.0489, 4500, 1390, 'Pastelería Rincón Dulce: kuchen de manzana entero a $4.500 por cierre del día.'),
    -- Barrio Universitario, entre la Plaza Perú y el Campus Concepción
    ( 9, 'aprobada', 1, -36.8312, -73.0398,  590,   55, 'Minimarket La Pérgola: fideos de 400 g a $590 la unidad o 5 por $2.500.'),
    (10, 'aprobada', 4, -36.8296, -73.0412,  900,   95, 'Panadería Masa Madre Austral: empanadas de queso a $900 cada una hasta agotar stock.'),
    (11, 'aprobada', 2, -36.8325, -73.0379, 1500,  150, 'Verdulería Doña Rosalba: bolsa de 2 kg de manzanas a $1.500.'),
    (12, 'aprobada', 3, -36.8288, -73.0384, 1290,  210, 'Lácteos del Sur Austral: yogur batido de 1 litro a $1.290 por fecha cercana.'),
    (13, 'aprobada', 7, -36.8305, -73.0359, 1000,  270, 'Copias El Apunte Feliz: anillado de apuntes a $1.000 y fotocopias a $25 la hoja.'),
    (14, 'aprobada', 5, -36.8319, -73.0421, 1990,  330, 'Farmacia Vecinal Los Aromos: cepillo de dientes, pack de 2 a $1.990.'),
    -- Talcahuano centro, a unos 12 km de la Plaza de la Independencia
    (15, 'aprobada', 3, -36.7243, -73.1159, 5490,  400, 'Carnes El Ancla Porteña: chuleta de cerdo a $5.490 el kilo.'),
    (16, 'aprobada', 2, -36.7262, -73.1181, 3000,  450, 'Feria Puerto Verde: cajón de tomates de 5 kg a $3.000.'),
    (17, 'aprobada', 6, -36.7231, -73.1147,  990,  500, 'Distribuidora Limpiamar: cloro de 2 litros a $990, tope de 3 por cliente.'),
    (18, 'aprobada', 1, -36.7255, -73.1139, 1690,  560, 'Almacén Las Gaviotas del Puerto: aceite vegetal de 1 litro a $1.690.'),
    -- Talcahuano, sector Las Higueras (dentro de 10 km de Concepción centro)
    (19, 'aprobada', 6, -36.7598, -73.0950, 1200,  620, 'Bazar Higueras Limpio: esponjas de cocina, 10 por $1.200.'),
    (20, 'aprobada', 5, -36.7612, -73.0931, 1490,  700, 'Botica Mar y Cerro: alcohol gel de 500 ml a $1.490.'),
    -- Pendientes, para la cola de moderación
    (21, 'pendiente', 7, -36.8266, -73.0531, 3990,    8, 'Ferretería El Tornillo Feliz: set de 6 ampolletas LED a $3.990.'),
    (22, 'pendiente', 2, -36.8316, -73.0372,  990,   33, 'Verdulería El Huerto Penquista: limones a $990 el kilo.'),
    (23, 'pendiente', 1, -36.7247, -73.1172,  790,   47, 'Minimarket Bahía Serena: harina de 1 kg a $790.');

insert into oferta (id, descripcion, precio_ref, ubicacion, imagen_key, estado,
                    categoria_id, user_id, created_at, expires_at,
                    revisado_por, revisado_at)
select ('d1000000-0000-4000-8000-' || lpad(d.n::text, 12, '0'))::uuid,
       d.descripcion,
       d.precio,
       ST_SetSRID(ST_MakePoint(d.lon, d.lat), 4326)::geography,
       f.clave,
       d.estado,
       d.categoria,
       'd0000000-0000-4000-8000-000000000002',
       now() - make_interval(mins => d.hace_min),
       now() - make_interval(mins => d.hace_min) + interval '24 hours',
       case when d.estado = 'aprobada'
            then 'd0000000-0000-4000-8000-000000000003'::uuid end,
       -- El moderador la aprobó 6 minutos después de publicada.
       case when d.estado = 'aprobada'
            then now() - make_interval(mins => d.hace_min - 6) end
  from oferta_demo d
  join foto_demo f on f.categoria_id = d.categoria;

-- El evento de publicación que la API registra con cada oferta (RF-11).
insert into evento_emisor (user_id, created_at, tipo)
select 'd0000000-0000-4000-8000-000000000002',
       now() - make_interval(mins => hace_min),
       'publicacion'
  from oferta_demo;

commit;

-- Resumen de lo cargado
select o.estado, c.nombre as categoria, count(*) as ofertas
  from oferta o
  join categoria c on c.id = o.categoria_id
 where o.user_id = 'd0000000-0000-4000-8000-000000000002'
 group by o.estado, c.id, c.nombre
 order by o.estado, c.id;
