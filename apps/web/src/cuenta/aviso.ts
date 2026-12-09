// Aviso de cuenta eliminada (especificación 011, FR-012).
//
// MiCuenta navega al mapa con este estado; AvisoCuentaEliminada lo lee y lo
// limpia al cerrarse, para que no reaparezca al recargar la página.

export interface EstadoCuentaEliminada {
  cuentaEliminada: true
}

export const ESTADO_CUENTA_ELIMINADA: EstadoCuentaEliminada = { cuentaEliminada: true }

export const TEXTO_CUENTA_ELIMINADA =
  'Tu cuenta se eliminó junto con tus ofertas, fotos, reportes y confirmaciones.'

/** Verdadero si la navegación viene de una baja de cuenta. */
export function vieneDeUnaBaja(estado: unknown): boolean {
  return (
    typeof estado === 'object' &&
    estado !== null &&
    (estado as Partial<EstadoCuentaEliminada>).cuentaEliminada === true
  )
}
