// Texto del encabezado de la cola de aprobación (RF-15).

/** "Ninguna pendiente", "1 pendiente" o "4 pendientes". */
export function textoPendientes(cantidad: number): string {
  if (cantidad <= 0) return 'Ninguna pendiente'
  return cantidad === 1 ? '1 pendiente' : `${cantidad} pendientes`
}
