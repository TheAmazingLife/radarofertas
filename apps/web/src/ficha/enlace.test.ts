import { describe, expect, it } from 'vitest'
import { enlaceNavegacion } from './enlace'

describe('enlaceNavegacion', () => {
  it.each([
    [-36.827, -73.0503, 'https://www.google.com/maps/dir/?api=1&destination=-36.827,-73.0503'],
    [-36.824, -73.05, 'https://www.google.com/maps/dir/?api=1&destination=-36.824,-73.05'],
    [0, 0, 'https://www.google.com/maps/dir/?api=1&destination=0,0'],
  ])('(%s, %s) → %s', (lat, lon, texto) => {
    expect(enlaceNavegacion(lat, lon)).toBe(texto)
  })
})
