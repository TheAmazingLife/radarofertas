import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { ErrorApi } from '../sesion/api'
import { buscarCercanas } from './api'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/geo+json' },
  })
}

const PLAZA = { lat: -36.827, lon: -73.0503 }

const FEATURE = {
  type: 'Feature',
  geometry: { type: 'Point', coordinates: [-73.05, -36.824] },
  properties: {
    id: '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b',
    descripcion: 'Pan amasado 2x1',
    categoria: { id: 4, nombre: 'Panadería y pastelería', icono_slug: 'panaderia' },
    foto_url: 'http://localhost:8000/ofertas/fotos/Xq3v9bT0kL2mN8pR4sW1yA.webp',
    created_at: '2026-11-15T12:00:00Z',
    expires_at: '2026-11-16T12:00:00Z',
    distancia_m: 333.4,
  },
}

describe('buscarCercanas', () => {
  const fetchFalso = vi.fn<typeof fetch>()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
  })

  afterEach(() => {
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('envía la posición en el cuerpo del POST y no en la URL', async () => {
    fetchFalso.mockResolvedValue(respuesta(200, { type: 'FeatureCollection', features: [] }))

    await buscarCercanas(PLAZA, 5)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/ofertas\/cercanas$/)
    expect(String(url)).not.toContain('36.827')
    expect(opciones?.method).toBe('POST')
    expect(JSON.parse(String(opciones?.body))).toEqual({
      lat: -36.827,
      lon: -73.0503,
      radio_km: 5,
    })
    expect(new Headers(opciones?.headers).has('Authorization')).toBe(false)
  })

  it('aplana cada Feature; las coordenadas GeoJSON vienen como [lon, lat]', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(200, { type: 'FeatureCollection', features: [FEATURE] }),
    )

    const [oferta] = await buscarCercanas(PLAZA, 5)

    expect(oferta).toEqual({
      id: FEATURE.properties.id,
      lat: -36.824,
      lon: -73.05,
      descripcion: 'Pan amasado 2x1',
      categoria: FEATURE.properties.categoria,
      fotoUrl: FEATURE.properties.foto_url,
      createdAt: '2026-11-15T12:00:00Z',
      expiresAt: '2026-11-16T12:00:00Z',
      distanciaReferenciaM: 333.4,
    })
  })

  it('sin conexión lanza ErrorApi con código 0', async () => {
    fetchFalso.mockRejectedValue(new TypeError('Failed to fetch'))

    const error = await buscarCercanas(PLAZA, 5).catch((e: unknown) => e)

    expect(error).toBeInstanceOf(ErrorApi)
    expect((error as ErrorApi).codigo).toBe(0)
  })

  it('usa el detail de la API cuando es texto', async () => {
    fetchFalso.mockResolvedValue(respuesta(422, { detail: 'La ubicación no es válida.' }))

    await expect(buscarCercanas(PLAZA, 5)).rejects.toMatchObject({
      codigo: 422,
      message: 'La ubicación no es válida.',
    })
  })

  it('con un detail que no es texto usa un mensaje genérico', async () => {
    fetchFalso.mockResolvedValue(respuesta(503, { detail: [{ msg: 'x' }] }))

    await expect(buscarCercanas(PLAZA, 5)).rejects.toMatchObject({
      codigo: 503,
      message: 'No pudimos cargar las ofertas. Inténtalo de nuevo.',
    })
  })
})
