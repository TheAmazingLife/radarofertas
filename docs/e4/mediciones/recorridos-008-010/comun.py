from playwright.sync_api import sync_playwright, expect
URL="http://localhost:5174"
CLAVE="recorrido-local-2026"
def contexto(p, b):
    return b.new_context(viewport={"width":390,"height":844},is_mobile=True,has_touch=True,
        geolocation={"latitude":-36.8270,"longitude":-73.0498},permissions=["geolocation"],locale="es-CL")
def controles(pg):
    return [t.strip().replace("\n"," ") for t in pg.locator("button:visible, a:visible, label:visible, h1:visible, h2:visible, [role=status]:visible, [role=alert]:visible").all_inner_texts() if t.strip()]
def registrar(pg, correo):
    pg.goto(URL+"/registro"); pg.get_by_label("Correo").fill(correo); pg.get_by_role("textbox", name="Contraseña").fill(CLAVE)
    pg.get_by_role("checkbox").check(); pg.get_by_role("button", name="Crear cuenta").click(); pg.wait_for_load_state("networkidle")
def ingresar(pg, correo, clave=CLAVE):
    pg.goto(URL+"/ingresar"); pg.get_by_label("Correo").fill(correo); pg.get_by_role("textbox", name="Contraseña").fill(clave)
    pg.get_by_role("button", name="Ingresar").last.click(); pg.wait_for_load_state("networkidle")
