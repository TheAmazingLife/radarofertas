// Filtros del mapa y de la lista (RF-6, RF-12, RB-8).
//
// El radio viaja a la API (`radio_km`, que solo acepta 1, 3, 5 o 10). La
// categoría y el texto se aplican en el cliente sobre lo que la API devolvió.
//
// Este módulo solo tiene lógica pura: el estado compartido entre el mapa y la
// lista está en `useFiltros.ts`.

import { RADIO_POR_DEFECTO_KM } from '../lib/config'
import type { Categoria, OfertaCercana } from './api'

/** Radios que la persona puede elegir (RB-8, RF-6). */
export const RADIOS_KM = [1, 3, 5, 10] as const
export type RadioKm = (typeof RADIOS_KM)[number]

export interface Filtros {
  radioKm: RadioKm
  /** `null` muestra todas las categorías. Se guarda entera para nombrarla
   *  aunque ninguna oferta cargada sea de ella. */
  categoria: Categoria | null
}

export const FILTROS_INICIALES: Filtros = {
  radioKm: esRadioValido(RADIO_POR_DEFECTO_KM) ? RADIO_POR_DEFECTO_KM : 5,
  categoria: null,
}

export function esRadioValido(valor: unknown): valor is RadioKm {
  return RADIOS_KM.includes(valor as RadioKm)
}

/** El radio siguiente al actual, para sugerir ampliar la búsqueda; `null` en el máximo. */
export function radioSiguiente(radioKm: RadioKm): RadioKm | null {
  const indice = RADIOS_KM.indexOf(radioKm)
  return RADIOS_KM[indice + 1] ?? null
}

const MARCAS_DIACRITICAS = /[̀-ͯ]/g

/** Minúsculas y sin tildes: "Café" y "cafe" se comparan iguales (RF-12). */
export function normalizar(texto: string): string {
  return texto.normalize('NFD').replace(MARCAS_DIACRITICAS, '').toLowerCase().trim()
}

/**
 * Las ofertas de la categoría elegida cuya descripción contiene el texto
 * buscado, sin distinguir mayúsculas ni tildes (RF-6, RF-12). Conserva el
 * orden de entrada: la lista ya viene ordenada por distancia.
 */
export function filtrarOfertas<T extends Pick<OfertaCercana, 'descripcion' | 'categoria'>>(
  ofertas: readonly T[],
  { categoriaId, texto = '' }: { categoriaId: number | null; texto?: string },
): T[] {
  const buscado = normalizar(texto)
  if (categoriaId === null && buscado === '') return [...ofertas]
  return ofertas.filter(
    (oferta) =>
      (categoriaId === null || oferta.categoria.id === categoriaId) &&
      (buscado === '' || normalizar(oferta.descripcion).includes(buscado)),
  )
}

/**
 * Las categorías presentes en las ofertas cargadas, ordenadas por nombre. Si
 * hay una elegida que ya no aparece, se agrega igual para que se pueda quitar.
 */
export function categoriasPresentes(
  ofertas: readonly Pick<OfertaCercana, 'categoria'>[],
  elegida: Categoria | null = null,
): Categoria[] {
  const porId = new Map<number, Categoria>()
  for (const { categoria } of ofertas) porId.set(categoria.id, categoria)
  if (elegida && !porId.has(elegida.id)) porId.set(elegida.id, elegida)
  return [...porId.values()].sort((a, b) => a.nombre.localeCompare(b.nombre, 'es'))
}

function esCategoria(valor: unknown): valor is Categoria {
  if (typeof valor !== 'object' || valor === null) return false
  const { id, nombre, icono_slug } = valor as Record<string, unknown>
  return (
    typeof id === 'number' &&
    Number.isInteger(id) &&
    typeof nombre === 'string' &&
    typeof icono_slug === 'string'
  )
}

/**
 * Lee los filtros guardados. Acepta cualquier cosa y descarta lo que no sea
 * válido: el almacenamiento puede traer datos de otra versión.
 */
export function leerFiltros(crudo: string | null): Filtros {
  if (!crudo) return FILTROS_INICIALES
  try {
    const dato = JSON.parse(crudo) as Partial<Record<keyof Filtros, unknown>>
    return {
      radioKm: esRadioValido(dato.radioKm) ? dato.radioKm : FILTROS_INICIALES.radioKm,
      categoria: esCategoria(dato.categoria) ? dato.categoria : null,
    }
  } catch {
    return FILTROS_INICIALES
  }
}
