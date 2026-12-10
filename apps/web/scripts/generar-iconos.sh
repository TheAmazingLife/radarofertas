#!/usr/bin/env bash
# Genera los íconos de la PWA (manifiesto, favicon e ícono de iOS) a partir de
# la marca (src/ui/Marca.tsx, rebranding de diciembre de 2026): pantalla de
# radar en tinta sobre lima, con el barrido y el punto coral de la oferta.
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
LIMA='#c6f135'   # --color-primary-container
TINTA='#0f1d14'  # --color-primary
CORAL='#d6391a'  # --color-oferta

# Dibujo de Marca.tsx en su caja de 48 x 48, sin el fondo.
DIBUJO="<circle cx=\"24\" cy=\"24\" r=\"15\" stroke=\"$TINTA\" stroke-width=\"2.5\"/><circle cx=\"24\" cy=\"24\" r=\"8.5\" stroke=\"$TINTA\" stroke-width=\"2.5\" opacity=\"0.55\"/><path d=\"M24 24 L24 9 A15 15 0 0 1 37 16.5 Z\" fill=\"$TINTA\" opacity=\"0.22\"/><path d=\"M24 24 L37 16.5\" stroke=\"$TINTA\" stroke-width=\"2.5\" stroke-linecap=\"round\"/><circle cx=\"24\" cy=\"24\" r=\"2.6\" fill=\"$TINTA\"/><circle cx=\"31.5\" cy=\"29.5\" r=\"3.4\" fill=\"$CORAL\" stroke=\"$LIMA\" stroke-width=\"1.5\"/>"

# svg <radio de las esquinas> <lado del dibujo>, sobre un lienzo de 512.
svg() {
  local radio=$1 lado=$2
  local desplazamiento escala
  desplazamiento=$(awk "BEGIN { printf \"%.2f\", (512 - $lado) / 2 }")
  escala=$(awk "BEGIN { printf \"%.4f\", $lado / 48 }")
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><rect width="512" height="512" rx="%s" fill="%s"/><g transform="translate(%s %s) scale(%s)" fill="none">%s</g></svg>\n' \
    "$radio" "$LIMA" "$desplazamiento" "$desplazamiento" "$escala" "$DIBUJO"
}

# "any": cuadrado redondeado como en el encabezado (esquinas al 29 %, el
# dibujo a sangre como en Marca.tsx). También es el favicon.
svg 150 512 > "$PUBLICO/favicon.svg"
rsvg-convert -w 192 -h 192 "$PUBLICO/favicon.svg" -o "$PUBLICO/iconos/icono-192.png"
rsvg-convert -w 512 -h 512 "$PUBLICO/favicon.svg" -o "$PUBLICO/iconos/icono-512.png"

# "maskable": fondo a sangre y dibujo dentro de la zona segura (círculo de
# radio 40 % del lado, 204 px de 512). El anillo exterior mide 15/48 del
# dibujo: con 600 px de dibujo, ~188 px de radio.
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
svg 0 600 > "$TMP"
rsvg-convert -w 512 -h 512 "$TMP" -o "$PUBLICO/iconos/icono-maskable-512.png"

# iOS no toma el ícono del manifiesto sino de apple-touch-icon, que no admite
# transparencia; iOS redondea las esquinas por su cuenta.
svg 0 560 > "$TMP"
rsvg-convert -w 180 -h 180 "$TMP" -o "$PUBLICO/iconos/apple-touch-icon.png"

ls -l "$PUBLICO/favicon.svg" "$PUBLICO/iconos"
