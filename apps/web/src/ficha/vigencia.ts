// Barra de vigencia de la ficha (RF-7): qué parte de las 24 h le queda a la
// oferta. `expires_at` = `created_at` + 24 h (PRD, RF-3); si las fechas
// no se leen, se toma esa duración.

const DURACION_MS = 24 * 60 * 60 * 1000
const UNA_HORA_MS = 60 * 60 * 1000

/** Proporción de vigencia restante, entre 0 (vencida) y 1 (recién creada). */
export function proporcionVigente(
  createdAt: string,
  expiresAt: string,
  ahora: Date = new Date(),
): number {
  const vence = new Date(expiresAt).getTime()
  if (Number.isNaN(vence)) return 0
  const creada = new Date(createdAt).getTime()
  const total = Number.isNaN(creada) || vence <= creada ? DURACION_MS : vence - creada
  const restante = (vence - ahora.getTime()) / total
  return Math.min(1, Math.max(0, restante))
}

/** Verdadero si queda menos de una hora: la barra pasa de ámbar a rojo. */
export function estaPorVencer(expiresAt: string, ahora: Date = new Date()): boolean {
  return new Date(expiresAt).getTime() - ahora.getTime() < UNA_HORA_MS
}
