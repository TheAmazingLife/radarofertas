import { describe, expect, it } from 'vitest'
import { CENTRO_PREDEFINIDO } from '../lib/config'
import { RADIO_TIERRA_M, distanciaM } from './haversine'

// Casos que se verifican con geometría de la esfera, sin valores externos, y
// la comparación contra la geodésica de PostGIS (FR-007, SC-005, CI-1).

const UN_GRADO_M = (RADIO_TIERRA_M * Math.PI) / 180

// Referencia geodésica: ST_Distance(geography, geography) de PostGIS 3.3.7
// (elipsoide WGS 84), consultada el 15-11-2026 en la base de desarrollo de
// Supabase, desde CENTRO_PREDEFINIDO (-36.827, -73.0503). No es una medición
// del sistema en uso: es el valor contra el que se valida la fórmula.
const REFERENCIAS_POSTGIS = [
  { destino: { lat: -36.8243, lon: -73.0503 }, metros: 299.63081941 },
  { destino: { lat: -36.8314, lon: -73.0383 }, metros: 1176.62540447 },
  { destino: { lat: -36.7922, lon: -73.0175 }, metros: 4845.68719667 },
]

// FR-007: la distancia mostrada difiere 0,5 % o menos de la geodésica.
const TOLERANCIA = 0.005

describe('precisión de distanciaM frente a la geodésica de PostGIS (FR-007)', () => {
  it.each(REFERENCIAS_POSTGIS)('a $metros m difiere 0,5 % o menos', ({ destino, metros }) => {
    const error = Math.abs(distanciaM(CENTRO_PREDEFINIDO, destino) - metros) / metros

    expect(error).toBeLessThanOrEqual(TOLERANCIA)
  })
})

describe('distanciaM', () => {
  it('es cero entre un punto y sí mismo', () => {
    expect(distanciaM(CENTRO_PREDEFINIDO, CENTRO_PREDEFINIDO)).toBe(0)
  })

  it('un grado de meridiano mide R·π/180', () => {
    const norte = { lat: CENTRO_PREDEFINIDO.lat + 1, lon: CENTRO_PREDEFINIDO.lon }

    expect(distanciaM(CENTRO_PREDEFINIDO, norte)).toBeCloseTo(UN_GRADO_M, 6)
  })

  it('un grado sobre el ecuador mide R·π/180', () => {
    expect(distanciaM({ lat: 0, lon: 0 }, { lat: 0, lon: 1 })).toBeCloseTo(UN_GRADO_M, 6)
  })

  it('en otra latitud, un grado de paralelo es más corto que en el ecuador', () => {
    const este = { lat: CENTRO_PREDEFINIDO.lat, lon: CENTRO_PREDEFINIDO.lon + 1 }

    expect(distanciaM(CENTRO_PREDEFINIDO, este)).toBeLessThan(UN_GRADO_M)
  })

  it('es simétrica', () => {
    const otro = { lat: -36.8, lon: -73.03 }

    expect(distanciaM(CENTRO_PREDEFINIDO, otro)).toBe(distanciaM(otro, CENTRO_PREDEFINIDO))
  })

  it('entre polos opuestos mide media circunferencia', () => {
    expect(distanciaM({ lat: 90, lon: 0 }, { lat: -90, lon: 0 })).toBeCloseTo(
      Math.PI * RADIO_TIERRA_M,
      3,
    )
  })
})
