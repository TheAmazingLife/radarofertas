import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken, leerToken } from './almacen'
import {
  avisarAlPerderSesion,
  ErrorApi,
  iniciarSesion,
  pedirConSesion,
  registrar,
} from './api'

function respuesta(codigo: number, cuerpo: unknown): Response {
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

describe('cliente de la API de sesión', () => {
  const fetchFalso = vi.fn<typeof fetch>()
  const aviso = vi.fn()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
    avisarAlPerderSesion(aviso)
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('registrar envía los tres datos del contrato', async () => {
    fetchFalso.mockResolvedValue(respuesta(201, { token: 't', expira_en: '', cuenta: {} }))

    await registrar('a@example.com', 'una-clave-larga', true)

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/auth\/registro$/)
    expect(JSON.parse(String(opciones?.body))).toEqual({
      email: 'a@example.com',
      password: 'una-clave-larga',
      acepta_terminos: true,
    })
  })

  it('un 409 entrega el mensaje de la API', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(409, { detail: 'Ya existe una cuenta con ese correo. Inicia sesión.' }),
    )

    await expect(registrar('a@example.com', 'una-clave-larga', true)).rejects.toMatchObject({
      codigo: 409,
      message: 'Ya existe una cuenta con ese correo. Inicia sesión.',
    })
  })

  it('un 422 entrega un mensaje legible, no la lista técnica', async () => {
    fetchFalso.mockResolvedValue(respuesta(422, { detail: [{ loc: ['body', 'email'] }] }))

    await expect(iniciarSesion('x', 'y')).rejects.toMatchObject({
      codigo: 422,
      message: 'Revisa los datos ingresados.',
    })
  })

  it('sin conexión entrega un error con código 0', async () => {
    fetchFalso.mockRejectedValue(new TypeError('Failed to fetch'))

    await expect(iniciarSesion('a@example.com', 'clave')).rejects.toBeInstanceOf(ErrorApi)
    await expect(iniciarSesion('a@example.com', 'clave')).rejects.toMatchObject({ codigo: 0 })
  })

  it('las solicitudes protegidas llevan el token', async () => {
    guardarToken('mi-token')
    fetchFalso.mockResolvedValue(respuesta(200, { ok: true }))

    await pedirConSesion('/auth/yo')

    const cabeceras = new Headers(fetchFalso.mock.calls[0][1]?.headers)
    expect(cabeceras.get('Authorization')).toBe('Bearer mi-token')
  })

  it('ante un 401 borra el token y avisa', async () => {
    guardarToken('token-vencido')
    fetchFalso.mockResolvedValue(respuesta(401, { detail: 'Inicia sesión para continuar.' }))

    await expect(pedirConSesion('/auth/yo')).rejects.toMatchObject({ codigo: 401 })

    expect(leerToken()).toBeNull()
    expect(aviso).toHaveBeenCalledOnce()
  })

  it('sin token no llama a la API', async () => {
    await expect(pedirConSesion('/auth/yo')).rejects.toMatchObject({ codigo: 401 })

    expect(fetchFalso).not.toHaveBeenCalled()
    expect(aviso).toHaveBeenCalledOnce()
  })

  it('un 403 no cierra la sesión', async () => {
    guardarToken('mi-token')
    fetchFalso.mockResolvedValue(respuesta(403, { detail: 'Tu cuenta está suspendida.' }))

    await expect(pedirConSesion('/ofertas')).rejects.toMatchObject({ codigo: 403 })

    expect(leerToken()).toBe('mi-token')
    expect(aviso).not.toHaveBeenCalled()
  })
})
