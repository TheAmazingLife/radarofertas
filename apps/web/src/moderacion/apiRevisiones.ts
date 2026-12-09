// Revisión de ofertas ocultas por contenido inapropiado (especificación 008,
// RB-5 y P-34; research D5). Contrato en
// specs/008-reportes-control-cuenta/contracts/reportes.openapi.yaml.
//
// La API exige el rol de moderador. La respuesta no trae quién reportó ni
// quién publicó: solo cuántos reportes hay por motivo.

import { pedirConSesion } from '../sesion/api'

export interface OfertaEnRevision {
  id: string
  descripcion: string
  categoria: string
  foto_url: string
  created_at: string
  expires_at: string
  /** Cantidad de reportes por motivo. */
  reportes: Record<string, number>
}

const ruta = (id: string, accion: string) =>
  `/moderacion/revisiones/${encodeURIComponent(id)}/${accion}`

export function obtenerRevisiones(): Promise<OfertaEnRevision[]> {
  return pedirConSesion<OfertaEnRevision[]>('/moderacion/revisiones', { cache: 'no-store' })
}

/** Confirma el reporte: quien publicó no puede publicar durante 7 días. */
export function suspenderAutor(id: string): Promise<{ suspendida_hasta: string }> {
  return pedirConSesion(ruta(id, 'suspender'), { method: 'POST' })
}

/** Desestima el reporte: la oferta vuelve al mapa si tiene menos de 3 reportes. */
export function restaurarOferta(id: string): Promise<{ estado: 'aprobada' | 'oculta' }> {
  return pedirConSesion(ruta(id, 'restaurar'), { method: 'POST' })
}

const NOMBRES: Record<string, string> = {
  agotada: 'agotada',
  precio_falso: 'precio falso',
  spam: 'spam',
  contenido_inapropiado: 'contenido inapropiado',
}

/** "1 contenido inapropiado · 2 spam", en el orden de la respuesta. */
export function resumirReportes(reportes: Record<string, number>): string {
  return Object.entries(reportes)
    .map(([motivo, n]) => `${n} ${NOMBRES[motivo] ?? motivo}`)
    .join(' · ')
}
