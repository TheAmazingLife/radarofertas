-- 0004 · Reportes y control por cuenta (especificación 008)
--
-- RF-9, RF-11 y RF-13. Decisiones en specs/008-reportes-control-cuenta/
-- research.md (D1, D5, D7).
--
-- - `oculta`: estado de la oferta ocultada por reportes, distinto de
--   `rechazada` (PRD §13.5, P-4). Las consultas públicas ya filtran
--   `estado = 'aprobada'`, así que una oferta oculta deja de verse sin más.
-- - `n_reportes`: contador que se incrementa en la misma transacción que
--   inserta el reporte (`update … set n_reportes = n_reportes + 1 returning`;
--   PRD §5.1).
-- - `revision_pendiente`: la oferta se ocultó por un reporte de contenido
--   inapropiado y espera que un moderador decida si suspende a quien la
--   publicó (RB-5, P-34).
-- - `inapropiado_desestimado`: un moderador restauró la oferta; sus reportes
--   de contenido inapropiado dejan de contar para el umbral y la advertencia
--   (research D5).
--
-- No se crean tablas: `reporte` y `evento_emisor` se usan como están en la
-- 0001. La suspensión de 7 días es un evento `suspension` (research D7).
-- Las tres columnas nuevas viven y mueren con la oferta (purga de la 009).

-- Una sola transacción: el check viejo no puede quedar borrado sin el nuevo.
begin;

alter table oferta drop constraint oferta_estado_check;
alter table oferta add constraint oferta_estado_check
    check (estado in ('pendiente', 'aprobada', 'rechazada', 'oculta'));

alter table oferta
    add column n_reportes integer not null default 0
        check (n_reportes >= 0),
    add column revision_pendiente boolean not null default false,
    add column inapropiado_desestimado boolean not null default false;

commit;
