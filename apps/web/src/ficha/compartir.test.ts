import { describe, expect, it, vi } from 'vitest'
import { compartirEnlace, enlaceFicha } from './compartir'

const URL_FICHA = 'https://radarofertas-web.vercel.app/oferta/abc'

describe('enlaceFicha', () => {
  it('arma la dirección de la ficha con el origen', () => {
    expect(enlaceFicha('https://radarofertas-web.vercel.app', 'abc')).toBe(URL_FICHA)
  })
})

describe('compartirEnlace', () => {
  it('usa el menú del sistema y comparte solo la dirección', async () => {
    const share = vi.fn().mockResolvedValue(undefined)
    expect(await compartirEnlace(URL_FICHA, { share })).toBe('compartido')
    expect(share).toHaveBeenCalledWith({ url: URL_FICHA })
  })

  it('si la persona cierra el menú, no copia nada', async () => {
    const share = vi.fn().mockRejectedValue(new DOMException('cerrado', 'AbortError'))
    const writeText = vi.fn()
    expect(await compartirEnlace(URL_FICHA, { share, clipboard: { writeText } })).toBe('cancelado')
    expect(writeText).not.toHaveBeenCalled()
  })

  it('sin menú del sistema, copia al portapapeles', async () => {
    const writeText = vi.fn().mockResolvedValue(undefined)
    expect(await compartirEnlace(URL_FICHA, { clipboard: { writeText } })).toBe('copiado')
    expect(writeText).toHaveBeenCalledWith(URL_FICHA)
  })

  it('si el menú falla por otra causa, copia al portapapeles', async () => {
    const share = vi.fn().mockRejectedValue(new DOMException('no', 'NotAllowedError'))
    const writeText = vi.fn().mockResolvedValue(undefined)
    expect(await compartirEnlace(URL_FICHA, { share, clipboard: { writeText } })).toBe('copiado')
  })

  it('sin menú ni portapapeles, informa la falla', async () => {
    expect(await compartirEnlace(URL_FICHA, {})).toBe('fallo')
    const writeText = vi.fn().mockRejectedValue(new Error('sin permiso'))
    expect(await compartirEnlace(URL_FICHA, { clipboard: { writeText } })).toBe('fallo')
  })
})
