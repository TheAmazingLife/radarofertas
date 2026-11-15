import type { Coordenadas } from '../lib/config'
import { dentroDelArea } from './areaServicio'

// Validación en el cliente de la publicación (historia 2). La API valida lo
// mismo de nuevo (FR-007); los mensajes son los mismos que devuelve.

/** Descripción o precio (RF-3). */
export const LARGO_MAXIMO = 140

export const MENSAJES = {
  descripcionVacia: 'Escribe una descripción o un precio.',
  descripcionLarga: `La descripción puede tener hasta ${LARGO_MAXIMO} caracteres.`,
  sinCategoria: 'Elige una categoría.',
  fueraDelArea:
    'La ubicación está fuera del área de servicio (Gran Concepción). Mueve el pin al local.',
} as const

/**
 * Largo en caracteres, sin los espacios alrededor. Cuenta puntos de código,
 * como la API (`len`) y la base (`char_length`), no unidades UTF-16: un emoji
 * vale 1 (research.md D11).
 */
export function largoDescripcion(texto: string): number {
  return [...texto.trim()].length
}

export interface DatosOferta {
  descripcion: string
  categoriaId: number | null
  ubicacion: Coordenadas
}

export interface ErroresOferta {
  descripcion?: string
  categoria?: string
  ubicacion?: string
}

/** Mensajes por campo. Un objeto vacío significa que se puede enviar. */
export function validarOferta({ descripcion, categoriaId, ubicacion }: DatosOferta): ErroresOferta {
  const errores: ErroresOferta = {}
  const largo = largoDescripcion(descripcion)
  if (largo === 0) {
    errores.descripcion = MENSAJES.descripcionVacia
  } else if (largo > LARGO_MAXIMO) {
    errores.descripcion = MENSAJES.descripcionLarga
  }
  if (categoriaId === null) {
    errores.categoria = MENSAJES.sinCategoria
  }
  if (!dentroDelArea(ubicacion)) {
    errores.ubicacion = MENSAJES.fueraDelArea
  }
  return errores
}

export function hayErrores(errores: ErroresOferta): boolean {
  return Object.keys(errores).length > 0
}
