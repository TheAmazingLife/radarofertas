import { describe, expect, it } from 'vitest'
import type { Categoria } from './api'
import {
  categoriasPresentes,
  FILTROS_INICIALES,
  filtrarOfertas,
  leerFiltros,
  normalizar,
  radioSiguiente,
} from './filtros'

const LACTEOS: Categoria = { id: 2, nombre: 'Carnes y lácteos', icono_slug: 'carnes-lacteos' }
const PANADERIA: Categoria = { id: 4, nombre: 'Panadería', icono_slug: 'panaderia' }
const ABARROTES: Categoria = { id: 1, nombre: 'Abarrotes', icono_slug: 'abarrotes' }

// Ya ordenadas por distancia, como las entrega la lista.
const OFERTAS = [
  { id: 'a', descripcion: 'Leche entera 1 L a $790', categoria: LACTEOS },
  { id: 'b', descripcion: 'Marraqueta recién horneada', categoria: PANADERIA },
  { id: 'c', descripcion: 'LECHE descremada en caja', categoria: LACTEOS },
  { id: 'd', descripcion: 'Café molido 250 g', categoria: ABARROTES },
]

const ids = (lista: readonly { id: string }[]) => lista.map((oferta) => oferta.id)

describe('normalizar', () => {
  it('quita tildes, mayúsculas y espacios de los bordes', () => {
    expect(normalizar('  Café CON Leche ')).toBe('cafe con leche')
    expect(normalizar('Ñandú')).toBe('nandu')
  })
})

describe('filtrarOfertas', () => {
  it('sin filtros devuelve todas, en el mismo orden', () => {
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: null }))).toEqual(['a', 'b', 'c', 'd'])
  })

  it('RF-12: buscando "leche" solo quedan las que la mencionan, en su orden', () => {
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: null, texto: 'leche' }))).toEqual([
      'a',
      'c',
    ])
  })

  it('no distingue mayúsculas ni tildes, en ninguno de los dos lados', () => {
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: null, texto: 'cafe' }))).toEqual(['d'])
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: null, texto: 'RECIÉN' }))).toEqual(['b'])
  })

  it('un texto de solo espacios no filtra', () => {
    expect(filtrarOfertas(OFERTAS, { categoriaId: null, texto: '   ' })).toHaveLength(4)
  })

  it('RF-6: filtra por categoría', () => {
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: PANADERIA.id }))).toEqual(['b'])
  })

  it('RF-12 con RF-6: combina texto y categoría', () => {
    expect(ids(filtrarOfertas(OFERTAS, { categoriaId: LACTEOS.id, texto: 'caja' }))).toEqual([
      'c',
    ])
    expect(filtrarOfertas(OFERTAS, { categoriaId: PANADERIA.id, texto: 'leche' })).toEqual([])
  })

  it('no modifica la lista de entrada', () => {
    const copia = [...OFERTAS]
    filtrarOfertas(OFERTAS, { categoriaId: LACTEOS.id, texto: 'leche' })
    expect(OFERTAS).toEqual(copia)
  })
})

describe('categoriasPresentes', () => {
  it('una vez cada una, por nombre', () => {
    expect(categoriasPresentes(OFERTAS).map((c) => c.nombre)).toEqual([
      'Abarrotes',
      'Carnes y lácteos',
      'Panadería',
    ])
  })

  it('agrega la elegida aunque ninguna oferta cargada sea de ella', () => {
    const farmacia: Categoria = { id: 5, nombre: 'Farmacia', icono_slug: 'farmacia' }
    expect(categoriasPresentes([], farmacia)).toEqual([farmacia])
  })
})

describe('radioSiguiente', () => {
  it.each([
    [1, 3],
    [3, 5],
    [5, 10],
    [10, null],
  ] as const)('después de %i km sigue %s', (radio, siguiente) => {
    expect(radioSiguiente(radio)).toBe(siguiente)
  })
})

describe('leerFiltros', () => {
  it('RB-8: sin nada guardado parte en 5 km y todas las categorías', () => {
    expect(leerFiltros(null)).toEqual({ radioKm: 5, categoria: null })
    expect(FILTROS_INICIALES.radioKm).toBe(5)
  })

  it('recupera un radio y una categoría válidos', () => {
    expect(leerFiltros(JSON.stringify({ radioKm: 10, categoria: PANADERIA }))).toEqual({
      radioKm: 10,
      categoria: PANADERIA,
    })
  })

  it('descarta radios fuera de 1, 3, 5 y 10, categorías mal formadas y JSON roto', () => {
    expect(leerFiltros(JSON.stringify({ radioKm: 7, categoria: { id: 'x' } }))).toEqual(
      FILTROS_INICIALES,
    )
    expect(leerFiltros('{no es json')).toEqual(FILTROS_INICIALES)
  })
})
