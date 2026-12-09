// "Compartir" de la ficha. Solo se comparte la dirección de la ficha: ni la
// posición de quien la mira ni datos de la cuenta (Ley 21.719).

export type ResultadoCompartir = 'compartido' | 'copiado' | 'cancelado' | 'fallo'

/** Lo que se usa de `navigator`; se recibe como parámetro para probarlo. */
export interface Capacidades {
  share?: (datos: ShareData) => Promise<void>
  clipboard?: Pick<Clipboard, 'writeText'>
}

/** Dirección pública de la ficha, sin consulta ni fragmento. */
export function enlaceFicha(origen: string, id: string): string {
  return `${origen}/oferta/${encodeURIComponent(id)}`
}

/**
 * Abre el menú de compartir del sistema si existe; si no, o si falla, copia la
 * dirección al portapapeles.
 */
export async function compartirEnlace(
  url: string,
  capacidades: Capacidades = navigator,
): Promise<ResultadoCompartir> {
  if (typeof capacidades.share === 'function') {
    try {
      await capacidades.share({ url })
      return 'compartido'
    } catch (falla) {
      // La persona cerró el menú: no es un error.
      if (falla instanceof DOMException && falla.name === 'AbortError') return 'cancelado'
    }
  }
  if (capacidades.clipboard) {
    try {
      await capacidades.clipboard.writeText(url)
      return 'copiado'
    } catch {
      // Sin permiso para escribir en el portapapeles.
    }
  }
  return 'fallo'
}
