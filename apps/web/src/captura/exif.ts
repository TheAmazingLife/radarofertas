// Detector de GPS en los metadatos EXIF de un JPEG o un WebP (TC-01,
// RNF-S-4; research.md D4). Es una función pura: se prueba sin navegador y
// también se usa en ejecución, sobre cada foto procesada, antes de entregarla.

const ETIQUETA_GPS = 0x8825 // puntero al directorio de GPS, en el primer directorio
const PREFIJO_EXIF = 'Exif\0\0'

function ascii(bytes: Uint8Array, desde: number, texto: string): boolean {
  if (desde + texto.length > bytes.length) return false
  for (let i = 0; i < texto.length; i++) {
    if (bytes[desde + i] !== texto.charCodeAt(i)) return false
  }
  return true
}

/** Busca la etiqueta de GPS en el bloque TIFF que va de `inicio` a `fin`. */
function tiffTieneGps(bytes: Uint8Array, inicio: number, fin: number): boolean {
  const limite = Math.min(fin, bytes.length)
  if (inicio + 8 > limite) return false

  let chico: boolean
  if (ascii(bytes, inicio, 'II')) chico = true
  else if (ascii(bytes, inicio, 'MM')) chico = false
  else return false

  const vista = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength)
  if (vista.getUint16(inicio + 2, chico) !== 42) return false

  const directorio = inicio + vista.getUint32(inicio + 4, chico)
  if (directorio + 2 > limite) return false

  const entradas = vista.getUint16(directorio, chico)
  for (let i = 0; i < entradas; i++) {
    const entrada = directorio + 2 + i * 12
    if (entrada + 12 > limite) return false
    if (vista.getUint16(entrada, chico) === ETIQUETA_GPS) return true
  }
  return false
}

function jpegTieneGps(bytes: Uint8Array): boolean {
  let pos = 2
  while (pos + 4 <= bytes.length) {
    if (bytes[pos] !== 0xff) return false
    const marcador = bytes[pos + 1]
    if (marcador === 0xff) {
      pos += 1 // relleno
      continue
    }
    // Fin de la imagen o comienzo de los datos comprimidos: no hay más metadatos.
    if (marcador === 0xd9 || marcador === 0xda) return false
    // Marcadores sin largo.
    if (marcador === 0x01 || (marcador >= 0xd0 && marcador <= 0xd7)) {
      pos += 2
      continue
    }
    const largo = (bytes[pos + 2] << 8) | bytes[pos + 3]
    if (largo < 2) return false
    if (marcador === 0xe1 && ascii(bytes, pos + 4, PREFIJO_EXIF)) {
      if (tiffTieneGps(bytes, pos + 10, pos + 2 + largo)) return true
    }
    pos += 2 + largo
  }
  return false
}

function webpTieneGps(bytes: Uint8Array): boolean {
  const vista = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength)
  let pos = 12
  while (pos + 8 <= bytes.length) {
    const largo = vista.getUint32(pos + 4, true)
    const datos = pos + 8
    if (ascii(bytes, pos, 'EXIF')) {
      // Algunos codificadores anteponen "Exif\0\0" al bloque TIFF.
      const inicio = ascii(bytes, datos, PREFIJO_EXIF) ? datos + 6 : datos
      if (tiffTieneGps(bytes, inicio, datos + largo)) return true
    }
    pos = datos + largo + (largo % 2) // los bloques se alinean a 2 bytes
  }
  return false
}

/**
 * Dice si un JPEG o un WebP trae un directorio de GPS en sus metadatos EXIF.
 * Ante datos truncados o de otro formato devuelve `false`, sin lanzar error.
 */
export function tieneGpsExif(bytes: Uint8Array): boolean {
  if (bytes.length >= 4 && bytes[0] === 0xff && bytes[1] === 0xd8) {
    return jpegTieneGps(bytes)
  }
  if (ascii(bytes, 0, 'RIFF') && ascii(bytes, 8, 'WEBP')) {
    return webpTieneGps(bytes)
  }
  return false
}
