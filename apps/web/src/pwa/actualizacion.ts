// Cuándo puede recargarse la página para tomar una versión nueva de la PWA.
//
// Con el service worker en `autoUpdate`, la versión nueva queda activa apenas
// se instala, pero la página abierta sigue con el JavaScript viejo hasta que
// se recarga. Recargar en medio de un formulario borraría lo escrito, y en
// /publicar también la foto: el borrador vive en memoria y no sobrevive a una
// recarga (publicar/borrador.ts). Por eso solo se recarga en pantallas de
// consulta.

const RUTAS_DE_CONSULTA = new Set(['/', '/lista', '/terminos', '/privacidad'])

/** `true` si en `ruta` no hay nada que se pierda al recargar. */
export function rutaPermiteRecargar(ruta: string): boolean {
  const normalizada = ruta.length > 1 ? ruta.replace(/\/+$/, '') : ruta
  return RUTAS_DE_CONSULTA.has(normalizada) || /^\/oferta\/[^/]+$/.test(normalizada)
}
