import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { obtenerOferta } from './api'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

const ID = '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b'

const DETALLE = {
  id: ID,
  descripcion: 'Pan amasado 2x1',
  categoria: { id: 4, nombre: 'Panadería y pastelería', icono_slug: 'panaderia' },
  foto_url: 'http://localhost:8000/ofertas/fotos/Xq3v9bT0kL2mN8pR4sW1yA.webp',
  created_at: '2026-12-07T09:00:00Z',
  expires_at: '2026-12-08T09:00:00Z',
  lat: -36.824,
  lon: -73.05,
}

describe('obtenerOferta', () => {
  const fetchFalso = vi.fn<typeof fetch>()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
  })

  afterEach(() => {
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('pide el detalle por id, sin sesión y sin caché', async () => {
    fetchFalso.mockResolvedValue(respuesta(200, DETALLE))

    await obtenerOferta(ID)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(new RegExp(`/ofertas/${ID}$`))
    expect(opciones?.cache).toBe('no-store')
    expect(new Headers(opciones?.headers).has('Authorization')).toBe(false)
  })

  it('aplana la respuesta a los nombres de la PWA', async () => {
    fetchFalso.mockResolvedValue(respuesta(200, DETALLE))

    await expect(obtenerOferta(ID)).resolves.toEqual({
      id: ID,
      descripcion: 'Pan amasado 2x1',
      categoria: DETALLE.categoria,
      fotoUrl: DETALLE.foto_url,
      createdAt: DETALLE.created_at,
      expiresAt: DETALLE.expires_at,
      lat: -36.824,
      lon: -73.05,
    })
  })

  it('un 404 significa que la oferta ya no está disponible', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(404, { detail: 'Esta oferta ya no está disponible.' }),
    )

    await expect(obtenerOferta(ID)).rejects.toMatchObject({
      codigo: 404,
      message: 'Esta oferta ya no está disponible.',
    })
  })

  it('sin conexión lanza ErrorApi con código 0', async () => {
    fetchFalso.mockRejectedValue(new TypeError('Failed to fetch'))

    await expect(obtenerOferta(ID)).rejects.toMatchObject({ codigo: 0 })
  })

  it('un 503 usa un mensaje genérico si el detail no es texto', async () => {
    fetchFalso.mockResolvedValue(respuesta(503, { detail: [{ msg: 'x' }] }))

    await expect(obtenerOferta(ID)).rejects.toMatchObject({
      codigo: 503,
      message: 'No pudimos cargar la oferta. Inténtalo de nuevo.',
    })
  })
})
