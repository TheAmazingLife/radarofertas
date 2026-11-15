-- 0003 · Catálogo provisional de categorías
--
-- PROVISIONAL para E3 (PRD P-25, abierta). El PRD fija 7 filas (§8.1,
-- `CATEGORIA`) pero solo nombra una: "Farmacias y cuidado personal" (SRS
-- RF-3). Los otros seis nombres, los `icono_slug` y el orden son una propuesta
-- de la especificación 003 (specs/003-publicar-oferta/research.md), por
-- confirmar con A. Ibacache y D. Soto.
--
-- Va en una migración y no en `db/seeds/` porque los datos de prueba no se
-- cargan en Supabase ni en el CI (plan de desarrollo §7), y sin categorías no
-- se puede guardar ninguna oferta.
--
-- Los ids 1 a 7 son estables: los datos de prueba y otras especificaciones
-- pueden apoyarse en ellos. Cambiar un nombre más adelante va en una migración
-- nueva (`update`), sin tocar los ids.
--
-- Cómo se excluyen los medicamentos con receta (RB-10) sigue por confirmar
-- (P-25); este catálogo no lo resuelve.
--
-- `categoria` ya tiene activada la seguridad por filas (0002).

insert into categoria (id, nombre, icono_slug, orden_ui) values
    (1, 'Alimentos y abarrotes',          'abarrotes',       1),
    (2, 'Frutas y verduras',              'frutas-verduras', 2),
    (3, 'Carnes, lácteos y congelados',   'carnes-lacteos',  3),
    (4, 'Panadería y pastelería',         'panaderia',       4),
    (5, 'Farmacias y cuidado personal',   'farmacia',        5),
    (6, 'Hogar y limpieza',               'hogar',           6),
    (7, 'Otros',                          'otros',           7);
