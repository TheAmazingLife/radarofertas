import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken, leerToken } from '../sesion/almacen'
import { avisarAlPerderSesion } from '../sesion/api'
import { eliminarCuenta } from './api'

function respuesta(codigo: number, cuerpo?: unknown): Response {
  if (cuerpo === undefined) {
    return new Response(null, { status: codigo })
  }
  return new Response(JSON.stringify(cuerpo), {
    status: codigo,
    headers: { 'Content-Type': 'application/json' },
  })
}

describe('eliminarCuenta', () => {
  const fetchFalso = vi.fn<typeof fetch>()
  const aviso = vi.fn()

  beforeEach(() => {
    vi.stubGlobal('fetch', fetchFalso)
    avisarAlPerderSesion(aviso)
    guardarToken('token-de-prueba')
  })

  afterEach(() => {
    borrarToken()
    avisarAlPerderSesion(() => {})
    vi.unstubAllGlobals()
    vi.resetAllMocks()
  })

  it('envía DELETE /auth/cuenta con la contraseña en el cuerpo y la sesión', async () => {
    fetchFalso.mockResolvedValue(respuesta(204))

    await expect(eliminarCuenta('mi-clave-larga')).resolves.toBeUndefined()

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/auth\/cuenta$/)
    expect(opciones?.method).toBe('DELETE')
    expect(JSON.parse(String(opciones?.body))).toEqual({ password: 'mi-clave-larga' })
    expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
    // La contraseña nunca va en la URL.
    expect(String(url)).not.toContain('mi-clave-larga')
  })

  it('una contraseña errada (403) entrega el mensaje y no cierra la sesión', async () => {
    fetchFalso.mockResolvedValue(respuesta(403, { detail: 'La contraseña no es correcta.' }))

    await expect(eliminarCuenta('otra')).rejects.toMatchObject({
      codigo: 403,
      message: 'La contraseña no es correcta.',
    })
    expect(leerToken()).toBe('token-de-prueba')
    expect(aviso).not.toHaveBeenCalled()
  })

  it('una sesión no válida (401) cierra la sesión local', async () => {
    fetchFalso.mockResolvedValue(respuesta(401, { detail: 'Inicia sesión para continuar.' }))

    await expect(eliminarCuenta('mi-clave-larga')).rejects.toMatchObject({ codigo: 401 })
    expect(leerToken()).toBeNull()
    expect(aviso).toHaveBeenCalledOnce()
  })

  it('sin token no llama a la API', async () => {
    borrarToken()

    await expect(eliminarCuenta('mi-clave-larga')).rejects.toMatchObject({ codigo: 401 })
    expect(fetchFalso).not.toHaveBeenCalled()
  })

  it('un 503 entrega el texto de la API', async () => {
    fetchFalso.mockResolvedValue(
      respuesta(503, { detail: 'No podemos eliminar tu cuenta en este momento. Inténtalo más tarde.' }),
    )

    await expect(eliminarCuenta('mi-clave-larga')).rejects.toMatchObject({
      codigo: 503,
      message: 'No podemos eliminar tu cuenta en este momento. Inténtalo más tarde.',
    })
  })
})
