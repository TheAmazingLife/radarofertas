import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { guardarToken, borrarToken } from '../sesion/almacen'
import { MOTIVOS, reportarOferta } from './reportes'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

const ID = '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b'

describe('reportarOferta', () => {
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

  it('envía el motivo con la sesión a /ofertas/{id}/reportes', async () => {
    fetchFalso.mockResolvedValue(respuesta(201, { oculta: false }))

    await expect(reportarOferta(ID, 'spam')).resolves.toEqual({ oculta: false })

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(new RegExp(`/ofertas/${ID}/reportes$`))
    expect(opciones?.method).toBe('POST')
    expect(JSON.parse(String(opciones?.body))).toEqual({ motivo: 'spam' })
    expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
  })

  it('informa si la oferta quedó oculta', async () => {
    fetchFalso.mockResolvedValue(respuesta(201, { oculta: true }))

    await expect(reportarOferta(ID, 'contenido_inapropiado')).resolves.toEqual({ oculta: true })
  })

  it('un duplicado llega como ErrorApi 409 con el texto de la API', async () => {
    fetchFalso.mockResolvedValue(respuesta(409, { detail: 'Ya reportaste esta oferta.' }))

    await expect(reportarOferta(ID, 'agotada')).rejects.toMatchObject({
      codigo: 409,
      message: 'Ya reportaste esta oferta.',
    })
  })

  it('sin sesión no llama a la API', async () => {
    borrarToken()

    await expect(reportarOferta(ID, 'spam')).rejects.toMatchObject({ codigo: 401 })
    expect(fetchFalso).not.toHaveBeenCalled()
  })
})

describe('MOTIVOS', () => {
  it('son exactamente los cuatro del PRD (RF-9)', () => {
    expect(MOTIVOS.map((m) => m.valor)).toEqual([
      'agotada',
      'precio_falso',
      'spam',
      'contenido_inapropiado',
    ])
  })
})
