import type { Coordenadas } from '../lib/config'

// Estados y transiciones del paso de ubicación (data-model.md). Función pura:
// la posición del dispositivo vive solo aquí, en memoria (FR-011).

/** Con una precisión peor que esta se pide revisar el pin (RF-2, FR-008). */
export const PRECISION_MINIMA_M = 50

export type MotivoManual = 'denegado' | 'sin_posicion'

export type EstadoUbicacion =
  | { fase: 'detectando' }
  | { fase: 'precisa' | 'imprecisa'; pin: Coordenadas; precisionM: number }
  | { fase: 'manual'; motivo: MotivoManual }
  | { fase: 'ajustada'; pin: Coordenadas }

export type AccionUbicacion =
  | { tipo: 'posicion'; lat: number; lon: number; precisionM: number }
  | { tipo: 'fallo'; motivo: MotivoManual }
  | { tipo: 'pin_movido'; pin: Coordenadas }
  | { tipo: 'reintentar' }

/** Con una ubicación previa no se pide el GPS: el pin parte ahí. */
export function estadoInicial(inicial?: Coordenadas): EstadoUbicacion {
  return inicial ? { fase: 'ajustada', pin: inicial } : { fase: 'detectando' }
}

export function reducir(estado: EstadoUbicacion, accion: AccionUbicacion): EstadoUbicacion {
  switch (accion.tipo) {
    case 'posicion':
      // Si la persona ya puso el pin a mano, una respuesta tardía no lo mueve.
      if (estado.fase !== 'detectando') return estado
      return {
        fase: accion.precisionM <= PRECISION_MINIMA_M ? 'precisa' : 'imprecisa',
        pin: { lat: accion.lat, lon: accion.lon },
        precisionM: accion.precisionM,
      }
    case 'fallo':
      if (estado.fase !== 'detectando') return estado
      return { fase: 'manual', motivo: accion.motivo }
    case 'pin_movido':
      return { fase: 'ajustada', pin: accion.pin }
    case 'reintentar':
      return { fase: 'detectando' }
  }
}

/** El pin que se confirmaría, o `null` si todavía no hay. */
export function pinDe(estado: EstadoUbicacion): Coordenadas | null {
  return 'pin' in estado ? estado.pin : null
}

export function puedeConfirmar(estado: EstadoUbicacion): boolean {
  return pinDe(estado) !== null
}

/** Radio de precisión por mostrar; solo existe mientras el pin es el del GPS. */
export function precisionDe(estado: EstadoUbicacion): number | null {
  return 'precisionM' in estado ? estado.precisionM : null
}
