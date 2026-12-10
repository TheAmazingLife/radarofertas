"""Medición automática de RNF-U-3 («controles de al menos 48 × 48 px CSS») en la
PWA de producción de RadarOfertas, sin sesión y en modo de solo lectura.

Uso (desde cualquier carpeta; escribe junto a este archivo):
    uv run --with playwright python -I medir.py [carpeta_salida]

Salidas: resultados.json (datos crudos), capturas/*.png y resultado.md.

Solo lectura: toda petición que no sea GET/HEAD/OPTIONS se aborta, salvo
POST /ofertas/cercanas, que el mapa envía por su cuenta para consultar las
ofertas cercanas. Las peticiones abortadas quedan registradas.
"""

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

from playwright.sync_api import sync_playwright

URL = "https://radarofertas-web.vercel.app"
CHROMIUM = "/usr/bin/chromium-browser"
UMBRAL = 48.0
SALIDA = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
CAPTURAS = SALIDA / "capturas"

# Función que corre en la página: enumera y mide los elementos interactivos.
MEDIR_JS = r"""
(umbral) => {
  const SEL = 'button, a[href], input:not([type=hidden]), select, textarea, [role=button], ' +
    '[role=link], [role=tab], [tabindex="0"], .leaflet-control a, .leaflet-marker-icon';
  const vistos = new Set();
  const salida = [];
  const ocultos = [];
  const rr = (r) => ({ x: r.x, y: r.y, w: r.width, h: r.height });
  const texto = (e) => (e.textContent || '').replace(/\s+/g, ' ').trim();
  const etiqueta = (e) => {
    const al = e.getAttribute('aria-label');
    if (al) return al.trim();
    const lb = e.getAttribute('aria-labelledby');
    if (lb) {
      const t = lb.split(/\s+/).map((id) => document.getElementById(id))
        .filter(Boolean).map(texto).join(' ');
      if (t) return t;
    }
    if (e.labels && e.labels.length) return texto(e.labels[0]);
    const t = texto(e);
    if (t) return t.slice(0, 80);
    if (e.getAttribute('aria-hidden') === 'true')
      return `(sin nombre; aria-hidden, enlace a ${e.getAttribute('href') || '?'})`;
    return e.getAttribute('title') || e.getAttribute('placeholder') || e.getAttribute('alt') ||
      (e.querySelector('img[alt]') || {}).alt || e.getAttribute('name') || '(sin etiqueta)';
  };
  const selector = (e) => {
    let s = e.tagName.toLowerCase();
    if (e.id) s += '#' + e.id;
    const tipo = e.getAttribute('type');
    if (tipo) s += `[type=${tipo}]`;
    const href = e.getAttribute('href');
    if (href && e.tagName === 'A') s += `[href="${href.slice(0, 40)}"]`;
    const cls = (typeof e.className === 'string' ? e.className : '').split(/\s+/)
      .filter((c) => c && !c.includes(':') && !c.includes('[')).slice(0, 3);
    if (cls.length) s += '.' + cls.join('.');
    const padre = e.parentElement;
    if (padre) {
      const pc = (typeof padre.className === 'string' ? padre.className : '').split(/\s+/)
        .filter((c) => c && !c.includes(':') && !c.includes('[')).slice(0, 2);
      s = padre.tagName.toLowerCase() + (pc.length ? '.' + pc.join('.') : '') + ' > ' + s;
    }
    return s;
  };
  const clase = (e) => {
    if (e.classList.contains('leaflet-container')) return 'contenedor-mapa';
    if (e.tagName === 'A') {
      if (e.closest('.leaflet-control-attribution')) return 'enlace-en-linea';
      const disp = getComputedStyle(e).display;
      const padre = e.parentElement;
      if (disp === 'inline' && padre && /^(P|SPAN|LI|SMALL|LABEL|DD|TD)$/.test(padre.tagName)
          && texto(padre).length > texto(e).length + 3) return 'enlace-en-linea';
    }
    return 'control';
  };
  for (const e of document.querySelectorAll(SEL)) {
    if (vistos.has(e)) continue;
    vistos.add(e);
    const r = e.getBoundingClientRect();
    const visible = e.checkVisibility({ checkOpacity: true, checkVisibilityCSS: true });
    if (!visible || r.width === 0 || r.height === 0) continue;
    if (r.width <= 1 || r.height <= 1) { ocultos.push({ etiqueta: etiqueta(e), selector: selector(e) }); continue; }
    const vw = innerWidth, vh = innerHeight;
    const enViewport = r.right > 0 && r.bottom > 0 && r.left < vw && r.top < vh;
    let cubierto = null;
    const cx = r.x + r.width / 2, cy = r.y + r.height / 2;
    if (cx >= 0 && cy >= 0 && cx < vw && cy < vh) {
      const h = document.elementFromPoint(cx, cy);
      cubierto = !(h && (h === e || e.contains(h) || h.contains(e)));
      if (cubierto && h) cubierto = selector(h);
    }
    // Área táctil efectiva posible: ancestro que maneja el toque (label, a, button,
    // role=button) o el label asociado a un input. Un div contenedor no cuenta.
    let efectiva = null;
    // Un label solo activa los campos de formulario: para un enlace o un botón,
    // tocar el resto del label marca la casilla, no sigue el enlace.
    const esCampo = /^(INPUT|SELECT|TEXTAREA)$/.test(e.tagName);
    const anc = e.parentElement && e.parentElement.closest(
      esCampo ? 'label, a[href], button, [role=button]' : 'a[href], button, [role=button]');
    const lab = (esCampo && e.labels && e.labels.length) ? e.labels[0] : null;
    const cand = anc || lab;
    if (cand) {
      const ra = cand.getBoundingClientRect();
      efectiva = { selector: selector(cand), w: ra.width, h: ra.height };
    }
    // Caja visual: primer hijo con fondo visible, si es menor que el control.
    let visual = null;
    // En los pines de Leaflet el primer hijo con fondo es el punto interior, no el pin: se omite.
    if (!e.classList.contains('leaflet-marker-icon')) for (const hijo of e.querySelectorAll(':scope > *')) {
      const rh = hijo.getBoundingClientRect();
      const bg = getComputedStyle(hijo).backgroundColor;
      if (bg && bg !== 'rgba(0, 0, 0, 0)' && (rh.width < r.width - 0.5 || rh.height < r.height - 0.5)) {
        visual = { w: rh.width, h: rh.height };
        break;
      }
    }
    salida.push({
      etiqueta: etiqueta(e), selector: selector(e), rol: e.getAttribute('role') || e.tagName.toLowerCase(),
      clase: clase(e), ...rr(r), cumple: r.width >= umbral && r.height >= umbral,
      en_viewport: enViewport, cubierto, area_efectiva: efectiva, caja_visual: visual,
    });
  }
  return { controles: salida, ocultos };
}
"""


def main() -> None:
    CAPTURAS.mkdir(parents=True, exist_ok=True)
    inicio = datetime.now(timezone.utc)
    abortadas: list[dict] = []
    pantallas: list[dict] = []
    notas: list[str] = []

    with sync_playwright() as p:
        nav = p.chromium.launch(executable_path=CHROMIUM, headless=True)
        ctx = nav.new_context(
            viewport={"width": 390, "height": 844},
            device_scale_factor=3,
            is_mobile=True,
            has_touch=True,
            locale="es-CL",
            timezone_id="America/Santiago",
            service_workers="block",  # para que page.route vea todas las peticiones
        )

        def guardia(route, req):
            if req.method in ("GET", "HEAD", "OPTIONS") or (
                req.method == "POST" and req.url.rstrip("/").endswith("/ofertas/cercanas")
            ):
                route.continue_()
            else:
                abortadas.append({"metodo": req.method, "url": req.url})
                route.abort()

        ctx.route("**/*", guardia)
        pg = ctx.new_page()

        def esperar(ms: int = 1500) -> None:
            try:
                pg.wait_for_load_state("networkidle", timeout=15000)
            except Exception:
                pass
            pg.wait_for_timeout(ms)

        def medir(nombre: str, descripcion: str) -> dict:
            datos = pg.evaluate(MEDIR_JS, UMBRAL)
            archivo = f"{len(pantallas) + 1:02d}-{nombre}.png"
            pg.screenshot(path=str(CAPTURAS / archivo))
            pantalla = {
                "pantalla": nombre,
                "descripcion": descripcion,
                "url": pg.url,
                "captura": f"capturas/{archivo}",
                **datos,
            }
            pantallas.append(pantalla)
            return pantalla

        def no_medida(nombre: str, motivo: str) -> None:
            pantallas.append({"pantalla": nombre, "descripcion": motivo, "url": pg.url,
                              "no_medida": True, "controles": [], "ocultos": []})

        # 1. Mapa, estado inicial.
        pg.goto(URL + "/", wait_until="domcontentloaded")
        esperar(3000)
        inicial = medir("mapa", "Mapa (inicio), estado inicial sin sesión ni permiso de ubicación")
        # Los pines individuales llevan `title` (la descripción); los grupos, no.
        marcadores = pg.locator(".leaflet-marker-icon")
        grupos = pg.locator(".leaflet-marker-icon:not([title])")
        resumen_mapa = {
            "marcadores_visibles": marcadores.count(),
            "pines_individuales": pg.locator(".leaflet-marker-icon[title]").count(),
            "grupos": grupos.count(),
            "ofertas_en_grupos": sum(
                int(t) for t in grupos.all_inner_texts() if t.strip().isdigit()
            ),
        }

        # 2. Panel de radio de búsqueda abierto.
        radio = pg.locator("button[aria-label^='Radio de búsqueda:']")
        if radio.count():
            radio.first.click()
            pg.wait_for_timeout(600)
            medir("mapa-panel-radio", "Mapa con el panel «Radio de búsqueda» abierto")
            radio.first.click()
            pg.wait_for_timeout(400)
        else:
            no_medida("mapa-panel-radio", "No se encontró el botón de radio")

        # 3. Chip de ubicación expandido (se mide «Entendido», no se toca).
        chip = pg.locator("button[aria-expanded]", has_text="Desde")
        if chip.count():
            chip.first.click()
            pg.wait_for_timeout(600)
            medir("mapa-chip-ubicacion", "Mapa con el chip de ubicación expandido")
            chip.first.click()
            pg.wait_for_timeout(400)
        else:
            no_medida("mapa-chip-ubicacion", "No apareció el chip de ubicación")

        # 4. Tarjeta de una oferta: tocar un pin individual (no un grupo) cuyo
        #    centro no esté tapado por otro elemento. Tocar un grupo solo acerca
        #    el mapa; se hace como máximo 4 veces.
        TOCABLE_JS = """(sel) => {
          const out = [];
          document.querySelectorAll(sel).forEach((e, i) => {
            const r = e.getBoundingClientRect();
            const x = r.x + r.width / 2, y = r.y + r.height / 2;
            if (x < 0 || y < 0 || x >= innerWidth || y >= innerHeight) return;
            const h = document.elementFromPoint(x, y);
            if (h && (h === e || e.contains(h))) out.push([x, y]);
          });
          return out;
        }"""
        tarjeta = pg.locator("[aria-label^='Oferta:']")
        id_oferta = None
        abierta = False
        for _ in range(5):
            puntos = pg.evaluate(TOCABLE_JS, ".leaflet-marker-icon[title]")
            for x, y in puntos[:3]:
                pg.mouse.click(x, y)
                try:
                    tarjeta.first.wait_for(state="visible", timeout=3000)
                    abierta = True
                    break
                except Exception:
                    continue
            if abierta:
                break
            grupos_libres = pg.evaluate(TOCABLE_JS, ".leaflet-marker-icon:not([title])")
            if not grupos_libres:
                break
            pg.mouse.click(*grupos_libres[0])
            pg.wait_for_timeout(1500)
        if abierta:
            pg.wait_for_timeout(800)
            medir("mapa-tarjeta-oferta", "Mapa con la tarjeta de una oferta abierta (tocando un pin)")
            enlace = pg.locator("a[href^='/oferta/']")
            if enlace.count():
                id_oferta = enlace.first.get_attribute("href")
        else:
            no_medida("mapa-tarjeta-oferta", "No se logró abrir la tarjeta tocando un pin")

        # 5. Lista de ofertas.
        pg.goto(URL + "/lista", wait_until="domcontentloaded")
        esperar(2500)
        medir("lista", "Lista de ofertas")
        resumen_mapa["ofertas_en_lista"] = pg.locator("main a[href^='/oferta/']").count()
        notas.append("«Borrar la búsqueda» (lista) no se midió: solo aparece al escribir en el buscador.")
        if not id_oferta:
            enlace = pg.locator("a[href^='/oferta/']")
            if enlace.count():
                id_oferta = enlace.first.get_attribute("href")

        # 6. Ficha de una oferta (Confirmar, Reportar y Compartir se miden sin tocar).
        if id_oferta:
            pg.goto(URL + id_oferta, wait_until="domcontentloaded")
            esperar(2500)
            medir("ficha", f"Ficha de una oferta ({id_oferta})")
        else:
            no_medida("ficha", "No había ofertas visibles para abrir una ficha")

        # 7. «Publicar» sin sesión: se toca el enlace de la barra inferior.
        pg.goto(URL + "/", wait_until="domcontentloaded")
        esperar(2000)
        publicar = pg.locator("nav a", has_text="Publicar")
        if publicar.count():
            publicar.first.click()
            esperar(1500)
            medir("publicar-sin-sesion", f"Destino de «Publicar» sin sesión ({pg.url})")
        else:
            no_medida("publicar-sin-sesion", "No se encontró «Publicar» en la barra inferior")

        # 8. Otras pantallas públicas.
        for ruta, nombre, desc in [
            ("/ingresar", "ingresar", "Iniciar sesión"),
            ("/registro", "registro", "Crear cuenta"),
            ("/cuenta", "cuenta-sin-sesion", "«Mi cuenta» sin sesión"),
            ("/terminos", "terminos", "Términos de uso"),
            ("/privacidad", "privacidad", "Política de privacidad"),
        ]:
            if any(x.get("url", "").rstrip("/").endswith(ruta) for x in pantallas):
                continue
            pg.goto(URL + ruta, wait_until="domcontentloaded")
            esperar(1500)
            previa = next((i for i, x in enumerate(pantallas, 1)
                           if not x.get("no_medida") and x["url"] == pg.url), None)
            if previa:
                no_medida(nombre, f"{desc}: redirige a {pg.url.replace(URL, '')}, la misma pantalla "
                          f"que la #{previa}; no se vuelve a contar")
                continue
            medir(nombre, desc if pg.url.rstrip("/").endswith(ruta) else f"{desc} (redirige a {pg.url})")

        version = nav.version
        nav.close()

    fin = datetime.now(timezone.utc)
    resultados = {
        "inicio_utc": inicio.isoformat(timespec="seconds"),
        "fin_utc": fin.isoformat(timespec="seconds"),
        "chromium": version,
        "url": URL,
        "viewport": "390 × 844, deviceScaleFactor 3, isMobile, hasTouch",
        "umbral_px": UMBRAL,
        "mapa": resumen_mapa,
        "peticiones_abortadas": abortadas,
        "notas": notas,
        "pantallas": pantallas,
    }
    (SALIDA / "resultados.json").write_text(json.dumps(resultados, ensure_ascii=False, indent=2))
    (SALIDA / "resultado.md").write_text(informe(resultados))
    print(f"Listo: {SALIDA / 'resultado.md'}")


def fmt(v: float) -> str:
    return f"{v:.1f}".rstrip("0").rstrip(".")


def informe(r: dict) -> str:
    pans = r["pantallas"]
    L: list[str] = []
    a = L.append
    a("# Medición de RNF-U-3: tamaño de los controles en la PWA de producción\n")
    a("| Dato | Valor |\n|---|---|")
    a(f"| Fecha y hora (UTC) | {r['inicio_utc']} a {r['fin_utc']} |")
    a(f"| Navegador | Chromium {r['chromium']} (`/usr/bin/chromium-browser`, headless, Playwright) |")
    a(f"| URL | <{r['url']}> |")
    a(f"| Dispositivo emulado | {r['viewport']} (teléfono de ~6\") |")
    m = r["mapa"]
    a(f"| Datos en el mapa al medir (estado inicial) | {m['marcadores_visibles']} marcadores: "
      f"{m['pines_individuales']} pin(es) individual(es) y {m['grupos']} grupos que suman "
      f"{m['ofertas_en_grupos']} ofertas; la lista mostraba {m.get('ofertas_en_lista', '?')} "
      "ofertas (los pines dependen del encuadre del mapa) |")
    a(f"| Peticiones de escritura abortadas | {len(r['peticiones_abortadas'])} |")
    a("")
    a("Requisito: RNF-U-3, «Controles ≥ 48 × 48 px CSS» (PRD §6.4 Usabilidad y accesibilidad; "
      "quickstart de la 002, fila 18).\n")
    a("## Método\n")
    a("- Script `medir.py` (Python + Playwright) contra producción, **sin sesión y en solo lectura**: "
      "toda petición que no sea GET, HEAD u OPTIONS se aborta y se registra, salvo "
      "`POST /ofertas/cercanas`, que el mapa envía solo para consultar las ofertas cercanas. "
      "No se escribió en ningún campo ni se tocaron Confirmar, Reportar, Compartir ni Cómo llegar.")
    a("- Pantallas: mapa (inicio), mapa con el panel de radio abierto, mapa con el chip de ubicación "
      "expandido, mapa con la tarjeta de una oferta (tocando un pin individual), lista, ficha de una "
      "oferta, destino de «Publicar» sin sesión, ingresar, registro, cuenta sin sesión, términos y privacidad.")
    a("- Elementos medidos: `button`, `a[href]`, `input` no oculto, `select`, `textarea`, `[role=button]`, "
      "`[role=link]`, `[role=tab]`, `[tabindex=\"0\"]`, controles de Leaflet (`.leaflet-control a`) y "
      "pines (`.leaflet-marker-icon`).")
    a("- Se cuenta un elemento si `checkVisibility()` es verdadero y su `getBoundingClientRect()` no es "
      "nulo, aunque esté fuera de la pantalla (por ejemplo, filtros del carrusel horizontal o controles "
      "más abajo en la página): su tamaño no depende de la posición. Se excluyen los de 1 px o menos "
      "(texto solo para lectores de pantalla).")
    a("- Cumple si ancho ≥ 48 y alto ≥ 48 px CSS, comparando los valores sin redondear.")
    a("- El contenedor del mapa de Leaflet (`tabindex=0`, ocupa casi toda la pantalla) no es un control "
      "y se excluye del conteo. Los enlaces dentro de una línea de texto (por ejemplo, la atribución "
      "del mapa) se cuentan como controles y se marcan aparte, porque WCAG 2.2 (criterio 2.5.8) los exime.")
    a("- Área táctil efectiva: para los que no cumplen se anota el ancestro que sí recibe el toque "
      "(`label`, `a`, `button`, `[role=button]` o el `label` del `input`). Es solo informativo y no se "
      "cuenta como cumplimiento. Un `div` contenedor no cuenta, porque su relleno no activa el control.")
    a("- Veredicto: Cumple si ningún control falla; No cumple si falla más de la mitad; si no, Cumple parcialmente.")
    a("- El PRD indica como verificación la auditoría «tap targets» de Lighthouse y una revisión en un "
      "teléfono de 6\". Esta medición no es esa auditoría ni una prueba con usuarios: mide las cajas "
      "con `getBoundingClientRect` en un navegador emulado.\n")

    a("## Resumen por pantalla\n")
    a("| # | Pantalla | URL | Controles | Cumplen | No cumplen | De ellos, enlaces en línea |")
    a("|---|---|---|---|---|---|---|")
    tot = falla_tot = 0
    unicos: dict[tuple, dict] = {}
    for i, p in enumerate(pans, 1):
        if p.get("no_medida"):
            a(f"| {i} | {p['pantalla']} | — | No medida: {p['descripcion']} | | | |")
            continue
        cs = [c for c in p["controles"] if c["clase"] != "contenedor-mapa"]
        no = [c for c in cs if not c["cumple"]]
        inl = [c for c in no if c["clase"] == "enlace-en-linea"]
        tot += len(cs)
        falla_tot += len(no)
        ruta = p["url"].replace(r["url"], "") or "/"
        a(f"| {i} | {p['descripcion']} | `{ruta}` | {len(cs)} | {len(cs) - len(no)} | {len(no)} | {len(inl)} |")
        for c in no:
            unicos.setdefault((c["etiqueta"], fmt(c["w"]), fmt(c["h"])), {**c, "pantallas": []})[
                "pantallas"].append(p["pantalla"])
    a(f"| | **Total (con repeticiones del encabezado y la barra en cada pantalla)** | | **{tot}** | "
      f"**{tot - falla_tot}** | **{falla_tot}** | |\n")

    a("## Controles que no cumplen\n")
    for i, p in enumerate(pans, 1):
        if p.get("no_medida"):
            continue
        no = [c for c in p["controles"] if c["clase"] != "contenedor-mapa" and not c["cumple"]]
        if not no:
            continue
        a(f"### {i}. {p['descripcion']}\n")
        a("| Etiqueta o texto | Selector aproximado | Ancho × alto (px CSS) | Tipo | En pantalla | Área efectiva posible (no cuenta) |")
        a("|---|---|---|---|---|---|")
        for c in no:
            ef = c["area_efectiva"]
            ef_txt = f"`{ef['selector']}` {fmt(ef['w'])} × {fmt(ef['h'])}" if ef else "—"
            vis = "sí" if c["en_viewport"] else "no (desplazar)"
            if c["cubierto"]:
                vis += f"; tapado por `{c['cubierto']}`"
            et = c["etiqueta"].replace("|", "/")
            a(f"| {et} | `{c['selector']}` | {fmt(c['w'])} × {fmt(c['h'])} | {c['clase']} | {vis} | {ef_txt} |")
        a("")

    a("### Lista consolidada (sin repetir entre pantallas)\n")
    a("| Etiqueta o texto | Ancho × alto (px CSS) | Tipo | Pantallas |")
    a("|---|---|---|---|")
    for (et, w, h), c in unicos.items():
        a(f"| {et.replace('|', '/')} | {w} × {h} | {c['clase']} | {', '.join(c['pantallas'])} |")
    a("")

    visuales = []
    for p in pans:
        for c in p.get("controles", []):
            if c["cumple"] and c["caja_visual"] and (c["caja_visual"]["w"] < UMBRAL or c["caja_visual"]["h"] < UMBRAL):
                visuales.append((p["pantalla"], c))
    a("## Notas\n")
    if visuales:
        vistos = set()
        a("- Controles que cumplen con su caja táctil, pero cuyo dibujo visible (la píldora o el círculo, "
          "tomado como el primer hijo con color de fondo; no se calcula para los pines) es menor de 48 px. "
          "El toque se recibe en toda la caja del botón, así que no afecta el cumplimiento:")
        for pant, c in visuales:
            k = (c["etiqueta"], fmt(c["caja_visual"]["w"]), fmt(c["caja_visual"]["h"]))
            if k in vistos:
                continue
            vistos.add(k)
            a(f"  - {c['etiqueta']} ({pant}): caja {fmt(c['w'])} × {fmt(c['h'])}, dibujo "
              f"{fmt(c['caja_visual']['w'])} × {fmt(c['caja_visual']['h'])}.")
    tapados = {(c["etiqueta"], p["pantalla"]) for p in pans for c in p.get("controles", [])
               if c.get("cubierto") and c["clase"] != "contenedor-mapa"}
    if tapados:
        a("- Controles cuyo centro queda tapado por otro elemento al medir (campo `cubierto` en resultados.json; es por paneles abiertos sobre el mapa): "
          + "; ".join(f"{e} ({p})" for e, p in sorted(tapados)) + ".")
    ocultos = sum(len(p.get("ocultos", [])) for p in pans)
    a(f"- Elementos excluidos por medir 1 px o menos (solo para lectores de pantalla): {ocultos}.")
    for n in r["notas"]:
        a(f"- {n}")
    if r["peticiones_abortadas"]:
        a("- Peticiones abortadas por la guardia de solo lectura:")
        for q in r["peticiones_abortadas"]:
            a(f"  - {q['metodo']} {q['url']}")
    a("- Los datos son del momento de la medición: la cantidad de ofertas cambia cada hora, y con ella "
      "los pines y las pantallas de lista y ficha.")
    a("- Datos crudos en `resultados.json`; capturas en `capturas/`.\n")

    a("## Conclusión\n")
    if falla_tot == 0:
        ver = "Cumple"
    elif falla_tot > tot / 2:
        ver = "No cumple"
    else:
        ver = "Cumple parcialmente"
    a(f"**{ver}**: {tot - falla_tot} de {tot} controles medidos (contando las repeticiones por pantalla) "
      f"miden al menos 48 × 48 px CSS; {len(unicos)} controles distintos no llegan, "
      f"{sum(1 for c in unicos.values() if c['clase'] != 'enlace-en-linea')} si se descuentan los "
      "enlaces en línea de texto.")
    return "\n".join(L) + "\n"


if __name__ == "__main__":
    main()
