import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken } from '../sesion/almacen'
import { restaurarOferta, resumirReportes, suspenderAutor } from './apiRevisiones'

const ID = '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b'

describe('acciones de revisión', () => {
  const fetchFalso = vi.fn<typeof fetch>()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
    guardarToken('token-de-prueba')
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it.each([
    ['suspender', suspenderAutor],
    ['restaurar', restaurarOferta],
  ] as const)('%s hace POST a /moderacion/revisiones/{id}/%s', async (accion, llamar) => {
    fetchFalso.mockResolvedValue(new Response('{}', { status: 200 }))

    await llamar(ID)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(new RegExp(`/moderacion/revisiones/${ID}/${accion}$`))
    expect(opciones?.method).toBe('POST')
  })
})

describe('resumirReportes', () => {
  it('nombra los motivos con su cantidad', () => {
    expect(resumirReportes({ contenido_inapropiado: 1, spam: 2 })).toBe(
      '1 contenido inapropiado · 2 spam',
    )
  })
})
