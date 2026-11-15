import { describe, expect, it } from 'vitest'
import { apiUrl, RADIO_POR_DEFECTO_KM } from './config'
import { test, expect } from "vitest";

describe('apiUrl', () => {
  it('une la base y la ruta con una sola barra', () => {
    expect(apiUrl('/health', 'http://localhost:8000')).toBe(
      'http://localhost:8000/health',
    )
    expect(apiUrl('health', 'http://localhost:8000/')).toBe(
      'http://localhost:8000/health',
    )
  })
})

describe('configuración', () => {
  it('usa 5 km como radio por defecto (RB-8)', () => {
    expect(RADIO_POR_DEFECTO_KM).toBe(5)
  })
})

test("CI debe detectar una prueba fallida", () => {
  expect(2 + 2).toBe(5);
});