import type { Coordenadas } from '../lib/config'

// Área de servicio para publicar (RF-3 EX-2).
//
// PROVISIONAL (P-24): rectángulo de Tomé a Lota con límites APROXIMADOS.
// Comprobarlos sobre OpenStreetMap antes de integrar
// (specs/003-publicar-oferta/research.md D7). Es la misma constante que
// AREA_SERVICIO en apps/api/app/routers/ofertas.py: cambiar las dos.
export const AREA_SERVICIO = {
  latMin: -37.15,
  latMax: -36.5,
  lonMin: -73.25,
  lonMax: -72.85,
} as const

/** Verdadero si el punto está dentro del rectángulo o en su borde. NaN queda fuera. */
export function dentroDelArea({ lat, lon }: Coordenadas): boolean {
  return (
    lat >= AREA_SERVICIO.latMin &&
    lat <= AREA_SERVICIO.latMax &&
    lon >= AREA_SERVICIO.lonMin &&
    lon <= AREA_SERVICIO.lonMax
  )
}
