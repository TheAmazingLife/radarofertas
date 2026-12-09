// A dónde vuelve la persona después de ingresar o de crear su cuenta, y el
// mensaje que explica por qué se le pide (RequiereSesion, Reportar y el botón
// "Ingresar" del encabezado guardan la ruta en `state.desde`).

export type Modo = 'ingresar' | 'registro'

const RUTAS_DE_CUENTA = new Set(['/ingresar', '/registro'])

/**
 * La ruta guardada en `state.desde`, si es una ruta interna de la aplicación.
 * Se descartan las de ingreso y registro (no tiene sentido volver a ellas) y
 * las que empiezan con `//` o `/\`, que el navegador leería como otro sitio.
 */
export function leerDesde(state: unknown): string | null {
  if (typeof state !== 'object' || state === null) return null
  const desde = (state as { desde?: unknown }).desde
  if (typeof desde !== 'string' || !desde.startsWith('/') || /^\/[/\\]/.test(desde)) return null
  const ruta = desde.split(/[?#]/)[0]
  return RUTAS_DE_CUENTA.has(ruta) ? null : desde
}

/** `state` para los enlaces entre ingresar, registro, términos y privacidad. */
export function conservarDesde(desde: string | null): { desde: string } | undefined {
  return desde === null ? undefined : { desde }
}

/** Mensaje de contexto según la pantalla de la que viene, o null si no hay. */
export function textoContexto(desde: string | null, modo: Modo): string | null {
  if (desde === null) return null
  const verbo = modo === 'ingresar' ? 'Ingresa' : 'Crea tu cuenta'
  if (desde === '/publicar') return `${verbo} para publicar tu oferta.`
  if (desde.startsWith('/oferta/')) return `${verbo} para confirmar o reportar esta oferta.`
  if (desde === '/mis-publicaciones') return `${verbo} para ver tus publicaciones.`
  if (desde === '/cuenta') return modo === 'ingresar' ? 'Ingresa para ver tu cuenta.' : null
  if (desde === '/moderacion') {
    return modo === 'ingresar' ? 'Ingresa con tu cuenta de moderación.' : null
  }
  return null
}
