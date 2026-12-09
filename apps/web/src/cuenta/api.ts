// Baja voluntaria de la cuenta propia (especificación 011).
// Contrato en specs/011-baja-cuenta/contracts/cuenta.openapi.yaml.
// La pantalla que la usa la construye el rediseño visual (ADR-010).
//
// Exige cuenta: pedirConSesion agrega el token y, ante un 401 (sesión no
// válida), cierra la sesión local. Una contraseña errada llega como ErrorApi
// 403 y NO cierra la sesión (research D2): la pantalla muestra su `message`.
// Al resolver, la cuenta ya no existe: quien llama debe cerrar la sesión local
// (`cerrar()` de useSesion).

import { ErrorApi, pedirConSesion } from '../sesion/api'

export async function eliminarCuenta(contrasena: string): Promise<void> {
  try {
    await pedirConSesion<unknown>('/auth/cuenta', {
      method: 'DELETE',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ password: contrasena }),
    })
  } catch (error) {
    // La API responde 204 sin cuerpo y `pedir` intenta leer JSON: ese único
    // error que no es ErrorApi llega solo tras una respuesta exitosa. Así no se
    // edita sesion/api.ts (research D7).
    if (error instanceof ErrorApi) throw error
  }
}
