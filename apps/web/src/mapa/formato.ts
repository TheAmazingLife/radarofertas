// Textos de distancia y de tiempo restante para la lista (RF-5, FR-006).
// Decisiones en specs/005-mapa-lista/research.md (D5).

/** "300 m" bajo 1 km; desde 1 km, con un decimal y coma: "1,2 km". */
export function formatearDistancia(metros: number): string {
  const redondeados = Math.round(metros)
  if (redondeados < 1000) {
    return `${redondeados} m`
  }
  return `${(metros / 1000).toFixed(1).replace('.', ',')} km`
}

/** "Quedan 21 h", "Quedan 35 min" o "Vencida", según `expiresAt` y `ahora`. */
export function formatearTiempoRestante(expiresAt: string, ahora: Date = new Date()): string {
  const restanteMs = new Date(expiresAt).getTime() - ahora.getTime()
  if (!(restanteMs > 0)) {
    return 'Vencida'
  }
  const minutos = Math.ceil(restanteMs / 60_000)
  if (minutos < 60) {
    return `Quedan ${minutos} min`
  }
  return `Quedan ${Math.floor(minutos / 60)} h`
}

/** "hace un momento", "hace 35 min" o "hace 3 h", según `createdAt` (RF-7). */
export function formatearTiempoTranscurrido(
  createdAt: string,
  ahora: Date = new Date(),
): string {
  const transcurridoMs = ahora.getTime() - new Date(createdAt).getTime()
  if (!(transcurridoMs >= 60_000)) {
    return 'hace un momento'
  }
  const minutos = Math.floor(transcurridoMs / 60_000)
  if (minutos < 60) {
    return `hace ${minutos} min`
  }
  return `hace ${Math.floor(minutos / 60)} h`
}

const UNA_HORA_MS = 60 * 60 * 1000

/** Si queda menos de una hora de vigencia: la pastilla pasa a rojo (RF-5). */
export function porVencer(expiresAt: string, ahora: Date = new Date()): boolean {
  return new Date(expiresAt).getTime() - ahora.getTime() < UNA_HORA_MS
}

/** Colores de la pastilla de vigencia: ámbar o, si está por vencer, rojo. */
export function clasesVigencia(expiresAt: string, ahora: Date = new Date()): string {
  return porVencer(expiresAt, ahora)
    ? 'bg-error-container text-on-error-container'
    : 'bg-tertiary-fixed text-on-tertiary-fixed'
}
