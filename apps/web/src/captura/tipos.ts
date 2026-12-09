import type { Coordenadas } from '../lib/config'

// Contrato 002 → 003. Ver specs/002-captura-foto-pin/contracts/captura.md.

export interface FotoProcesada {
  /** La imagen lista para subir: 500 KB o menos y sin GPS en sus metadatos. */
  archivo: Blob
  /** Igual a archivo.type. Nunca otro valor. */
  tipo: 'image/webp' | 'image/jpeg'
  /** En píxeles. El mayor de los dos es 1280 o menos. */
  ancho: number
  alto: number
}

export interface ResultadoCaptura {
  foto: FotoProcesada
  /** Coordenadas del pin confirmado: la ubicación del local. */
  ubicacion: Coordenadas
}

export interface CapturaOfertaProps {
  /** Se llama cuando la persona confirma la ubicación, con la foto y el pin. */
  onListo: (resultado: ResultadoCaptura) => void
  /** Lo ya capturado, para volver a mostrar el componente sin perderlo. */
  inicial?: Partial<ResultadoCaptura>
  /** En qué paso abrir. Por defecto 'foto'. */
  pasoInicial?: 'foto' | 'ubicacion'
  /** Si se entrega, el encabezado de los pasos muestra un botón para salir. */
  onCancelar?: () => void
}
