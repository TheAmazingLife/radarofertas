import { describe, expect, it } from 'vitest'
import vercelJson from '../../vercel.json?raw'

describe('vercel.json', () => {
  const { rewrites } = JSON.parse(vercelJson) as { rewrites: { source: string }[] }
  // La fuente de la regla es una expresión regular válida también en JS.
  const aIndex = new RegExp(`^${rewrites[0].source}$`)

  it('el fallback de la SPA no tapa el service worker, el manifiesto ni los íconos', () => {
    for (const ruta of [
      '/sw.js',
      '/workbox-1a2b3c4d.js',
      '/manifest.webmanifest',
      '/favicon.svg',
      '/iconos/icono-192.png',
      '/assets/index-abc123.js',
    ]) {
      expect(aIndex.test(ruta), ruta).toBe(false)
    }
  })

  it('las rutas de la SPA siguen yendo a index.html', () => {
    for (const ruta of ['/', '/lista', '/oferta/123', '/publicar', '/moderacion']) {
      expect(aIndex.test(ruta), ruta).toBe(true)
    }
  })
})
