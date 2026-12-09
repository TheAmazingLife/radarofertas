#!/usr/bin/env bash
# Genera los íconos de la PWA (manifiesto, favicon e ícono de iOS) a partir de
# la marca del encabezado (src/shell/Encabezado.tsx): el glifo "Radar" de
# Lucide (licencia ISC, ya es dependencia) en blanco sobre `primary-container`.
#
# Corre en local, sin servicios externos. Necesita `rsvg-convert` (librsvg:
# `brew install librsvg` en macOS, `apt install librsvg2-bin` en Linux).
# Los PNG resultantes se suben al repositorio; este script solo hace falta
# para rehacerlos.
#
# Uso, desde apps/web:  bash scripts/generar-iconos.sh
set -euo pipefail

cd "$(dirname "$0")/.."
PUBLICO=public
mkdir -p "$PUBLICO/iconos"

# Colores de src/tema.css
FONDO='#d53d21'  # --color-primary-container
GLIFO='#fffbff'  # --color-on-primary-container

# Glifo "Radar" de Lucide en su caja de 24 x 24.
TRAZOS='<path d="M19.07 4.93A10 10 0 0 0 6.99 3.34"/><path d="M4 6h.01"/><path d="M2.29 9.62A10 10 0 1 0 21.31 8.35"/><path d="M16.24 7.76A6 6 0 1 0 8.23 16.67"/><path d="M12 18h.01"/><path d="M17.99 11.66A6 6 0 0 1 15.77 16.67"/><circle cx="12" cy="12" r="2"/><path d="m13.41 10.59 5.66-5.66"/>'

# svg <radio de las esquinas> <lado del glifo>, sobre un lienzo de 512.
svg() {
  local radio=$1 lado=$2
  local desplazamiento escala
  desplazamiento=$(( (512 - lado) / 2 ))
  escala=$(awk "BEGIN { printf \"%.4f\", $lado / 24 }")
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><rect width="512" height="512" rx="%s" fill="%s"/><g transform="translate(%s %s) scale(%s)" fill="none" stroke="%s" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">%s</g></svg>\n' \
    "$radio" "$FONDO" "$desplazamiento" "$desplazamiento" "$escala" "$GLIFO" "$TRAZOS"
}

# "any": cuadrado redondeado como en el encabezado (esquinas al 25 %, glifo al
# 62,5 % del lado). También es el favicon.
svg 128 320 > "$PUBLICO/favicon.svg"
rsvg-convert -w 192 -h 192 "$PUBLICO/favicon.svg" -o "$PUBLICO/iconos/icono-192.png"
rsvg-convert -w 512 -h 512 "$PUBLICO/favicon.svg" -o "$PUBLICO/iconos/icono-512.png"

# "maskable": fondo a sangre y glifo dentro de la zona segura (círculo de
# radio 40 % del lado, 204 px de 512). Con un glifo de 256 px, el dibujo
# ocupa un círculo de radio ~118 px.
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
svg 0 256 > "$TMP"
rsvg-convert -w 512 -h 512 "$TMP" -o "$PUBLICO/iconos/icono-maskable-512.png"

# iOS no toma el ícono del manifiesto sino de apple-touch-icon, que no admite
# transparencia; iOS redondea las esquinas por su cuenta.
svg 0 300 > "$TMP"
rsvg-convert -w 180 -h 180 "$TMP" -o "$PUBLICO/iconos/apple-touch-icon.png"

ls -l "$PUBLICO/favicon.svg" "$PUBLICO/iconos"
