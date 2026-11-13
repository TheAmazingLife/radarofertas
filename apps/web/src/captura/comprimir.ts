// Ciclo de compresión (research.md D2). El codificador se inyecta para poder
// probar el ciclo sin canvas.

/** Peso máximo de la foto que sale del teléfono (RF-1, RNF-R-2). */
export const PESO_MAXIMO = 500 * 1024

// Valores de partida, no medidos. Por confirmar con la medición en teléfonos
// reales (tasks.md T025; pendiente de la PoC, E2 L7). Las calidades van en
// décimas para no arrastrar errores de punto flotante.
export const CALIDAD_INICIAL_DECIMAS = 8
export const CALIDAD_PISO_DECIMAS = 5
/** Al llegar al piso de calidad, el tamaño se reduce en 15 % por intento. */
export const FACTOR_REDUCCION = 0.85
export const REDUCCIONES_MAXIMAS = 4

export type Codificador = (ancho: number, alto: number, calidad: number) => Promise<Blob>

export interface Comprimida {
  archivo: Blob
  ancho: number
  alto: number
  calidad: number
}

export class FotoDemasiadoPesada extends Error {
  constructor() {
    super('No se logró bajar la foto de 500 KB')
    this.name = 'FotoDemasiadoPesada'
  }
}

/**
 * Codifica bajando la calidad y, si no basta, el tamaño, hasta que el
 * resultado pese PESO_MAXIMO o menos. Nunca devuelve una foto sobre el límite.
 */
export async function comprimir(
  codificar: Codificador,
  ancho: number,
  alto: number,
): Promise<Comprimida> {
  let anchoActual = ancho
  let altoActual = alto

  for (let reduccion = 0; reduccion <= REDUCCIONES_MAXIMAS; reduccion++) {
    for (let d = CALIDAD_INICIAL_DECIMAS; d >= CALIDAD_PISO_DECIMAS; d--) {
      const calidad = d / 10
      const archivo = await codificar(anchoActual, altoActual, calidad)
      if (archivo.size <= PESO_MAXIMO) {
        return { archivo, ancho: anchoActual, alto: altoActual, calidad }
      }
    }
    anchoActual = Math.max(1, Math.round(anchoActual * FACTOR_REDUCCION))
    altoActual = Math.max(1, Math.round(altoActual * FACTOR_REDUCCION))
  }

  throw new FotoDemasiadoPesada()
}
