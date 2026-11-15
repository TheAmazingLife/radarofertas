import { describe, expect, it } from 'vitest'
import {
  CARTO,
  ERRORES_PARA_CAMBIAR,
  ESTADO_INICIAL,
  OSM,
  siguienteEstado,
  type EstadoTeselas,
  type EventoTesela,
} from './proveedorTeselas'

function aplicar(eventos: EventoTesela[], estado: EstadoTeselas = ESTADO_INICIAL) {
  return eventos.reduce(siguienteEstado, estado)
}

describe('cambio al proveedor alternativo del mapa base (FR-010)', () => {
  it('parte con OpenStreetMap', () => {
    expect(ESTADO_INICIAL.proveedor).toBe(OSM)
  })

  it('cambia a CARTO tras tres errores seguidos', () => {
    expect(ERRORES_PARA_CAMBIAR).toBe(3)
    expect(aplicar(['error', 'error']).proveedor).toBe(OSM)
    expect(aplicar(['error', 'error', 'error']).proveedor).toBe(CARTO)
  })

  it('una tesela que carga reinicia la cuenta de errores', () => {
    expect(aplicar(['error', 'error', 'carga', 'error', 'error']).proveedor).toBe(OSM)
  })

  it('con CARTO no vuelve a OpenStreetMap aunque CARTO también falle', () => {
    const conCarto = aplicar(['error', 'error', 'error'])

    expect(aplicar(['error', 'error', 'error', 'error'], conCarto).proveedor).toBe(CARTO)
  })

  it('una carga sin errores previos no crea un estado nuevo', () => {
    expect(siguienteEstado(ESTADO_INICIAL, 'carga')).toBe(ESTADO_INICIAL)
  })

  it('ambos proveedores incluyen la atribución de OpenStreetMap (FR-014)', () => {
    expect(OSM.atribucion).toContain('OpenStreetMap')
    expect(CARTO.atribucion).toContain('OpenStreetMap')
    expect(CARTO.atribucion).toContain('CARTO')
  })
})
