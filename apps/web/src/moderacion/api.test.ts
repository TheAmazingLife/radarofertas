import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken } from '../sesion/almacen'
import { avisarAlPerderSesion } from '../sesion/api'
import { aprobarOferta, obtenerCola, rechazarOferta } from './api'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

const ID = '3f2b8c1e-9d4a-4b6e-8f10-2a7c5d9e1b34'

describe('cliente de la cola de aprobación', () => {
  const fetchFalso = vi.fn<typeof fetch>()
  const aviso = vi.fn()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
    avisarAlPerderSesion(aviso)
    guardarToken('token-de-moderador')
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('pide la cola con el token y sin caché', async () => {
    fetchFalso.mockResolvedValue(respuesta(200, []))

    await expect(obtenerCola()).resolves.toEqual([])

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/moderacion\/cola$/)
    expect(opciones?.cache).toBe('no-store')
    expect(new Headers(opciones?.headers).get('Authorization')).toBe(
      'Bearer token-de-moderador',
    )
  })

  it('aprobar hace un POST a la ruta de la oferta', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(200, { id: ID, estado: 'aprobada', revisado_at: '2026-11-16T12:00:00Z' }),
    )

    const revision = await aprobarOferta(ID)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(new RegExp(`/moderacion/ofertas/${ID}/aprobar$`))
    expect(opciones?.method).toBe('POST')
    expect(revision.estado).toBe('aprobada')
  })

  it('rechazar hace un POST a la ruta de la oferta', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(200, { id: ID, estado: 'rechazada', revisado_at: '2026-11-16T12:00:00Z' }),
    )

    await rechazarOferta(ID)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(new RegExp(`/moderacion/ofertas/${ID}/rechazar$`))
    expect(opciones?.method).toBe('POST')
  })

  it('un 409 entrega el mensaje de la API', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(409, { detail: 'Otro moderador ya revisó esta oferta.' }),
    )

    await expect(aprobarOferta(ID)).rejects.toMatchObject({
      codigo: 409,
      message: 'Otro moderador ya revisó esta oferta.',
    })
    expect(aviso).not.toHaveBeenCalled()
  })

  it('un 403 no cierra la sesión', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(403, { detail: 'Esta acción está reservada a los moderadores.' }),
    )

    await expect(obtenerCola()).rejects.toMatchObject({ codigo: 403 })
    expect(aviso).not.toHaveBeenCalled()
  })

  it('un 401 cierra la sesión local', async () => {
    fetchFalso.mockResolvedValue(respuesta(401, { detail: 'Inicia sesión para continuar.' }))

    await expect(obtenerCola()).rejects.toMatchObject({ codigo: 401 })
    expect(aviso).toHaveBeenCalledOnce()
  })
})
