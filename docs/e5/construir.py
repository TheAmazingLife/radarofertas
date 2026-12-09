"""Arma RadarOfertas_E5_Defensa.html a partir de presentacion/.

Uso:  python docs/e5/construir.py            (variante B, 008 y 009 en backlog)
      python docs/e5/construir.py integradas (variante A, 008 y 009 integradas)

Toma el orden de deck.json, los estilos de deck.css y cada lámina de slides/.
Las notas del expositor (<aside>) quedan bajo cada lámina y no se imprimen.
"""
import json
import re
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
PRES = AQUI / "presentacion"

BASE = """*{margin:0;padding:0;box-sizing:border-box}
html,body{background:#ddd}
body{counter-reset:page;padding:24px 0}
.frame{width:1920px;height:1080px;margin:0 auto;zoom:.5;position:relative;overflow:hidden;box-shadow:0 2px 12px #0003}
.frame>section{position:absolute;inset:0;width:1920px;height:1080px}
.notes{width:960px;margin:8px auto 32px;font:15px/1.45 Inter,Arial,sans-serif;color:#333}
@media print{body{padding:0;background:#fff}.frame{zoom:1;box-shadow:none;page-break-after:always}.notes{display:none}@page{size:1920px 1080px;margin:0}}
"""


def main() -> None:
    variante = sys.argv[1] if len(sys.argv) > 1 else "backlog"
    if variante not in ("backlog", "integradas"):
        sys.exit("Variante desconocida: usa 'backlog' o 'integradas'")
    deck = json.loads((PRES / "deck.json").read_text(encoding="utf-8"))
    orden = ["estado-" + variante if s.startswith("estado-") else s for s in deck["order"]]
    css = (PRES / "deck.css").read_text(encoding="utf-8")
    partes = []
    for nombre in orden:
        html = (PRES / "slides" / f"{nombre}.html").read_text(encoding="utf-8")
        nota = re.search(r"<aside>(.*?)</aside>", html, re.S)
        html = re.sub(r"<aside>.*?</aside>\n?", "", html, flags=re.S)
        partes.append(f'<div class="frame">{html.strip()}\n</div>')
        if nota:
            partes.append(f'<div class="notes"><b>Notas:</b> {nota.group(1).strip()}</div>')
    fuente = deck["faces"]["inter"]["href"]
    salida = (
        '<!doctype html>\n<html lang="es"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">\n'
        f'<title>{deck["title"]}</title>\n<link rel="stylesheet" href="{fuente}">\n'
        f"<style>\n{BASE}{css}</style></head><body>\n" + "".join(partes) + "\n</body></html>\n"
    )
    destino = AQUI / "RadarOfertas_E5_Defensa.html"
    destino.write_text(salida, encoding="utf-8")
    print(f"{destino.name}: {len(orden)} láminas, variante {variante}")


if __name__ == "__main__":
    main()
