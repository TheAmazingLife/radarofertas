// Distancia entre dos puntos con la fórmula de Haversine (RF-5, CI-1).
// La lista muestra esta distancia, calculada en el cliente (PRD P-40), y se
// valida contra la geodésica que entrega PostGIS (`distancia_m`).
// Decisiones en specs/005-mapa-lista/research.md (D5).

import type { Coordenadas } from '../lib/config'

/** Radio medio de la Tierra en metros (radio medio R1 de la IUGG). */
export const RADIO_TIERRA_M = 6_371_008.8

const aRadianes = (grados: number): number => (grados * Math.PI) / 180

/** Distancia en metros sobre una esfera de radio RADIO_TIERRA_M. */
export function distanciaM(a: Coordenadas, b: Coordenadas): number {
  const dLat = aRadianes(b.lat - a.lat)
  const dLon = aRadianes(b.lon - a.lon)
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(aRadianes(a.lat)) * Math.cos(aRadianes(b.lat)) * Math.sin(dLon / 2) ** 2
  // min(1, …) evita un NaN por redondeo en puntos casi antípodas.
  return 2 * RADIO_TIERRA_M * Math.asin(Math.min(1, Math.sqrt(h)))
}
