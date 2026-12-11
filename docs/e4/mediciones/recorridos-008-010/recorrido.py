"""Recorrido manual de la 008 (RF-9, RF-11, RF-13) y la 010 (RF-8) en local, con Chromium headless.

Uso, con la base recién cargada (reset.sh) y la PWA en http://localhost:5174:
    uv run --with playwright python -I recorrido.py [carpeta_salida]

Escribe resultados.json y capturas/*.png. Solo contra la base local: crea
cuentas, reporta, confirma y publica.
"""
import json, sys, re
from datetime import datetime, timezone
from pathlib import Path
AQUI = Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI))
from comun import *
S = sys.argv[1] if len(sys.argv) > 1 else str(AQUI)
FOTO = str(AQUI / "foto.jpg")
A,B,C,D,E=[f"d1000000-0000-4000-8000-00000000000{n}" for n in (1,3,4,5,2)]
DEMO="radar-demo-2026"
res=[]
def reg(esc,paso,esperado,obs,ok,pg=None):
    cap=None
    if pg is not None:
        cap=f"{esc}-{paso}.png".replace(" ","_"); pg.screenshot(path=f"{S}/capturas/{cap}",full_page=True)
    res.append(dict(escenario=esc,paso=paso,esperado=esperado,observado=obs,cumple=bool(ok),captura=cap,hora=datetime.now(timezone.utc).isoformat(timespec="seconds")))
    print(("OK  " if ok else "FALLA ")+f"{esc} {paso}: {obs[:160]}")
def texto(pg): return pg.locator("body").inner_text()
def ficha(pg,id): pg.goto(f"{URL}/oferta/{id}"); pg.wait_for_load_state("networkidle"); pg.wait_for_timeout(800)
def reportar(pg,id,motivo):
    ficha(pg,id); pg.get_by_role("button",name="Reportar esta oferta").click()
    pg.locator("dialog label", has_text=motivo).click(); pg.get_by_role("button",name="Enviar reporte").click(); pg.wait_for_timeout(1200)
def lista_contiene(pg,frag):
    pg.goto(URL+"/lista"); pg.wait_for_load_state("networkidle"); pg.wait_for_timeout(1500); return frag in texto(pg)
def publicar(pg,desc):
    pg.goto(URL+"/publicar"); pg.wait_for_load_state("networkidle"); pg.wait_for_timeout(800)
    pg.locator("input[type=file]").first.set_input_files(FOTO); pg.get_by_role("button",name="Usar esta foto").click(); pg.wait_for_timeout(1500)
    pg.get_by_role("button",name="Confirmar ubicación").click(); pg.wait_for_timeout(1000)
    pg.get_by_text("Otros",exact=True).click(); pg.locator("[id$='-descripcion']").fill(desc)
    pg.get_by_role("button",name="Publicar").last.click(); pg.wait_for_timeout(2500)
with sync_playwright() as p:
    b=p.chromium.launch(executable_path="/usr/bin/chromium-browser")
    def cuenta(correo,clave=CLAVE,nueva=False):
        pg=contexto(p,b).new_page()
        (registrar(pg,correo) if nueva else ingresar(pg,correo,clave)); return pg
    anon=contexto(p,b).new_page()
    r=[cuenta(f"reporta{i}@example.com",nueva=True) for i in (1,2,3)]
    pub=cuenta("publicador@example.com",DEMO); mod=cuenta("moderador@example.com",DEMO)
    # ---- 010, RF-8
    ficha(anon,E); t=texto(anon)
    reg("010","1a","Sin sesión: «¿Sigue disponible?», «Nadie ha confirmado todavía.» y botón «Ingresa para confirmar» (el quickstart dice «Sigue disponible»)",f"título: {'¿Sigue disponible?' in t}; contador: {'Nadie ha confirmado todavía.' in t}; botón: {'Ingresa para confirmar' in t}",'¿Sigue disponible?' in t and 'Nadie ha confirmado todavía.' in t and 'Ingresa para confirmar' in t,anon)
    anon.get_by_role("button",name="Ingresa para confirmar").click(); anon.wait_for_timeout(1000); t=texto(anon)
    reg("010","1b","Al tocarlo sin sesión, pide una cuenta y ofrece ingresar",f"URL {anon.url}; texto: {t[:200]!r}","/ingresar" in anon.url or "necesitas una cuenta" in t,anon)
    anon.get_by_label("Correo").fill("reporta1@example.com"); anon.get_by_role("textbox",name="Contraseña").fill(CLAVE); anon.get_by_role("button",name="Ingresar").last.click(); anon.wait_for_timeout(1500)
    reg("010","1c","Tras ingresar, vuelve a la ficha",f"URL {anon.url}",anon.url.endswith(f"/oferta/{E}"),anon)
    ficha(r[1],E); r[1].get_by_role("button",name="Sí, la vi disponible").click(); r[1].wait_for_timeout(1200); t=texto(r[1])
    reg("010","2a","Contador «1 persona dice que sigue disponible.» y botón «Confirmaste que sigue disponible»",f"contador: {'1 persona dice que sigue disponible.' in t}; botón: {'Confirmaste que sigue disponible' in t}","1 persona dice que sigue disponible." in t and "Confirmaste que sigue disponible" in t,r[1])
    ficha(r[1],E); t=texto(r[1])
    reg("010","2b","Al recargar sigue igual",f"contador: {'1 persona dice que sigue disponible.' in t}; botón: {'Confirmaste que sigue disponible' in t}","1 persona dice que sigue disponible." in t and "Confirmaste que sigue disponible" in t,r[1])
    ficha(r[2],E); r[2].get_by_role("button",name="Sí, la vi disponible").click(); r[2].wait_for_timeout(1200); t=texto(r[2])
    reg("010","3","Con una segunda cuenta: «2 personas dicen que sigue disponible.»",f"{'2 personas dicen que sigue disponible.' in t}","2 personas dicen que sigue disponible." in t,r[2])
    ficha(pub,E); pub.get_by_role("button",name="Sí, la vi disponible").click(); pub.wait_for_timeout(1200); t=texto(pub)
    reg("010","4","La autora: «No puedes confirmar tu propia oferta.»",f"{'No puedes confirmar tu propia oferta.' in t}","No puedes confirmar tu propia oferta." in t,pub)
    reg("010","5","Sigue visible «La disponibilidad no está garantizada.»",f"{'La disponibilidad no está garantizada.' in t}","La disponibilidad no está garantizada." in t)
    # ---- 008-1: tres reportes de spam ocultan
    for i in range(3): reportar(r[i],A,"Spam")
    t=texto(r[2]); frag="La Espiga del Biobío"
    ficha(anon,A); t2=texto(anon)
    en_lista=lista_contiene(anon,frag)
    # El mapa usa POST /ofertas/cercanas: se consulta igual que la PWA, desde el mismo punto.
    mapa=anon.request.post("http://localhost:8001/ofertas/cercanas",data={"lat":-36.8270,"lon":-73.0498,"radio_km":5}).json()
    en_mapa=any((f.get("id") or f["properties"].get("id"))==A for f in mapa["features"])
    reg("008","1","Tras el tercer reporte de spam, la ficha dice «Esta oferta ya no está disponible.» y la oferta no está en el mapa ni en la lista",f"ficha del tercero: {'Esta oferta ya no está disponible.' in t}; ficha recargada: {'Esta oferta ya no está disponible.' in t2}; en la lista: {en_lista}; en el mapa (consulta de la PWA, {len(mapa['features'])} ofertas): {en_mapa}",'Esta oferta ya no está disponible.' in t2 and not en_lista and not en_mapa,anon)
    # ---- 008-2: inapropiado oculta de inmediato y va a revisión
    reportar(r[0],B,"Contenido inapropiado"); ficha(anon,B); t=texto(anon)
    mod.goto(URL+"/moderacion"); mod.wait_for_load_state("networkidle"); mod.wait_for_timeout(1500); tm=texto(mod)
    reg("008","2","Un reporte inapropiado oculta de inmediato; el moderador la ve en «Ocultas por contenido inapropiado»",f"ficha: {'Esta oferta ya no está disponible.' in t}; sección: {'Ocultas por contenido inapropiado' in tm}; oferta en la cola: {'El Copihue Azul' in tm}",'Esta oferta ya no está disponible.' in t and 'Ocultas por contenido inapropiado' in tm and 'El Copihue Azul' in tm,mod)
    # ---- 008-3: límite de 3 publicaciones en 10 min
    lim=cuenta("limite@example.com",nueva=True); obs=[]
    for i in range(1,5):
        publicar(lim,f"Recorrido local {i}: oferta de prueba a $1.000"); t=texto(lim); obs.append(t)
    m=re.search(r"[^\n]*minuto[^\n]*",obs[3])
    reg("008","3","La cuarta publicación seguida muestra el mensaje con los minutos de espera",f"4.ª: {m.group(0) if m else obs[3][:200]!r}",bool(m),lim)
    # ---- 008-4: advertencias y suspensión
    for i in range(3): reportar(r[i],C,"Spam")
    pub.goto(URL+"/publicar"); pub.wait_for_load_state("networkidle"); pub.wait_for_timeout(1500); t=texto(pub)
    m=re.search(r"[^\n]*advertencias[^\n]*",t)
    reg("008","4a","Con 2 advertencias, Publicar muestra el aviso",f"{m.group(0) if m else t[:200]!r}",bool(m) and "2 advertencias" in m.group(0),pub)
    for i in range(3): reportar(r[i],D,"Spam")
    pub.goto(URL+"/publicar"); pub.wait_for_load_state("networkidle"); pub.wait_for_timeout(1500); t=texto(pub)
    m=re.search(r"[^\n]*(\d{1,2}[-/ ]\w+|\d{2}-\d{2}-\d{4})[^\n]*",t)
    linea=[l for l in t.splitlines() if "public" in l.lower()]
    reg("008","4b","Con la suspensión vigente, Publicar muestra la fecha en que podrá volver a publicar",f"{linea[:4]!r}",any(re.search(r"\d",l) for l in linea),pub)
    b.close()
json.dump(res,open(f"{S}/resultados.json","w"),ensure_ascii=False,indent=1)
