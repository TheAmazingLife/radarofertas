import type { MotivoManual } from './estadoUbicacion'

/** Plazo para obtener la posición, en milisegundos (RF-2, FR-007). */
export const PLAZO_MS = 5000

export interface PosicionDispositivo {
  lat: number
  lon: number
  precisionM: number
}

export class ErrorUbicacion extends Error {
  readonly motivo: MotivoManual

  constructor(motivo: MotivoManual) {
    super(motivo)
    this.name = 'ErrorUbicacion'
    this.motivo = motivo
  }
}

/**
 * Pide la posición del dispositivo una vez. Rechaza con `ErrorUbicacion`:
 * `denegado` si no hay permiso y `sin_posicion` si no hay señal, se cumple el
 * plazo o el navegador no tiene geolocalización.
 *
 * La posición se entrega a quien llama y nada más: no se guarda, no se envía
 * ni se registra (FR-011; constitución II).
 */
export function pedirPosicion(): Promise<PosicionDispositivo> {
  return new Promise((resolver, rechazar) => {
    if (typeof navigator === 'undefined' || !navigator.geolocation) {
      rechazar(new ErrorUbicacion('sin_posicion'))
      return
    }
    navigator.geolocation.getCurrentPosition(
      (posicion) =>
        resolver({
          lat: posicion.coords.latitude,
          lon: posicion.coords.longitude,
          precisionM: posicion.coords.accuracy,
        }),
      (error) =>
        rechazar(
          new ErrorUbicacion(error.code === error.PERMISSION_DENIED ? 'denegado' : 'sin_posicion'),
        ),
      { enableHighAccuracy: true, timeout: PLAZO_MS, maximumAge: 0 },
    )
  })
}
