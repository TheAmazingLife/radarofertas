-- 0001 · Esquema inicial de RadarOfertas
--
-- Transforma a tablas el MER de E2 (PRD §8; E2 L2; Guía E2 C2).
-- Las decisiones que el PRD todavía tiene abiertas quedan marcadas con su
-- pregunta (P-n) y NO se resuelven aquí: se resuelven en el PRD y luego en
-- una migración nueva.

-- En Supabase las extensiones van en el esquema `extensions`, para que sus
-- tablas internas (spatial_ref_sys) no queden expuestas por la API de datos.
-- En la imagen local de PostGIS la extensión ya viene creada en `public` y
-- esta línea no hace nada.
create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
create extension if not exists pgcrypto with schema extensions;

-- USUARIO: persiste. Solo correo y hash (RNF-S-1, Ley 21.719).
-- No agregar nombre, RUT, teléfono, edad ni dirección.
create table usuario (
    id            uuid primary key default gen_random_uuid(),
    email         text not null,
    password_hash text not null,
    rol           text not null default 'usuario'
                  check (rol in ('usuario', 'moderador')),
    estado        text not null default 'activo'
                  check (estado in ('activo', 'suspendido')),
    created_at    timestamptz not null default now()
);

create unique index usuario_email_uk on usuario (lower(email));

-- CATEGORIA: catálogo fijo de 7 filas. Los nombres no están definidos (P-25),
-- por eso todavía no hay seed definitivo.
create table categoria (
    id         smallint primary key,
    nombre     text not null unique,
    icono_slug text not null,
    orden_ui   smallint not null
);

-- OFERTA: vive 24 h y se purga con su foto, sus reportes y sus confirmaciones.
create table oferta (
    id           uuid primary key default gen_random_uuid(),
    descripcion  text not null check (char_length(descripcion) between 1 and 140),
    precio_ref   integer check (precio_ref >= 0),  -- tipo y obligatoriedad por confirmar
    ubicacion    geography(Point, 4326) not null,
    imagen_key   text not null,                    -- clave del objeto en R2 (RB-4)
    -- P-4: falta decidir cómo se representa la oferta ocultada por reportes.
    estado       text not null default 'pendiente'
                 check (estado in ('pendiente', 'aprobada', 'rechazada')),
    categoria_id smallint not null references categoria (id),
    user_id      uuid not null references usuario (id) on delete cascade,
    created_at   timestamptz not null default now(),
    -- P-2: falta decidir si las 24 h corren desde la creación o desde la
    -- aprobación. La API fija el valor al insertar; no hay default a propósito.
    expires_at   timestamptz not null,
    revisado_por uuid references usuario (id) on delete set null,
    revisado_at  timestamptz
);

-- Provisional: con ~150 filas puede no aportar; se mide con y sin índice (CI-1).
create index oferta_ubicacion_gist on oferta using gist (ubicacion);
create index oferta_expires_at_idx on oferta (expires_at);

-- REPORTA y CONFIRMA: relaciones N:M. La PK compuesta garantiza un voto por
-- cuenta (RB-2, RF-8).
create table reporte (
    user_id    uuid not null references usuario (id) on delete cascade,
    oferta_id  uuid not null references oferta (id) on delete cascade,
    motivo     text not null
               check (motivo in ('agotada', 'precio_falso', 'spam', 'contenido_inapropiado')),
    created_at timestamptz not null default now(),
    primary key (user_id, oferta_id)
);

create table confirmacion (
    user_id    uuid not null references usuario (id) on delete cascade,
    oferta_id  uuid not null references oferta (id) on delete cascade,
    created_at timestamptz not null default now(),
    primary key (user_id, oferta_id)
);

-- EVENTO_EMISOR: entidad débil que persiste. Guarda el evento, no el contenido.
-- Sirve a la ventana de RF-11 y a las advertencias de RF-13.
-- P-14: plazo de retención por definir.
create table evento_emisor (
    user_id    uuid not null references usuario (id) on delete cascade,
    created_at timestamptz not null default now(),
    tipo       text not null
               check (tipo in ('publicacion', 'advertencia', 'suspension')),
    primary key (user_id, created_at)
);
