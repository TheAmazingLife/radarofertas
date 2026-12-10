// Confirmación "Sigue disponible" (especificación 010, RF-8).
// Contrato en specs/010-should-sprint-3/contracts/confirmaciones.openapi.yaml.
//
// El contador se pide aparte de la ficha (research D2). Leerlo no pide cuenta
// (ADR-003): si hay sesión se envía el token y la API dice además si esa cuenta
// ya confirmó. Confirmar sí la exige: pedirConSesion agrega el token y, ante un
// 401, cierra la sesión local. Los errores (403 propia, 404 ya no disponible,
// 409 ya confirmada) llegan como ErrorApi con el texto de la API.

import { apiUrl } from '../lib/config'
import { leerToken } from '../sesion/almacen'
import { ErrorApi, pedirConSesion } from '../sesion/api'

export interface Confirmaciones {
  /** Cuántas cuentas dicen que la oferta sigue disponible. */
  n_confirmaciones: number
  /** Si la cuenta de la sesión ya confirmó; null sin sesión. */
  confirmada: boolean | null
}

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'
const ERROR_GENERICO = 'No pudimos cargar las confirmaciones. Inténtalo de nuevo.'

function ruta(id: string): string {
  return `/ofertas/${encodeURIComponent(id)}/confirmaciones`
}

/** Contador de una oferta aprobada y vigente; 404 si ya no está disponible. */
export async function obtenerConfirmaciones(id: string): Promise<Confirmaciones> {
  const token = leerToken()
  let respuesta: Response
  try {
    respuesta = await fetch(apiUrl(ruta(id)), {
      // Sin caché: el contador cambia con cada voto (ADR-006).
      cache: 'no-store',
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    })
  } catch {
    throw new ErrorApi(0, SIN_CONEXION)
  }

  if (!respuesta.ok) {
    let mensaje = ERROR_GENERICO
    try {
      const cuerpo = (await respuesta.json()) as { detail?: unknown }
      if (typeof cuerpo.detail === 'string') mensaje = cuerpo.detail
    } catch {
      // Respuesta sin cuerpo JSON.
    }
    throw new ErrorApi(respuesta.status, mensaje)
  }
  return (await respuesta.json()) as Confirmaciones
}

/** Confirma que la oferta sigue disponible y devuelve el contador nuevo. */
export function confirmarOferta(id: string): Promise<Confirmaciones> {
  return pedirConSesion<Confirmaciones>(ruta(id), { method: 'POST' })
}

/**
 * Texto del contador (research D5). Dice lo que dicen las personas, no que la
 * oferta esté disponible: la advertencia de la ficha sigue vigente (FR-010).
 */
export function textoConfirmaciones(n: number): string {
  if (n <= 0) return 'Nadie ha confirmado todavía.'
  if (n === 1) return '1 persona dice que sigue disponible.'
  return `${n} personas dicen que sigue disponible.`
}
