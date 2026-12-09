// Baja voluntaria de la cuenta propia (especificación 011).
// Contrato en specs/011-baja-cuenta/contracts/cuenta.openapi.yaml.
//
// Exige cuenta: pedirConSesion agrega el token y, ante un 401 (sesión no
// válida), cierra la sesión local. Una contraseña errada llega como 403 y NO
// cierra la sesión (research D2): la pantalla muestra el texto de la API.

import { pedirConSesion } from '../sesion/api'

export function eliminarCuenta(password: string): Promise<void> {
  return pedirConSesion<void>('/auth/cuenta', {
    method: 'DELETE',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ password }),
  })
}
