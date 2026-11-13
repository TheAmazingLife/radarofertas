import { describe, expect, it } from 'vitest'
import { estadoInicial, pinDe, precisionDe, puedeConfirmar, reducir } from './estadoUbicacion'
import type { EstadoUbicacion } from './estadoUbicacion'

const GPS = { lat: -36.83, lon: -73.05 }
const LOCAL = { lat: -36.8312, lon: -73.0498 }

const conPosicion = (precisionM: number) =>
  reducir(estadoInicial(), { tipo: 'posicion', ...GPS, precisionM })

describe('estado del paso de ubicación', () => {
  it('parte detectando, sin pin y sin poder confirmar', () => {
    const estado = estadoInicial()
    expect(estado).toEqual({ fase: 'detectando' })
    expect(pinDe(estado)).toBeNull()
    expect(puedeConfirmar(estado)).toBe(false)
  })

  it('con 50 m o mejor la posición es precisa', () => {
    const estado = conPosicion(50)
    expect(estado.fase).toBe('precisa')
    expect(pinDe(estado)).toEqual(GPS)
    expect(precisionDe(estado)).toBe(50)
    expect(puedeConfirmar(estado)).toBe(true)
  })

  it('peor que 50 m es imprecisa, y se puede confirmar sin mover el pin', () => {
    const estado = conPosicion(50.1)
    expect(estado.fase).toBe('imprecisa')
    expect(pinDe(estado)).toEqual(GPS)
    expect(puedeConfirmar(estado)).toBe(true)
  })

  it.each(['denegado', 'sin_posicion'] as const)(
    'con el fallo "%s" exige el pin manual',
    (motivo) => {
      const estado = reducir(estadoInicial(), { tipo: 'fallo', motivo })
      expect(estado).toEqual({ fase: 'manual', motivo })
      expect(puedeConfirmar(estado)).toBe(false)

      const conPin = reducir(estado, { tipo: 'pin_movido', pin: LOCAL })
      expect(conPin).toEqual({ fase: 'ajustada', pin: LOCAL })
      expect(puedeConfirmar(conPin)).toBe(true)
    },
  )

  it('al mover el pin, lo confirmado es el pin y no el GPS', () => {
    for (const precision of [10, 200]) {
      const estado = reducir(conPosicion(precision), { tipo: 'pin_movido', pin: LOCAL })
      expect(estado.fase).toBe('ajustada')
      expect(pinDe(estado)).toEqual(LOCAL)
      expect(precisionDe(estado)).toBeNull()
    }
  })

  it('reintentar vuelve a detectar desde cualquier estado', () => {
    const estados: EstadoUbicacion[] = [
      conPosicion(10),
      reducir(estadoInicial(), { tipo: 'fallo', motivo: 'sin_posicion' }),
      estadoInicial(LOCAL),
    ]
    for (const estado of estados) {
      expect(reducir(estado, { tipo: 'reintentar' })).toEqual({ fase: 'detectando' })
    }
  })

  it('con una ubicación inicial parte con el pin ahí', () => {
    const estado = estadoInicial(LOCAL)
    expect(estado).toEqual({ fase: 'ajustada', pin: LOCAL })
    expect(puedeConfirmar(estado)).toBe(true)
  })

  it('una respuesta tardía del GPS no mueve un pin puesto a mano', () => {
    const manual = reducir(estadoInicial(), { tipo: 'pin_movido', pin: LOCAL })
    expect(reducir(manual, { tipo: 'posicion', ...GPS, precisionM: 5 })).toBe(manual)
    expect(reducir(manual, { tipo: 'fallo', motivo: 'sin_posicion' })).toBe(manual)
  })
})
