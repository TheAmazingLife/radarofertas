import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { avisarAlPerderSesion } from '../sesion/api'
import { borrarToken, guardarToken } from '../sesion/almacen'
import { obtenerCategorias, publicarOferta } from './api'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

const solicitud = {
  id: '6f1c2a3b-4d5e-4f60-8a7b-9c0d1e2f3a4b',
  foto: {
    archivo: new Blob(['bytes'], { type: 'image/webp' }),
    tipo: 'image/webp' as const,
    ancho: 1280,
    alto: 960,
  },
  descripcion: '  Protector solar 2x1  ',
  categoriaId: 5,
  ubicacion: { lat: -36.827, lon: -73.0503 },
}

describe('cliente de la API de publicar', () => {
  const fetchFalso = vi.fn<typeof fetch>()
  const aviso = vi.fn()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
    avisarAlPerderSesion(aviso)
    guardarToken('token-de-prueba')
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('publicarOferta envía un multipart con los campos del contrato y el token', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(201, { id: solicitud.id, estado: 'pendiente', created_at: '', expires_at: '' }),
    )

    const oferta = await publicarOferta(solicitud)

    expect(oferta.estado).toBe('pendiente')
    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/ofertas$/)
    expect(opciones?.method).toBe('POST')
    expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
    // El navegador pone el Content-Type con el separador del multipart.
    expect(new Headers(opciones?.headers).has('Content-Type')).toBe(false)

    const cuerpo = opciones?.body as FormData
    expect(cuerpo.get('id')).toBe(solicitud.id)
    expect(cuerpo.get('descripcion')).toBe('Protector solar 2x1')
    expect(cuerpo.get('categoria_id')).toBe('5')
    expect(cuerpo.get('lat')).toBe('-36.827')
    expect(cuerpo.get('lon')).toBe('-73.0503')
    const foto = cuerpo.get('foto') as File
    expect(foto.name).toBe('foto.webp')
    expect(foto.type).toBe('image/webp')
  })

  it('una foto JPEG viaja como foto.jpg', async () => {
    fetchFalso.mockResolvedValue(respuesta(201, {}))
    await publicarOferta({
      ...solicitud,
      foto: { ...solicitud.foto, archivo: new Blob(['x'], { type: 'image/jpeg' }), tipo: 'image/jpeg' },
    })
    const cuerpo = fetchFalso.mock.calls[0][1]?.body as FormData
    expect((cuerpo.get('foto') as File).name).toBe('foto.jpg')
  })

  it('un error de la API entrega su mensaje tal cual', async () => {
    const detalle =
      'La ubicación está fuera del área de servicio (Gran Concepción). Mueve el pin al local.'
    fetchFalso.mockResolvedValue(respuesta(422, { detail: detalle }))

    await expect(publicarOferta(solicitud)).rejects.toMatchObject({ codigo: 422, message: detalle })
  })

  it('un 403 de cuenta suspendida no cierra la sesión', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(403, { detail: 'Tu cuenta está suspendida y no puede realizar esta acción.' }),
    )

    await expect(publicarOferta(solicitud)).rejects.toMatchObject({ codigo: 403 })
    expect(aviso).not.toHaveBeenCalled()
  })

  it('un 401 cierra la sesión local', async () => {
    fetchFalso.mockResolvedValue(respuesta(401, { detail: 'Inicia sesión para continuar.' }))

    await expect(publicarOferta(solicitud)).rejects.toMatchObject({ codigo: 401 })
    expect(aviso).toHaveBeenCalledOnce()
  })

  it('obtenerCategorias pide el catálogo', async () => {
    fetchFalso.mockResolvedValue(respuesta(200, [{ id: 1, nombre: 'Otros' }]))
    expect(await obtenerCategorias()).toEqual([{ id: 1, nombre: 'Otros' }])
    expect(String(fetchFalso.mock.calls[0][0])).toMatch(/\/ofertas\/categorias$/)
  })
})
