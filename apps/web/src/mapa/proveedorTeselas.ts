// Proveedores del mapa base y cambio al alternativo (RF-4 EX-2, FR-010, R-6).
// Decisión en specs/005-mapa-lista/research.md (D9).

export interface ProveedorTeselas {
  nombre: 'osm' | 'carto'
  url: string
  /** Atribución que exige la licencia (FR-014, PRD §11). */
  atribucion: string
}

const ATRIBUCION_OSM =
  '&copy; colaboradores de <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'

export const OSM: ProveedorTeselas = {
  nombre: 'osm',
  url: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
  atribucion: ATRIBUCION_OSM,
}

// Condiciones de uso gratuito para el piloto: por confirmar (research D9).
export const CARTO: ProveedorTeselas = {
  nombre: 'carto',
  url: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
  atribucion: `${ATRIBUCION_OSM} &copy; <a href="https://carto.com/attributions">CARTO</a>`,
}

/** Errores seguidos de teselas que hacen cambiar al proveedor alternativo. */
export const ERRORES_PARA_CAMBIAR = 3

export interface EstadoTeselas {
  proveedor: ProveedorTeselas
  erroresSeguidos: number
}

export const ESTADO_INICIAL: EstadoTeselas = { proveedor: OSM, erroresSeguidos: 0 }

export type EventoTesela = 'error' | 'carga'

/**
 * Una tesela que carga reinicia la cuenta; tres errores seguidos con OSM
 * cambian a CARTO. Con CARTO no se vuelve atrás: evita alternar sin fin.
 */
export function siguienteEstado(estado: EstadoTeselas, evento: EventoTesela): EstadoTeselas {
  if (evento === 'carga') {
    return estado.erroresSeguidos === 0 ? estado : { ...estado, erroresSeguidos: 0 }
  }
  const erroresSeguidos = estado.erroresSeguidos + 1
  if (estado.proveedor.nombre === 'osm' && erroresSeguidos >= ERRORES_PARA_CAMBIAR) {
    return { proveedor: CARTO, erroresSeguidos: 0 }
  }
  return { ...estado, erroresSeguidos }
}
