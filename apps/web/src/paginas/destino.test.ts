import { describe, expect, it } from 'vitest'
import { conservarDesde, leerDesde, textoContexto } from './destino'

describe('leerDesde', () => {
  it.each([
    [{ desde: '/publicar' }, '/publicar'],
    [{ desde: '/oferta/abc' }, '/oferta/abc'],
    [{ desde: '/lista' }, '/lista'],
    [{ desde: '/' }, '/'],
  ])('%o → %s', (state, desde) => {
    expect(leerDesde(state)).toBe(desde)
  })

  it.each([
    [null],
    [undefined],
    ['/publicar'],
    [{}],
    [{ desde: 42 }],
    [{ desde: 'https://otro.sitio' }],
    [{ desde: '//otro.sitio/ruta' }],
    [{ desde: '/\\otro.sitio' }],
    [{ desde: '/ingresar' }],
    [{ desde: '/registro' }],
    [{ desde: '/registro?x=1' }],
  ])('%o → null', (state) => {
    expect(leerDesde(state)).toBeNull()
  })
})

describe('conservarDesde', () => {
  it('arma el state solo si hay destino', () => {
    expect(conservarDesde('/publicar')).toEqual({ desde: '/publicar' })
    expect(conservarDesde(null)).toBeUndefined()
  })
})

describe('textoContexto', () => {
  it.each([
    ['/publicar', 'ingresar', 'Ingresa para publicar tu oferta.'],
    ['/publicar', 'registro', 'Crea tu cuenta para publicar tu oferta.'],
    ['/oferta/abc', 'ingresar', 'Ingresa para confirmar o reportar esta oferta.'],
    ['/mis-publicaciones', 'ingresar', 'Ingresa para ver tus publicaciones.'],
    ['/cuenta', 'ingresar', 'Ingresa para ver tu cuenta.'],
    ['/oferta/abc', 'registro', 'Crea tu cuenta para confirmar o reportar esta oferta.'],
    ['/moderacion', 'ingresar', 'Ingresa con tu cuenta de moderación.'],
  ] as const)('desde %s al %s', (desde, modo, texto) => {
    expect(textoContexto(desde, modo)).toBe(texto)
  })

  it.each([
    [null, 'ingresar'],
    ['/', 'ingresar'],
    ['/lista', 'registro'],
    ['/moderacion', 'registro'],
  ] as const)('desde %s al %s no hay mensaje', (desde, modo) => {
    expect(textoContexto(desde, modo)).toBeNull()
  })
})
