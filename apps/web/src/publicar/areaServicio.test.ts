import { describe, expect, it } from 'vitest'
import { CENTRO_PREDEFINIDO } from '../lib/config'
import { dentroDelArea } from './areaServicio'

describe('área de servicio', () => {
  it('la Plaza de la Independencia está dentro', () => {
    expect(dentroDelArea(CENTRO_PREDEFINIDO)).toBe(true)
  })

  it('los bordes están dentro', () => {
    expect(dentroDelArea({ lat: -37.15, lon: -73.25 })).toBe(true)
    expect(dentroDelArea({ lat: -36.5, lon: -72.85 })).toBe(true)
  })

  it.each([
    ['al norte', -36.4, -73.0],
    ['al sur', -37.2, -73.0],
    ['al oeste, en el mar', -36.8, -73.3],
    ['al este', -36.8, -72.8],
    ['Chillán', -36.6066, -72.1034],
  ])('%s queda fuera', (_, lat, lon) => {
    expect(dentroDelArea({ lat, lon })).toBe(false)
  })

  it('NaN queda fuera', () => {
    expect(dentroDelArea({ lat: Number.NaN, lon: -73 })).toBe(false)
  })
})
