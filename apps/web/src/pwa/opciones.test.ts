import { describe, expect, it } from 'vitest'
import { MANIFIESTO, OPCIONES_PWA } from './opciones'

// Archivos de public/, con la ruta con que se sirven (/iconos/...).
const PUBLICOS = new Set(
  Object.keys(import.meta.glob('../../public/**/*.{png,svg}')).map((ruta) =>
    ruta.replace('../../public', ''),
  ),
)

describe('manifiesto de la PWA', () => {
  it('tiene lo que Chrome pide para ofrecer la instalación', () => {
    expect(MANIFIESTO.name).toBe('RadarOfertas')
    expect(MANIFIESTO.short_name).toBeTruthy()
    expect(MANIFIESTO.start_url).toBe('/')
    expect(MANIFIESTO.display).toBe('standalone')
  })

  it('declara íconos PNG de 192 y 512 y uno maskable', () => {
    const iconos = MANIFIESTO.icons ?? []
    const de = (tamano: string, proposito: string) =>
      iconos.find((i) => i.sizes === tamano && i.type === 'image/png' && i.purpose === proposito)

    expect(de('192x192', 'any')).toBeDefined()
    expect(de('512x512', 'any')).toBeDefined()
    expect(de('512x512', 'maskable')).toBeDefined()
  })

  it('cada ícono del manifiesto existe en public/', () => {
    for (const icono of MANIFIESTO.icons ?? []) {
      expect(PUBLICOS.has(icono.src), icono.src).toBe(true)
    }
  })

  it('usa los colores de tema.css', () => {
    expect(MANIFIESTO.theme_color).toBe('#0f1d14')
    expect(MANIFIESTO.background_color).toBe('#f4f5ef')
  })
})

describe('service worker', () => {
  it('no cachea nada fuera del shell: ni la API, ni fotos, ni teselas (ADR-006)', () => {
    expect(OPCIONES_PWA.workbox?.runtimeCaching).toBeUndefined()
  })

  it('precachea solo HTML, JS, CSS, íconos y la fuente', () => {
    for (const patron of OPCIONES_PWA.workbox?.globPatterns ?? []) {
      expect(patron).toMatch(/\.(\{html,js,css\}|woff2|svg|png)$/)
    }
  })

  it('precachea las dos fuentes, para que los títulos funcionen sin conexión', () => {
    const patrones = OPCIONES_PWA.workbox?.globPatterns ?? []
    expect(patrones).toContain('assets/inter-latin-*.woff2')
    expect(patrones).toContain('assets/bricolage-grotesque-latin-*.woff2')
  })

  it('se actualiza solo y borra los precachés viejos', () => {
    expect(OPCIONES_PWA.registerType).toBe('autoUpdate')
    expect(OPCIONES_PWA.workbox?.skipWaiting).toBe(true)
    expect(OPCIONES_PWA.workbox?.clientsClaim).toBe(true)
    expect(OPCIONES_PWA.workbox?.cleanupOutdatedCaches).toBe(true)
  })
})
