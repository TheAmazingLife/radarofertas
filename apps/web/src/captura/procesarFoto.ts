import { FotoDemasiadoPesada, comprimir } from './comprimir'
import { dimensionesDestino } from './dimensiones'
import { tieneGpsExif } from './exif'
import type { FotoProcesada } from './tipos'

// Procesamiento de la foto en el navegador (RF-1; constitución III;
// research.md D2 y D3). Recodificar desde un canvas produce un archivo nuevo
// que solo lleva los píxeles: los metadatos del original no pasan.

export type MotivoErrorFoto = 'ilegible' | 'demasiado_pesada' | 'conserva_gps'

export class ErrorFoto extends Error {
  readonly motivo: MotivoErrorFoto

  constructor(motivo: MotivoErrorFoto) {
    super(motivo)
    this.name = 'ErrorFoto'
    this.motivo = motivo
  }
}

/** Nombre de la medida de tiempo que deja cada procesamiento (SC-003). */
export const MEDIDA_PROCESAMIENTO = 'captura:procesar-foto'

interface Fuente {
  ancho: number
  alto: number
  imagen: CanvasImageSource
  liberar: () => void
}

function cargarImagen(url: string): Promise<HTMLImageElement> {
  return new Promise((resolver, rechazar) => {
    const imagen = new Image()
    imagen.onload = () => resolver(imagen)
    imagen.onerror = () => rechazar(new Error('no se pudo decodificar'))
    imagen.src = url
  })
}

async function decodificar(archivo: Blob): Promise<Fuente> {
  if (typeof createImageBitmap === 'function') {
    try {
      // 'from-image' aplica la orientación EXIF. Si el navegador no conoce la
      // opción o no puede leer el archivo, se intenta con un <img>.
      const mapa = await createImageBitmap(archivo, { imageOrientation: 'from-image' })
      return { ancho: mapa.width, alto: mapa.height, imagen: mapa, liberar: () => mapa.close() }
    } catch {
      // sigue abajo
    }
  }

  const url = URL.createObjectURL(archivo)
  try {
    const imagen = await cargarImagen(url)
    return {
      ancho: imagen.naturalWidth,
      alto: imagen.naturalHeight,
      imagen,
      liberar: () => URL.revokeObjectURL(url),
    }
  } catch {
    URL.revokeObjectURL(url)
    throw new ErrorFoto('ilegible')
  }
}

function aBlob(lienzo: HTMLCanvasElement, tipo: string, calidad: number): Promise<Blob | null> {
  return new Promise((resolver) => lienzo.toBlob(resolver, tipo, calidad))
}

/**
 * Reduce, comprime y limpia una foto: lado mayor de 1280 px como máximo,
 * 500 KB o menos, WebP si el navegador lo genera y JPEG si no, y sin GPS en
 * sus metadatos. Rechaza con `ErrorFoto`.
 */
export async function procesarFoto(archivo: Blob): Promise<FotoProcesada> {
  const inicio = performance.now()
  const fuente = await decodificar(archivo)

  try {
    if (!fuente.ancho || !fuente.alto) throw new ErrorFoto('ilegible')

    const lienzo = document.createElement('canvas')
    const contexto = lienzo.getContext('2d')
    if (!contexto) throw new ErrorFoto('ilegible')

    // Se decide por capacidad: se pide WebP y se mira qué devolvió el navegador.
    let tipo: FotoProcesada['tipo'] | null = null

    const codificar = async (ancho: number, alto: number, calidad: number): Promise<Blob> => {
      if (lienzo.width !== ancho || lienzo.height !== alto) {
        // Cambiar el tamaño borra el lienzo: se dibuja solo entonces.
        lienzo.width = ancho
        lienzo.height = alto
        // Fondo blanco: JPEG no tiene transparencia.
        contexto.fillStyle = '#ffffff'
        contexto.fillRect(0, 0, ancho, alto)
        contexto.drawImage(fuente.imagen, 0, 0, ancho, alto)
      }

      if (tipo !== 'image/jpeg') {
        const webp = await aBlob(lienzo, 'image/webp', calidad)
        if (webp?.type === 'image/webp') {
          tipo = 'image/webp'
          return webp
        }
        tipo = 'image/jpeg'
      }

      const jpeg = await aBlob(lienzo, 'image/jpeg', calidad)
      if (jpeg?.type !== 'image/jpeg') throw new ErrorFoto('ilegible')
      return jpeg
    }

    const destino = dimensionesDestino(fuente.ancho, fuente.alto)
    const comprimida = await comprimir(codificar, destino.ancho, destino.alto)
    const tipoFinal = tipo as FotoProcesada['tipo'] | null
    if (!tipoFinal || comprimida.archivo.type !== tipoFinal) throw new ErrorFoto('ilegible')

    // Segunda barrera: aunque el canvas no copia metadatos, se revisa el
    // resultado antes de entregarlo (SC-001).
    const bytes = new Uint8Array(await comprimida.archivo.arrayBuffer())
    if (tieneGpsExif(bytes)) throw new ErrorFoto('conserva_gps')

    // El tiempo queda solo en el navegador, para la página de prueba.
    if (typeof performance.measure === 'function') {
      performance.measure(MEDIDA_PROCESAMIENTO, { start: inicio, end: performance.now() })
    }

    return {
      archivo: comprimida.archivo,
      tipo: tipoFinal,
      ancho: comprimida.ancho,
      alto: comprimida.alto,
    }
  } catch (causa) {
    if (causa instanceof FotoDemasiadoPesada) throw new ErrorFoto('demasiado_pesada')
    if (causa instanceof ErrorFoto) throw causa
    throw new ErrorFoto('ilegible')
  } finally {
    fuente.liberar()
  }
}
