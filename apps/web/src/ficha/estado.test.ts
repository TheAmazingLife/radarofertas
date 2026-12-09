import { describe, expect, it } from 'vitest'
import { haVencido } from './estado'

describe('haVencido', () => {
  const ahora = new Date('2026-12-07T12:00:00Z')

  it.each([
    ['2026-12-07T12:00:01Z', false],
    ['2026-12-08T12:00:00Z', false],
    ['2026-12-07T12:00:00Z', true],
    ['2026-12-07T11:59:59Z', true],
    ['no es una fecha', true],
  ])('vence %s → %s', (expiresAt, vencida) => {
    expect(haVencido(expiresAt, ahora)).toBe(vencida)
  })
})
