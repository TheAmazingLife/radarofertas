export interface Coordenadas {
  lat: number
  lon: number
}

// Centro predefinido cuando no hay GPS: Plaza de la Independencia de Concepción
// (PRD RF-2 EX-1, RF-4, RF-5 FA-1). Coordenadas aproximadas; verificarlas al
// implementar RF-2.
export const CENTRO_PREDEFINIDO: Coordenadas = { lat: -36.827, lon: -73.0503 }

export const ZOOM_INICIAL = 15

// Radio por defecto de las consultas, en km (RB-8).
export const RADIO_POR_DEFECTO_KM = 5

const API_BASE: string =
  (import.meta.env?.VITE_API_URL as string | undefined) ?? 'http://localhost:8000'

/** Arma la URL de un recurso de la API a partir de su ruta. */
export function apiUrl(ruta: string, base: string = API_BASE): string {
  return `${base.replace(/\/+$/, '')}/${ruta.replace(/^\/+/, '')}`
}
