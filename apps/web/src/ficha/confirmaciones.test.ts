import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken } from '../sesion/almacen'
import { confirmarOferta, obtenerConfirmaciones, textoConfirmaciones } from './confirmaciones'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

const ID = '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b'

describe('confirmaciones', () => {
  const fetchFalso = vi.fn<typeof fetch>()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  describe('obtenerConfirmaciones', () => {
    it('sin sesión consulta sin token y sin caché', async () => {
      fetchFalso.mockResolvedValue(respuesta(200, { n_confirmaciones: 3, confirmada: null }))

      await expect(obtenerConfirmaciones(ID)).resolves.toEqual({
        n_confirmaciones: 3,
        confirmada: null,
      })

      const [url, opciones] = fetchFalso.mock.calls[0]
      expect(String(url)).toMatch(new RegExp(`/ofertas/${ID}/confirmaciones$`))
      expect(opciones?.method ?? 'GET').toBe('GET')
      expect(opciones?.cache).toBe('no-store')
      expect(new Headers(opciones?.headers).has('Authorization')).toBe(false)
    })

    it('con sesión envía el token para saber si ya confirmó', async () => {
      guardarToken('token-de-prueba')
      fetchFalso.mockResolvedValue(respuesta(200, { n_confirmaciones: 1, confirmada: true }))

      await expect(obtenerConfirmaciones(ID)).resolves.toEqual({
        n_confirmaciones: 1,
        confirmada: true,
      })

      const [, opciones] = fetchFalso.mock.calls[0]
      expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
    })

    it('una oferta que ya no está llega como ErrorApi 404 con el texto de la API', async () => {
      fetchFalso.mockResolvedValue(respuesta(404, { detail: 'Esta oferta ya no está disponible.' }))

      await expect(obtenerConfirmaciones(ID)).rejects.toMatchObject({
        codigo: 404,
        message: 'Esta oferta ya no está disponible.',
      })
    })

    it('sin conexión llega como ErrorApi 0', async () => {
      fetchFalso.mockRejectedValue(new TypeError('Failed to fetch'))

      await expect(obtenerConfirmaciones(ID)).rejects.toMatchObject({ codigo: 0 })
    })
  })

  describe('confirmarOferta', () => {
    it('hace POST con la sesión a /ofertas/{id}/confirmaciones', async () => {
      guardarToken('token-de-prueba')
      fetchFalso.mockResolvedValue(respuesta(201, { n_confirmaciones: 2, confirmada: true }))

      await expect(confirmarOferta(ID)).resolves.toEqual({ n_confirmaciones: 2, confirmada: true })

      const [url, opciones] = fetchFalso.mock.calls[0]
      expect(String(url)).toMatch(new RegExp(`/ofertas/${ID}/confirmaciones$`))
      expect(opciones?.method).toBe('POST')
      expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
    })

    it('un segundo voto llega como ErrorApi 409 con el texto de la API', async () => {
      guardarToken('token-de-prueba')
      fetchFalso.mockResolvedValue(respuesta(409, { detail: 'Ya confirmaste esta oferta.' }))

      await expect(confirmarOferta(ID)).rejects.toMatchObject({
        codigo: 409,
        message: 'Ya confirmaste esta oferta.',
      })
    })

    it('sin sesión no llama a la API', async () => {
      await expect(confirmarOferta(ID)).rejects.toMatchObject({ codigo: 401 })
      expect(fetchFalso).not.toHaveBeenCalled()
    })
  })
})

describe('textoConfirmaciones', () => {
  it('distingue cero, una y varias personas', () => {
    expect(textoConfirmaciones(0)).toBe('Nadie ha confirmado todavía.')
    expect(textoConfirmaciones(1)).toBe('1 persona dice que sigue disponible.')
    expect(textoConfirmaciones(7)).toBe('7 personas dicen que sigue disponible.')
  })

  it('no promete disponibilidad (FR-010)', () => {
    for (const n of [0, 1, 7]) {
      expect(textoConfirmaciones(n)).not.toMatch(/garantiza|está disponible/i)
    }
  })
})
