import { describe, expect, it } from 'vitest'
import { estaPorVencer, proporcionVigente } from './vigencia'

const CREADA = '2026-12-07T12:00:00Z'
const VENCE = '2026-12-08T12:00:00Z'

describe('proporcionVigente', () => {
  it.each([
    ['2026-12-07T12:00:00Z', 1],
    ['2026-12-08T00:00:00Z', 0.5],
    ['2026-12-08T06:00:00Z', 0.25],
    ['2026-12-08T12:00:00Z', 0],
  ])('a las %s queda %s', (ahora, proporcion) => {
    expect(proporcionVigente(CREADA, VENCE, new Date(ahora))).toBeCloseTo(proporcion)
  })

  it('no baja de 0 ni pasa de 1', () => {
    expect(proporcionVigente(CREADA, VENCE, new Date('2026-12-09T00:00:00Z'))).toBe(0)
    expect(proporcionVigente(CREADA, VENCE, new Date('2026-12-07T06:00:00Z'))).toBe(1)
  })

  it('sin fecha de creación legible, usa 24 h', () => {
    expect(proporcionVigente('x', VENCE, new Date('2026-12-08T00:00:00Z'))).toBeCloseTo(0.5)
  })

  it('sin fecha de vencimiento legible, la da por vencida', () => {
    expect(proporcionVigente(CREADA, 'x', new Date(CREADA))).toBe(0)
  })
})

describe('estaPorVencer', () => {
  it.each([
    ['2026-12-08T10:59:00Z', false],
    ['2026-12-08T11:00:01Z', true],
    ['2026-12-08T11:59:00Z', true],
  ])('a las %s → %s', (ahora, porVencer) => {
    expect(estaPorVencer(VENCE, new Date(ahora))).toBe(porVencer)
  })
})
