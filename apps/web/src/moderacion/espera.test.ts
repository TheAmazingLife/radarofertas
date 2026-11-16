import { describe, expect, it } from 'vitest'
import { formatearEspera } from './espera'

describe('formatearEspera', () => {
  it('bajo un minuto', () => {
    expect(formatearEspera(0)).toBe('Hace menos de 1 min')
    expect(formatearEspera(59)).toBe('Hace menos de 1 min')
  })

  it('en minutos bajo una hora', () => {
    expect(formatearEspera(60)).toBe('Hace 1 min')
    expect(formatearEspera(12 * 60 + 30)).toBe('Hace 12 min')
    expect(formatearEspera(59 * 60 + 59)).toBe('Hace 59 min')
  })

  it('desde una hora, con horas y minutos', () => {
    expect(formatearEspera(3600)).toBe('Hace 1 h')
    expect(formatearEspera(2 * 3600 + 5 * 60)).toBe('Hace 2 h 5 min')
  })

  it('un valor negativo no se muestra como espera negativa', () => {
    expect(formatearEspera(-30)).toBe('Hace menos de 1 min')
  })
})
