import { describe, expect, it } from 'vitest'
import { rutaPermiteRecargar } from './actualizacion'

describe('rutaPermiteRecargar', () => {
  it('recarga en las pantallas de consulta', () => {
    for (const ruta of ['/', '/lista', '/lista/', '/oferta/42', '/terminos', '/privacidad']) {
      expect(rutaPermiteRecargar(ruta), ruta).toBe(true)
    }
  })

  it('no recarga donde se perdería lo escrito o la foto del borrador', () => {
    for (const ruta of ['/publicar', '/publicar/', '/ingresar', '/registro', '/moderacion']) {
      expect(rutaPermiteRecargar(ruta), ruta).toBe(false)
    }
  })

  it('no recarga en rutas desconocidas', () => {
    expect(rutaPermiteRecargar('/oferta')).toBe(false)
    expect(rutaPermiteRecargar('/oferta/42/editar')).toBe(false)
  })
})
