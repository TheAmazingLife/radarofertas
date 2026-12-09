import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken, leerToken } from '../sesion/almacen'
import { ErrorApi } from '../sesion/api'
import { ContrasenaIncorrecta, eliminarCuenta, esSesionInvalida } from './baja'

describe('eliminarCuenta', () => {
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

  it('envía DELETE /auth/cuenta con el token y la contraseña', async () => {
    fetchFalso.mockResolvedValue(new Response(null, { status: 204 }))

    await eliminarCuenta('una-clave-larga')

    const [url, opciones] = fetchFalso.mock.calls[0]
    expect(String(url)).toMatch(/\/auth\/cuenta$/)
    expect(opciones?.method).toBe('DELETE')
    expect(new Headers(opciones?.headers).get('Authorization')).toBe('Bearer token-de-prueba')
    expect(JSON.parse(String(opciones?.body))).toEqual({ password: 'una-clave-larga' })
  })

  it('con contraseña incorrecta avisa sin borrar la sesión local', async () => {
    fetchFalso.mockResolvedValue(
      new Response(JSON.stringify({ detail: 'La contraseña no es correcta.' }), { status: 401 }),
    )

    await expect(eliminarCuenta('otra')).rejects.toBeInstanceOf(ContrasenaIncorrecta)
    expect(leerToken()).toBe('token-de-prueba')
  })

  it('el 401 de sesión inválida no se confunde con la contraseña', async () => {
    fetchFalso.mockResolvedValue(
      new Response(JSON.stringify({ detail: 'Inicia sesión para continuar.' }), { status: 401 }),
    )

    const error = await eliminarCuenta('x').catch((e: unknown) => e)
    expect(error).toBeInstanceOf(ErrorApi)
    expect(error).not.toBeInstanceOf(ContrasenaIncorrecta)
    expect((error as ErrorApi).codigo).toBe(401)
  })

  it('usa el detalle de la API en otros errores', async () => {
    fetchFalso.mockResolvedValue(
      new Response(JSON.stringify({ detail: 'Algo pasó.' }), { status: 500 }),
    )

    await expect(eliminarCuenta('x')).rejects.toThrow('Algo pasó.')
  })

  it('sin conexión responde con código 0', async () => {
    fetchFalso.mockRejectedValue(new TypeError('falla de red'))

    const error = await eliminarCuenta('x').catch((e: unknown) => e)
    expect(error).toBeInstanceOf(ErrorApi)
    expect((error as ErrorApi).codigo).toBe(0)
  })

  it('sin token no llama a la API', async () => {
    borrarToken()

    await expect(eliminarCuenta('x')).rejects.toMatchObject({ codigo: 401 })
    expect(fetchFalso).not.toHaveBeenCalled()
  })
})

describe('esSesionInvalida', () => {
  it('cierra la sesión solo ante el 401 que no es por contraseña', () => {
    expect(esSesionInvalida(new ErrorApi(401, 'Inicia sesión para continuar.'))).toBe(true)
    expect(esSesionInvalida(new ContrasenaIncorrecta())).toBe(false)
  })

  it('los demás errores no cierran la sesión', () => {
    expect(esSesionInvalida(new ErrorApi(503, 'No podemos eliminar tu cuenta.'))).toBe(false)
    expect(esSesionInvalida(new ErrorApi(0, 'Sin conexión.'))).toBe(false)
    expect(esSesionInvalida(new Error('otro'))).toBe(false)
  })
})
