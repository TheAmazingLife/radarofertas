#!/usr/bin/env bash
# Restauración de una copia de db/respaldo/respaldar.sh (RNF-D-2: RTO ≤ 30 min;
# specs/009-purga-respaldo, research D9 y quickstart §5).
#
#   DATABASE_URL=<base limpia> db/respaldo/restaurar.sh radarofertas-AAAAMMDDTHHMMZ.dump
#
# 1. Aplica db/migrations/*.sql en orden (esquema, seguridad por filas, PostGIS).
# 2. Vacía usuario, evento_emisor y categoria (la 0003 ya cargó categoria).
# 3. Carga los datos de la copia.
#
# Las ofertas no vuelven: la copia no las tiene (ADR-007).
# Variables opcionales: PSQL y PG_RESTORE (versión 17), por defecto los del sistema.

set -euo pipefail

copia="${1:?Uso: restaurar.sh <copia.dump>}"
: "${DATABASE_URL:?Falta DATABASE_URL}"
PSQL="${PSQL:-psql}"
PG_RESTORE="${PG_RESTORE:-pg_restore}"
raiz="$(cd "$(dirname "$0")/../.." && pwd)"

# En Supabase `extensions` ya está en la ruta de búsqueda; en una base local
# creada con createdb, no (ver docker-compose.yml).
ruta='set search_path to "$user", public, extensions;'

# shellcheck disable=SC2086
if [[ "$($PSQL "$DATABASE_URL" -Atc "select to_regclass('public.usuario') is not null")" == "t" ]]; then
  echo "La base ya tiene el esquema: restaura en una base limpia." >&2
  exit 1
fi

inicio=$(date +%s)
for migracion in "$raiz"/db/migrations/*.sql; do
  echo "Aplicando $(basename "$migracion")"
  # shellcheck disable=SC2086
  $PSQL "$DATABASE_URL" -q -v ON_ERROR_STOP=1 -c "$ruta" -f "$migracion"
done

# shellcheck disable=SC2086
$PSQL "$DATABASE_URL" -q -v ON_ERROR_STOP=1 \
  -c "truncate usuario, evento_emisor, categoria cascade"
# shellcheck disable=SC2086
$PG_RESTORE --data-only --no-owner --no-privileges --exit-on-error \
  --dbname="$DATABASE_URL" < "$copia"

# shellcheck disable=SC2086
$PSQL "$DATABASE_URL" -At -c "select 'usuario', count(*) from usuario
  union all select 'evento_emisor', count(*) from evento_emisor
  union all select 'categoria', count(*) from categoria
  union all select 'oferta', count(*) from oferta"
echo "Restauración terminada en $(( $(date +%s) - inicio )) s"
