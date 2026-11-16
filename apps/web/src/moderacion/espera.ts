// Texto de cuánto lleva esperando una oferta en la cola (FR-003).

/** "Hace menos de 1 min", "Hace 12 min", "Hace 1 h" o "Hace 2 h 5 min". */
export function formatearEspera(segundos: number): string {
  const minutos = Math.floor(Math.max(0, segundos) / 60)
  if (minutos < 1) {
    return 'Hace menos de 1 min'
  }
  if (minutos < 60) {
    return `Hace ${minutos} min`
  }
  const horas = Math.floor(minutos / 60)
  const resto = minutos % 60
  return resto === 0 ? `Hace ${horas} h` : `Hace ${horas} h ${resto} min`
}
