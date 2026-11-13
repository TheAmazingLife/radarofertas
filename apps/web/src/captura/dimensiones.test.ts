import { describe, expect, it } from 'vitest'
import { dimensionesDestino } from './dimensiones'

describe('dimensionesDestino', () => {
  it('reduce una foto horizontal a 1280 de ancho', () => {
    expect(dimensionesDestino(4000, 3000)).toEqual({ ancho: 1280, alto: 960 })
  })

  it('reduce una foto vertical a 1280 de alto', () => {
    expect(dimensionesDestino(3000, 4000)).toEqual({ ancho: 960, alto: 1280 })
  })

  it('deja igual una foto que ya cabe', () => {
    expect(dimensionesDestino(1280, 720)).toEqual({ ancho: 1280, alto: 720 })
  })

  it('no agranda una foto chica', () => {
    expect(dimensionesDestino(800, 600)).toEqual({ ancho: 800, alto: 600 })
  })

  it('redondea a enteros y no baja de 1 px', () => {
    expect(dimensionesDestino(5000, 100)).toEqual({ ancho: 1280, alto: 26 })
    expect(dimensionesDestino(100000, 10)).toEqual({ ancho: 1280, alto: 1 })
  })

  it('conserva la proporción', () => {
    const { ancho, alto } = dimensionesDestino(4032, 3024)
    expect(Number.isInteger(ancho)).toBe(true)
    expect(Number.isInteger(alto)).toBe(true)
    expect(ancho / alto).toBeCloseTo(4032 / 3024, 2)
  })

  it('acepta otro lado mayor', () => {
    expect(dimensionesDestino(2000, 1000, 500)).toEqual({ ancho: 500, alto: 250 })
  })
})
