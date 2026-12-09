import { registerSW } from 'virtual:pwa-register'
import { rutaPermiteRecargar } from './actualizacion'

// Cada cuánto se mira si la persona cambió de pantalla, solo mientras hay una
// versión nueva esperando. Leer `location.pathname` no cuesta nada.
const INTERVALO_MS = 1000

/**
 * Registra el service worker de la PWA (opciones.ts) y lleva a la versión
 * nueva sin dejar a nadie en la vieja:
 *
 * - Al volver a la aplicación se pregunta por una versión nueva, porque una
 *   PWA instalada puede quedar abierta días sin navegar.
 * - Si la hay, la página se recarga en el próximo cambio de pantalla o al
 *   volver a la aplicación, siempre que sea una pantalla de consulta
 *   (actualizacion.ts). Nunca se recarga bajo la mano de la persona ni en un
 *   formulario.
 */
export function registrarServiceWorker(): void {
  if (!('serviceWorker' in navigator)) return

  let hayVersionNueva = false

  const recargarSiConviene = (): void => {
    if (hayVersionNueva && rutaPermiteRecargar(window.location.pathname)) {
      window.location.reload()
    }
  }

  registerSW({
    onNeedReload() {
      if (hayVersionNueva) return
      hayVersionNueva = true
      let ruta = window.location.pathname
      window.setInterval(() => {
        if (window.location.pathname === ruta) return
        ruta = window.location.pathname
        recargarSiConviene()
      }, INTERVALO_MS)
    },
    onRegisteredSW(_url, registro) {
      document.addEventListener('visibilitychange', () => {
        if (document.visibilityState !== 'visible') return
        recargarSiConviene()
        // Sin conexión falla; se vuelve a intentar en la próxima vuelta.
        registro?.update().catch(() => undefined)
      })
    },
  })
}
