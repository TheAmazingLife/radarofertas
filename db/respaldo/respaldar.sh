#!/usr/bin/env bash
# Respaldo de RadarOfertas (RNF-D-2; ADR-007; specs/009-purga-respaldo,
# research D9 y D10 y contracts/respaldo.md).
#
# Copia SOLO los datos de usuario, evento_emisor y categoria. Nunca oferta,
# reporte ni confirmacion: así la purga ≤ 25 h alcanza también a las copias.
# El esquema sale de db/migrations/ al restaurar (db/respaldo/restaurar.sh).
#
# Variables:
#   DATABASE_URL            base a respaldar (en Supabase, el pooler en modo sesión)
#   PG_DUMP, PG_RESTORE     comandos a usar (versión 17); por defecto los del sistema
#   RESPALDO_DIR            directorio donde dejar la copia (por defecto, uno temporal)
#   R2_RESPALDO_BUCKET      si está, sube la copia y borra las de más de 7 días
#   R2_RESPALDO_ENDPOINT    https://<account_id>.r2.cloudflarestorage.com
#   AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY   token de R2 limitado a ese bucket
#
# No imprime la cadena de conexión ni datos de las tablas.

set -euo pipefail

: "${DATABASE_URL:?Falta DATABASE_URL}"
PG_DUMP="${PG_DUMP:-pg_dump}"
PG_RESTORE="${PG_RESTORE:-pg_restore}"
RETENCION_DIAS=7
PREFIJO="respaldos"

directorio="${RESPALDO_DIR:-$(mktemp -d)}"
mkdir -p "$directorio"
nombre="radarofertas-$(date -u +%Y%m%dT%H%MZ).dump"
archivo="$directorio/$nombre"

# La salida va por stdout para que funcione igual con un pg_dump dentro de un
# contenedor (PG_DUMP="docker run --rm -i postgres:17-alpine pg_dump").
# shellcheck disable=SC2086
$PG_DUMP --format=custom --data-only --no-owner --no-privileges \
  --table=public.usuario --table=public.evento_emisor --table=public.categoria \
  --dbname="$DATABASE_URL" > "$archivo"

# Guarda de ADR-007: la copia lleva exactamente las tres tablas que persisten.
# shellcheck disable=SC2086
contenido=$($PG_RESTORE --list < "$archivo" | grep -E ' TABLE DATA ' | awk '{print $(NF-1)}' | sort | tr '\n' ' ')
if [[ "$contenido" != "categoria evento_emisor usuario " ]]; then
  echo "La copia no tiene exactamente usuario, evento_emisor y categoria: $contenido" >&2
  exit 1
fi
echo "Copia $nombre: $(wc -c < "$archivo" | tr -d ' ') bytes; tablas: $contenido"

if [[ -z "${R2_RESPALDO_BUCKET:-}" ]]; then
  echo "Sin R2_RESPALDO_BUCKET: la copia queda en $archivo"
  exit 0
fi
: "${R2_RESPALDO_ENDPOINT:?Falta R2_RESPALDO_ENDPOINT}"

# Igual que el cliente de la API (app/fotos.py): sumas de verificación solo
# cuando la operación las exige. Por confirmar contra el bucket real (D10).
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required
export AWS_RESPONSE_CHECKSUM_VALIDATION=when_required
export AWS_DEFAULT_REGION=auto
# --endpoint-url es una opción global de la CLI: va antes del subcomando. Con
# `s3api` después del subcomando no se acepta, y `--only-show-errors` tampoco
# (AWS CLI v2 responde "Unknown options"). Lo encontró el primer respaldo real
# contra R2 (10-12-2026): la subida pasaba y la retención fallaba.
r2=(--endpoint-url "$R2_RESPALDO_ENDPOINT")

aws "${r2[@]}" s3 cp "$archivo" "s3://$R2_RESPALDO_BUCKET/$PREFIJO/$nombre" --only-show-errors
echo "Subida: $PREFIJO/$nombre"

# Retención: el nombre lleva la hora UTC, así que el orden alfabético es el
# temporal. Se borran las copias anteriores al corte (research D10).
corte="radarofertas-$(date -u -d "$RETENCION_DIAS days ago" +%Y%m%dT%H%MZ 2>/dev/null \
  || date -u -v-"$RETENCION_DIAS"d +%Y%m%dT%H%MZ).dump"
claves=$(aws "${r2[@]}" s3api list-objects-v2 --bucket "$R2_RESPALDO_BUCKET" --prefix "$PREFIJO/" \
  --query 'Contents[].Key' --output text)
borradas=0
total=0
for clave in $claves; do
  [[ "$clave" == "None" ]] && continue
  total=$((total + 1))
  if [[ "${clave#"$PREFIJO"/}" < "$corte" ]]; then
    aws "${r2[@]}" s3 rm "s3://$R2_RESPALDO_BUCKET/$clave" --only-show-errors
    borradas=$((borradas + 1))
  fi
done
echo "Retención de $RETENCION_DIAS días: $borradas copias borradas; quedan $((total - borradas))"
