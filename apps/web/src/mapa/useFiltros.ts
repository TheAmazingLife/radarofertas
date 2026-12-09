// Estado de los filtros compartido entre el mapa y la lista (RF-6).
//
// Vive en el módulo y se copia en sessionStorage para sobrevivir a una
// recarga de la pestaña. Solo se guardan el radio y la categoría: la posición
// de la persona nunca se persiste (Ley 21.719, constitución II).

import { useSyncExternalStore } from 'react'
import type { Categoria } from './api'
import { leerFiltros, type Filtros, type RadioKm } from './filtros'

const CLAVE = 'radarofertas:filtros'

function leerAlmacenado(): Filtros {
  try {
    return leerFiltros(sessionStorage.getItem(CLAVE))
  } catch {
    // Sin sessionStorage (modo privado estricto o pruebas en Node).
    return leerFiltros(null)
  }
}

let actuales: Filtros = leerAlmacenado()
const suscriptores = new Set<() => void>()

function cambiar(parcial: Partial<Filtros>): void {
  actuales = { ...actuales, ...parcial }
  try {
    sessionStorage.setItem(CLAVE, JSON.stringify(actuales))
  } catch {
    // Si no se puede guardar, el filtro sigue valiendo en esta visita.
  }
  suscriptores.forEach((avisar) => avisar())
}

function suscribir(avisar: () => void): () => void {
  suscriptores.add(avisar)
  return () => suscriptores.delete(avisar)
}

const leer = (): Filtros => actuales

export interface UsoFiltros extends Filtros {
  elegirRadio: (radioKm: RadioKm) => void
  elegirCategoria: (categoria: Categoria | null) => void
}

// Funciones del módulo: son estables y no hace falta memorizarlas.
const elegirRadio = (radioKm: RadioKm): void => cambiar({ radioKm })
const elegirCategoria = (categoria: Categoria | null): void => cambiar({ categoria })

export function useFiltros(): UsoFiltros {
  const filtros = useSyncExternalStore(suscribir, leer, leer)
  return { ...filtros, elegirRadio, elegirCategoria }
}
