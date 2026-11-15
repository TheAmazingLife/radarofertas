import { describe, expect, it } from 'vitest'
import { CENTRO_PREDEFINIDO } from '../lib/config'
import { hayErrores, largoDescripcion, MENSAJES, validarOferta } from './validar'

const validos = {
  descripcion: 'Protector solar 2x1',
  categoriaId: 5,
  ubicacion: CENTRO_PREDEFINIDO,
}

describe('validarOferta', () => {
  it('datos completos no tienen errores', () => {
    expect(validarOferta(validos)).toEqual({})
    expect(hayErrores(validarOferta(validos))).toBe(false)
  })

  it('descripción vacía o solo con espacios', () => {
    expect(validarOferta({ ...validos, descripcion: '' }).descripcion).toBe(
      MENSAJES.descripcionVacia,
    )
    expect(validarOferta({ ...validos, descripcion: '   ' }).descripcion).toBe(
      MENSAJES.descripcionVacia,
    )
  })

  it('140 caracteres se aceptan y 141 no', () => {
    expect(validarOferta({ ...validos, descripcion: 'x'.repeat(140) })).toEqual({})
    expect(validarOferta({ ...validos, descripcion: 'x'.repeat(141) }).descripcion).toBe(
      MENSAJES.descripcionLarga,
    )
  })

  it('sin categoría', () => {
    expect(validarOferta({ ...validos, categoriaId: null }).categoria).toBe(MENSAJES.sinCategoria)
  })

  it('pin fuera del área', () => {
    expect(
      validarOferta({ ...validos, ubicacion: { lat: -36.6066, lon: -72.1034 } }).ubicacion,
    ).toBe(MENSAJES.fueraDelArea)
  })

  it('informa todos los campos con error a la vez', () => {
    const errores = validarOferta({
      descripcion: '',
      categoriaId: null,
      ubicacion: { lat: 0, lon: 0 },
    })
    expect(Object.keys(errores).sort()).toEqual(['categoria', 'descripcion', 'ubicacion'])
  })
})

describe('largoDescripcion', () => {
  it('no cuenta los espacios alrededor', () => {
    expect(largoDescripcion('  Pan $990  ')).toBe(8)
  })

  it('cuenta un emoji como un carácter, igual que la API', () => {
    expect('🔥'.length).toBe(2)
    expect(largoDescripcion('🔥'.repeat(140))).toBe(140)
    expect(validarOferta({ ...validos, descripcion: '🔥'.repeat(140) })).toEqual({})
  })
})
