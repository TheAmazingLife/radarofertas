// Baja voluntaria de la cuenta (SRS §5.3, P-31; especificación 011, en curso
// en la rama `011-baja-cuenta`).
//
// Contrato de la 011 (PR #39): DELETE /auth/cuenta con { "password": "..." }
// (1 a 128 caracteres) → 204 sin cuerpo. Dos 401 distintos, por su `detail`:
//   "La contraseña no es correcta.": no se borra nada y el token sigue
//     sirviendo, así que la sesión local se conserva.
//   cualquier otro (sin sesión, token inválido, cuenta inexistente): la
//     sesión ya no sirve y la pantalla debe cerrarla.
// 503 si el almacenamiento de fotos no está disponible: no se borra nada.
// La API borra en el acto la cuenta, sus ofertas (vigentes o no) con sus
// fotos, sus reportes, confirmaciones y eventos.
//
// No usa `pedirConSesion`: ese cliente espera un cuerpo JSON y cierra la sesión
// ante cualquier 401, también el de una contraseña mal escrita.

import { apiUrl } from '../lib/config'
import { leerToken } from '../sesion/almacen'
import { ErrorApi } from '../sesion/api'

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'
const DETALLE_CONTRASENA = 'La contraseña no es correcta.'
const ERROR_GENERICO = 'No pudimos eliminar la cuenta. Inténtalo de nuevo.'

/** La contraseña no coincide: la sesión sigue abierta y se puede reintentar. */
export class ContrasenaIncorrecta extends ErrorApi {
  constructor() {
    super(401, 'La contraseña no es correcta. Revísala e inténtalo de nuevo.')
    this.name = 'ContrasenaIncorrecta'
  }
}

export async function eliminarCuenta(password: string): Promise<void> {
  const token = leerToken()
  if (!token) throw new ErrorApi(401, 'Inicia sesión para continuar.')

  let respuesta: Response
  try {
    respuesta = await fetch(apiUrl('/auth/cuenta'), {
      method: 'DELETE',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body: JSON.stringify({ password }),
    })
  } catch {
    throw new ErrorApi(0, SIN_CONEXION)
  }

  if (respuesta.ok) return
  const texto = await detalle(respuesta)
  if (respuesta.status === 401 && texto === DETALLE_CONTRASENA) throw new ContrasenaIncorrecta()
  throw new ErrorApi(respuesta.status, texto)
}

async function detalle(respuesta: Response): Promise<string> {
  try {
    const cuerpo = (await respuesta.json()) as { detail?: unknown }
    if (typeof cuerpo.detail === 'string') return cuerpo.detail
  } catch {
    // Sin cuerpo JSON.
  }
  return ERROR_GENERICO
}

/**
 * Si el error de la baja significa que la sesión ya no sirve. Solo el 401 que
 * no es por contraseña cierra la sesión: con la contraseña equivocada se
 * conserva para que la persona lo intente de nuevo.
 */
export function esSesionInvalida(causa: unknown): boolean {
  return causa instanceof ErrorApi && causa.codigo === 401 && !(causa instanceof ContrasenaIncorrecta)
}
