/** Lado mayor máximo de la foto procesada, en píxeles (RF-1; PRD §13.3). */
export const LADO_MAYOR_MAXIMO = 1280

export interface Dimensiones {
  ancho: number
  alto: number
}

/**
 * Tamaño de destino de una foto: el lado mayor queda en `ladoMayor` como
 * máximo, se conserva la proporción y nunca se agranda.
 */
export function dimensionesDestino(
  ancho: number,
  alto: number,
  ladoMayor: number = LADO_MAYOR_MAXIMO,
): Dimensiones {
  const mayor = Math.max(ancho, alto)
  const escala = mayor > ladoMayor ? ladoMayor / mayor : 1
  return {
    ancho: Math.max(1, Math.round(ancho * escala)),
    alto: Math.max(1, Math.round(alto * escala)),
  }
}
