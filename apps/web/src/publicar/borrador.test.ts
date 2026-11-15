import { afterEach, describe, expect, it } from 'vitest'
import type { ResultadoCaptura } from '../captura'
import { descartarBorrador, guardarBorrador, leerBorrador, nuevoId } from './borrador'

const UUID_V4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/

const captura: ResultadoCaptura = {
  foto: { archivo: new Blob(['x'], { type: 'image/jpeg' }), tipo: 'image/jpeg', ancho: 1, alto: 1 },
  ubicacion: { lat: -36.827, lon: -73.0503 },
}

describe('borrador', () => {
  afterEach(() => descartarBorrador())

  it('sin borrador previo entrega uno vacío con id', () => {
    const borrador = leerBorrador('cuenta-a')
    expect(borrador).toMatchObject({
      cuentaId: 'cuenta-a',
      captura: null,
      descripcion: '',
      categoriaId: null,
    })
    expect(borrador.id).toMatch(UUID_V4)
  })

  it('sobrevive mientras la aplicación siga abierta (paso por /ingresar)', () => {
    const borrador = { ...leerBorrador('cuenta-a'), captura, descripcion: 'Pan $990' }
    guardarBorrador(borrador)

    expect(leerBorrador('cuenta-a')).toEqual(borrador)
  })

  it('el id se conserva entre intentos', () => {
    const { id } = leerBorrador('cuenta-a')
    guardarBorrador({ ...leerBorrador('cuenta-a'), descripcion: 'otra' })
    expect(leerBorrador('cuenta-a').id).toBe(id)
  })

  it('si ingresa otra cuenta, el borrador anterior se descarta', () => {
    guardarBorrador({ ...leerBorrador('cuenta-a'), captura })

    const deOtra = leerBorrador('cuenta-b')

    expect(deOtra.captura).toBeNull()
    expect(deOtra.cuentaId).toBe('cuenta-b')
  })

  it('al descartarlo, el siguiente tiene otro id', () => {
    const { id } = leerBorrador('cuenta-a')
    descartarBorrador()
    expect(leerBorrador('cuenta-a').id).not.toBe(id)
  })
})

describe('nuevoId', () => {
  it('usa randomUUID si existe', () => {
    expect(nuevoId()).toMatch(UUID_V4)
  })

  it('sin randomUUID (HTTP en la red local) arma un UUID v4 con getRandomValues', () => {
    const sinRandomUuid = { getRandomValues: crypto.getRandomValues.bind(crypto) }
    const ids = new Set(Array.from({ length: 50 }, () => nuevoId(sinRandomUuid)))
    expect(ids.size).toBe(50)
    for (const id of ids) {
      expect(id).toMatch(UUID_V4)
    }
  })
})
