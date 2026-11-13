import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { borrarToken, guardarToken, leerToken } from './almacen'

function almacenFalso(): Storage {
  const datos = new Map<string, string>()
  return {
    getItem: (clave) => datos.get(clave) ?? null,
    setItem: (clave, valor) => void datos.set(clave, valor),
    removeItem: (clave) => void datos.delete(clave),
    clear: () => datos.clear(),
    key: () => null,
    get length() {
      return datos.size
    },
  }
}

describe('almacén del token', () => {
  beforeEach(() => {
    vi.stubGlobal('localStorage', almacenFalso())
  })

  afterEach(() => {
    borrarToken()
    vi.unstubAllGlobals()
  })

  it('sin sesión no hay token', () => {
    expect(leerToken()).toBeNull()
  })

  it('guarda y lee el token', () => {
    guardarToken('abc')
    expect(leerToken()).toBe('abc')
    expect(localStorage.getItem('radarofertas.sesion')).toBe('abc')
  })

  it('al borrar, el token ya no está en el navegador', () => {
    guardarToken('abc')
    borrarToken()
    expect(leerToken()).toBeNull()
    expect(localStorage.getItem('radarofertas.sesion')).toBeNull()
  })

  it('funciona en memoria si el almacenamiento falla', () => {
    vi.stubGlobal('localStorage', {
      getItem: () => {
        throw new Error('bloqueado')
      },
      setItem: () => {
        throw new Error('bloqueado')
      },
      removeItem: () => {
        throw new Error('bloqueado')
      },
    })
    guardarToken('abc')
    expect(leerToken()).toBe('abc')
    borrarToken()
    expect(leerToken()).toBeNull()
  })
})
