import { describe, expect, it } from 'vitest'
import {
  formatearDistancia,
  formatearTiempoRestante,
  formatearTiempoTranscurrido,
} from './formato'

describe('formatearDistancia', () => {
  it.each([
    [0, '0 m'],
    [299.6, '300 m'],
    [999.4, '999 m'],
    [999.6, '1,0 km'],
    [1176.6, '1,2 km'],
    [4845.7, '4,8 km'],
    [10_000, '10,0 km'],
  ])('%s m se muestra como "%s"', (metros, texto) => {
    expect(formatearDistancia(metros)).toBe(texto)
  })
})

describe('formatearTiempoRestante', () => {
  const ahora = new Date('2026-11-15T12:00:00Z')

  it.each([
    ['2026-11-16T09:30:00Z', 'Quedan 21 h'],
    ['2026-11-15T13:00:00Z', 'Quedan 1 h'],
    ['2026-11-15T12:59:30Z', 'Quedan 1 h'],
    ['2026-11-15T12:59:00Z', 'Quedan 59 min'],
    ['2026-11-15T12:35:00Z', 'Quedan 35 min'],
    ['2026-11-15T12:00:20Z', 'Quedan 1 min'],
    ['2026-11-15T12:00:00Z', 'Vencida'],
    ['2026-11-15T11:00:00Z', 'Vencida'],
    ['no es una fecha', 'Vencida'],
  ])('vence %s → "%s"', (expiresAt, texto) => {
    expect(formatearTiempoRestante(expiresAt, ahora)).toBe(texto)
  })
})

describe('formatearTiempoTranscurrido', () => {
  const ahora = new Date('2026-11-15T12:00:00Z')

  it.each([
    ['2026-11-15T11:59:30Z', 'hace un momento'],
    ['2026-11-15T11:59:00Z', 'hace 1 min'],
    ['2026-11-15T11:25:00Z', 'hace 35 min'],
    ['2026-11-15T11:01:00Z', 'hace 59 min'],
    ['2026-11-15T11:00:00Z', 'hace 1 h'],
    ['2026-11-15T09:00:00Z', 'hace 3 h'],
    ['2026-11-14T15:00:00Z', 'hace 21 h'],
    ['2026-11-15T12:00:20Z', 'hace un momento'],
    ['no es una fecha', 'hace un momento'],
  ])('se publicó %s → "%s"', (createdAt, texto) => {
    expect(formatearTiempoTranscurrido(createdAt, ahora)).toBe(texto)
  })
})
