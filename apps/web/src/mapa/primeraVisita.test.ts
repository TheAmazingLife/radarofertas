import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { CLAVE_AVISO, cerrarAviso, debeMostrarAviso, reiniciarAvisoEnMemoria } from './primeraVisita'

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

const bloqueado = {
  getItem: () => {
    throw new Error('bloqueado')
  },
  setItem: () => {
    throw new Error('bloqueado')
  },
}

describe('aviso inicial del mapa', () => {
  beforeEach(() => {
    reiniciarAvisoEnMemoria()
    vi.stubGlobal('localStorage', almacenFalso())
    vi.stubGlobal('sessionStorage', almacenFalso())
  })

  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('se muestra la primera vez', () => {
    expect(debeMostrarAviso()).toBe(true)
  })

  it('cerrado sin la casilla, no vuelve en la sesión pero sí en la próxima visita', () => {
    cerrarAviso(false)
    expect(debeMostrarAviso()).toBe(false)
    expect(sessionStorage.getItem(CLAVE_AVISO)).not.toBeNull()
    expect(localStorage.getItem(CLAVE_AVISO)).toBeNull()

    // Próxima visita: sesión nueva, la página se carga de nuevo.
    reiniciarAvisoEnMemoria()
    vi.stubGlobal('sessionStorage', almacenFalso())
    expect(debeMostrarAviso()).toBe(true)
  })

  it('con «No volver a mostrar», no vuelve nunca', () => {
    cerrarAviso(true)
    reiniciarAvisoEnMemoria()
    vi.stubGlobal('sessionStorage', almacenFalso())
    expect(debeMostrarAviso()).toBe(false)
    expect(localStorage.getItem(CLAVE_AVISO)).not.toBeNull()
  })

  it('sin almacenamiento, se muestra y queda cerrado en memoria', () => {
    vi.stubGlobal('localStorage', bloqueado)
    vi.stubGlobal('sessionStorage', bloqueado)
    expect(debeMostrarAviso()).toBe(true)
    expect(() => cerrarAviso(true)).not.toThrow()
    expect(debeMostrarAviso()).toBe(false)
  })
})
