import { describe, expect, it } from 'vitest'
import { textoPendientes } from './resumen'

describe('textoPendientes', () => {
  it.each([
    [0, 'Ninguna pendiente'],
    [1, '1 pendiente'],
    [4, '4 pendientes'],
  ])('%s → %s', (cantidad, texto) => {
    expect(textoPendientes(cantidad)).toBe(texto)
  })
})
