// Llamadas a la API de cuentas y sesión.
// Contrato en specs/001-cuentas-sesion/contracts/auth.openapi.yaml.

import { apiUrl } from '../lib/config'
import { borrarToken, leerToken } from './almacen'

export interface Cuenta {
  id: string
  email: string
  rol: 'usuario' | 'moderador'
  estado: 'activo' | 'suspendido'
  /** Advertencias de las últimas 24 h (especificación 008, P-33). */
  advertencias?: number
  /** Hasta cuándo rige la suspensión por advertencias; null si no hay. */
  suspendida_hasta?: string | null
}

export interface SesionAbierta {
  token: string
  expira_en: string
  cuenta: Cuenta
}

/** Error de la API con su código HTTP y un mensaje para mostrar a la persona. */
export class ErrorApi extends Error {
  constructor(
    readonly codigo: number,
    mensaje: string,
  ) {
    super(mensaje)
    this.name = 'ErrorApi'
  }
}

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'
const DATOS_INVALIDOS = 'Revisa los datos ingresados.'

async function pedir<T>(ruta: string, opciones: RequestInit = {}): Promise<T> {
  let respuesta: Response
  try {
    respuesta = await fetch(apiUrl(ruta), opciones)
  } catch {
    throw new ErrorApi(0, SIN_CONEXION)
  }

  if (!respuesta.ok) {
    throw new ErrorApi(respuesta.status, await mensajeDeError(respuesta))
  }
  // 204 no trae cuerpo (baja de cuenta, especificación 011).
  if (respuesta.status === 204) {
    return undefined as T
  }
  return (await respuesta.json()) as T
}

async function mensajeDeError(respuesta: Response): Promise<string> {
  try {
    const cuerpo = (await respuesta.json()) as { detail?: unknown }
    // En los errores de validación (422) `detail` es una lista técnica.
    if (typeof cuerpo.detail === 'string') {
      return cuerpo.detail
    }
  } catch {
    // Respuesta sin cuerpo JSON.
  }
  return respuesta.status === 422 ? DATOS_INVALIDOS : 'Ocurrió un error. Inténtalo de nuevo.'
}

function conJson(cuerpo: unknown): RequestInit {
  return {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(cuerpo),
  }
}

export function registrar(
  email: string,
  password: string,
  aceptaTerminos: boolean,
): Promise<SesionAbierta> {
  return pedir<SesionAbierta>(
    '/auth/registro',
    conJson({ email, password, acepta_terminos: aceptaTerminos }),
  )
}

export function iniciarSesion(email: string, password: string): Promise<SesionAbierta> {
  return pedir<SesionAbierta>('/auth/sesion', conJson({ email, password }))
}

export function obtenerCuenta(): Promise<Cuenta> {
  return pedirConSesion<Cuenta>('/auth/yo')
}

// --- Solicitudes protegidas -------------------------------------------------

let alPerderSesion: () => void = () => {}

/** Registra qué hacer cuando la API rechaza el token (lo usa SesionContext). */
export function avisarAlPerderSesion(aviso: () => void): void {
  alPerderSesion = aviso
}

/**
 * Hace una solicitud que exige cuenta: agrega el token y, si la API responde
 * 401, cierra la sesión local. Las pantallas protegidas vuelven solas a
 * /ingresar (ver RequiereSesion).
 */
export async function pedirConSesion<T>(ruta: string, opciones: RequestInit = {}): Promise<T> {
  const token = leerToken()
  if (!token) {
    alPerderSesion()
    throw new ErrorApi(401, 'Inicia sesión para continuar.')
  }

  const cabeceras = new Headers(opciones.headers)
  cabeceras.set('Authorization', `Bearer ${token}`)

  try {
    return await pedir<T>(ruta, { ...opciones, headers: cabeceras })
  } catch (error) {
    if (error instanceof ErrorApi && error.codigo === 401) {
      borrarToken()
      alPerderSesion()
    }
    throw error
  }
}
