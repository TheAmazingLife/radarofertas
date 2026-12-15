"""Arma RadarOfertas_E5_Defensa.html a partir de presentacion/.

Uso:
    python docs/e5/construir.py           # solo el HTML
    python docs/e5/construir.py --pdf     # el HTML y el PDF, una lámina por página

Toma el orden de deck.json, los estilos de deck.css y cada lámina de slides/.
Las notas del expositor (<aside>) quedan bajo cada lámina y no se imprimen.
El PDF se genera con Chromium sin interfaz (playwright) y la regla @page de
este archivo: 1920 × 1080 px por lámina, sin notas ni márgenes.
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
@media print{body{padding:0;background:#fff}.frame{zoom:1;box-shadow:none;page-break-after:always}.frame.last{page-break-after:auto}.notes{display:none}@page{size:1920px 1080px;margin:0}}
"""


def a_pdf(html: Path) -> Path:
    """Imprime el HTML único a PDF: una lámina por página, sin notas."""
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        sys.exit(
            "Falta playwright para el PDF:\n"
            "  python -m pip install playwright\n"
            "  python -m playwright install chromium"
        )
    destino = html.with_suffix(".pdf")
    with sync_playwright() as p:
        navegador = p.chromium.launch()
        pagina = navegador.new_page(viewport={"width": 1920, "height": 1080})
        pagina.goto(html.as_uri(), wait_until="load")
        # La tipografía viene de Google Fonts: esperar a que esté lista.
        pagina.evaluate("() => document.fonts.ready")
        pagina.wait_for_timeout(500)
        pagina.pdf(
            path=str(destino),
            width="1920px",
            height="1080px",
            print_background=True,
            margin={"top": "0", "bottom": "0", "left": "0", "right": "0"},
        )
        navegador.close()
    return destino


def main() -> None:
    deck = json.loads((PRES / "deck.json").read_text(encoding="utf-8"))
    orden = deck["order"]
    css = (PRES / "deck.css").read_text(encoding="utf-8")
    partes = []
    for posicion, nombre in enumerate(orden):
        html = (PRES / "slides" / f"{nombre}.html").read_text(encoding="utf-8")
        nota = re.search(r"<aside>(.*?)</aside>", html, re.S)
        html = re.sub(r"<aside>.*?</aside>\n?", "", html, flags=re.S)
        clase = "frame last" if posicion == len(orden) - 1 else "frame"
        partes.append(f'<div class="{clase}">{html.strip()}\n</div>')
        if nota:
            partes.append(f'<div class="notes"><b>Notas:</b> {nota.group(1).strip()}</div>')
    # Inter para el texto y Bricolage Grotesque para títulos y cifras (ADR-010).
    fuentes = "".join(
        f'<link rel="stylesheet" href="{cara["href"]}">\n' for cara in deck["faces"].values()
    )
    salida = (
        '<!doctype html>\n<html lang="es"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width,initial-scale=1">\n'
        f'<title>{deck["title"]}</title>\n{fuentes}'
        f"<style>\n{BASE}{css}</style></head><body>\n" + "".join(partes) + "\n</body></html>\n"
    )
    destino = AQUI / "RadarOfertas_E5_Defensa.html"
    destino.write_text(salida, encoding="utf-8")
    print(f"{destino.name}: {len(orden)} láminas")

    if "--pdf" in sys.argv[1:]:
        pdf = a_pdf(destino)
        print(f"{pdf.name}: {len(orden)} páginas")


if __name__ == "__main__":
    main()
