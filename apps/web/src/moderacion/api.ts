// Llamadas a la API de la cola de aprobación (especificación 004).
// Contrato en specs/004-cola-aprobacion/contracts/moderacion.openapi.yaml.
//
// Todas exigen cuenta: pedirConSesion agrega el token y, ante un 401, cierra la
// sesión local (RequiereSesion lleva a /ingresar). Quien autoriza el rol de
// moderador es la API (403), no esta pantalla.

import { pedirConSesion } from '../sesion/api'

export interface OfertaPendiente {
  id: string
  descripcion: string
  categoria: { id: number; nombre: string }
  foto_url: string
  ubicacion: { lat: number; lon: number }
  created_at: string
  expires_at: string
  /** Calculado por la API: no depende del reloj del teléfono (FR-003). */
  espera_segundos: number
}

export interface Revision {
  id: string
  estado: 'aprobada' | 'rechazada'
  revisado_at: string
}

/** Ofertas pendientes y vigentes, de la más antigua a la más nueva. */
export function obtenerCola(): Promise<OfertaPendiente[]> {
  return pedirConSesion<OfertaPendiente[]>('/moderacion/cola', { cache: 'no-store' })
}

function revisar(id: string, accion: 'aprobar' | 'rechazar'): Promise<Revision> {
  return pedirConSesion<Revision>(`/moderacion/ofertas/${encodeURIComponent(id)}/${accion}`, {
    method: 'POST',
  })
}

export function aprobarOferta(id: string): Promise<Revision> {
  return revisar(id, 'aprobar')
}

export function rechazarOferta(id: string): Promise<Revision> {
  return revisar(id, 'rechazar')
}
