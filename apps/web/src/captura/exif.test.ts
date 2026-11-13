import { describe, expect, it } from 'vitest'
import { tieneGpsExif } from './exif'

// Los archivos se arman byte a byte en la propia prueba: no hay fotos reales
// en el repositorio.

type Orden = 'II' | 'MM'

const texto = (t: string) => [...t].map((c) => c.charCodeAt(0))
const u16 = (n: number, o: Orden) => (o === 'II' ? [n & 0xff, n >> 8] : [n >> 8, n & 0xff])
const u32 = (n: number, o: Orden) =>
  o === 'II'
    ? [n & 0xff, (n >> 8) & 0xff, (n >> 16) & 0xff, (n >> 24) & 0xff]
    : [(n >> 24) & 0xff, (n >> 16) & 0xff, (n >> 8) & 0xff, n & 0xff]

/** Bloque TIFF con un directorio que tiene las etiquetas dadas. */
function tiff(orden: Orden, etiquetas: number[]): number[] {
  return [
    ...texto(orden),
    ...u16(42, orden),
    ...u32(8, orden),
    ...u16(etiquetas.length, orden),
    ...etiquetas.flatMap((e) => [
      ...u16(e, orden),
      ...u16(4, orden),
      ...u32(1, orden),
      ...u32(0, orden),
    ]),
    ...u32(0, orden),
  ]
}

const segmento = (marcador: number, datos: number[]) => [
  0xff,
  marcador,
  ...u16(datos.length + 2, 'MM'),
  ...datos,
]

const JFIF = segmento(0xe0, [...texto('JFIF\0'), 1, 1, 0, 0, 1, 0, 1, 0, 0])
const FIN_JPEG = [0xff, 0xda, 0, 2, 0xff, 0xd9]

function jpeg(...segmentos: number[][]): Uint8Array {
  return new Uint8Array([0xff, 0xd8, ...segmentos.flat(), ...FIN_JPEG])
}

const exifJpeg = (bloque: number[]) => segmento(0xe1, [...texto('Exif\0\0'), ...bloque])

const bloqueRiff = (nombre: string, datos: number[]) => [
  ...texto(nombre),
  ...u32(datos.length, 'II'),
  ...datos,
  ...(datos.length % 2 ? [0] : []),
]

function webp(...bloques: number[][]): Uint8Array {
  const cuerpo = [...texto('WEBP'), ...bloques.flat()]
  return new Uint8Array([...texto('RIFF'), ...u32(cuerpo.length, 'II'), ...cuerpo])
}

const VP8X = bloqueRiff('VP8X', [0x08, 0, 0, 0, 0, 0, 0, 0, 0, 0])

const ORIENTACION = 0x0112
const GPS = 0x8825

describe('tieneGpsExif', () => {
  it.each(['II', 'MM'] as const)('detecta el GPS en un JPEG (%s)', (orden) => {
    expect(tieneGpsExif(jpeg(JFIF, exifJpeg(tiff(orden, [ORIENTACION, GPS]))))).toBe(true)
  })

  it('un JPEG con EXIF pero sin GPS está limpio', () => {
    expect(tieneGpsExif(jpeg(JFIF, exifJpeg(tiff('II', [ORIENTACION]))))).toBe(false)
  })

  it('un JPEG sin EXIF está limpio', () => {
    expect(tieneGpsExif(jpeg(JFIF))).toBe(false)
  })

  it('no confunde un APP1 que no es EXIF', () => {
    const xmp = segmento(0xe1, texto('http://ns.adobe.com/xap/1.0/\0<x/>'))
    expect(tieneGpsExif(jpeg(xmp))).toBe(false)
    expect(tieneGpsExif(jpeg(xmp, exifJpeg(tiff('MM', [GPS]))))).toBe(true)
  })

  it('detecta el GPS en un WebP, con y sin el prefijo Exif', () => {
    expect(tieneGpsExif(webp(VP8X, bloqueRiff('EXIF', tiff('II', [GPS]))))).toBe(true)
    expect(
      tieneGpsExif(webp(VP8X, bloqueRiff('EXIF', [...texto('Exif\0\0'), ...tiff('MM', [GPS])]))),
    ).toBe(true)
  })

  it('salta los bloques de largo impar de un WebP', () => {
    const impar = bloqueRiff('ICCP', [1, 2, 3])
    expect(tieneGpsExif(webp(VP8X, impar, bloqueRiff('EXIF', tiff('II', [GPS]))))).toBe(true)
  })

  it('un WebP sin bloque EXIF, o con EXIF sin GPS, está limpio', () => {
    expect(tieneGpsExif(webp(bloqueRiff('VP8 ', [0, 0, 0, 0])))).toBe(false)
    expect(tieneGpsExif(webp(VP8X, bloqueRiff('EXIF', tiff('II', [ORIENTACION]))))).toBe(false)
  })

  it('no lanza error con datos truncados o de otro formato', () => {
    const conGps = jpeg(JFIF, exifJpeg(tiff('II', [ORIENTACION, GPS])))
    for (let largo = 0; largo < conGps.length; largo++) {
      expect(() => tieneGpsExif(conGps.subarray(0, largo))).not.toThrow()
    }
    const webpConGps = webp(VP8X, bloqueRiff('EXIF', tiff('II', [GPS])))
    for (let largo = 0; largo < webpConGps.length; largo++) {
      expect(() => tieneGpsExif(webpConGps.subarray(0, largo))).not.toThrow()
    }
    expect(tieneGpsExif(conGps.subarray(0, 30))).toBe(false)
    expect(tieneGpsExif(new Uint8Array())).toBe(false)
    expect(tieneGpsExif(new Uint8Array([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))).toBe(
      false,
    )
    expect(tieneGpsExif(new Uint8Array(texto('esto no es una imagen')))).toBe(false)
  })

  it('lee bien una vista sobre un búfer más grande', () => {
    const archivo = jpeg(exifJpeg(tiff('II', [GPS])))
    const grande = new Uint8Array(archivo.length + 20)
    grande.set(archivo, 10)
    expect(tieneGpsExif(grande.subarray(10, 10 + archivo.length))).toBe(true)
  })
})
