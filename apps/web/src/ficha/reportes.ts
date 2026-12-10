// Reportar una oferta (especificación 008, RF-9).
// Contrato en specs/008-reportes-control-cuenta/contracts/reportes.openapi.yaml.
//
// Exige cuenta: pedirConSesion agrega el token y, ante un 401, cierra la sesión
// local. Los errores (403 propia, 404 ya no disponible, 409 ya reportada) llegan
// como ErrorApi con el texto de la API, listo para mostrar.

import { pedirConSesion } from '../sesion/api'

export type MotivoReporte = 'agotada' | 'precio_falso' | 'spam' | 'contenido_inapropiado'

/** Los motivos del PRD (RF-9), en el orden en que se muestran. */
export const MOTIVOS: ReadonlyArray<{ valor: MotivoReporte; texto: string }> = [
  { valor: 'agotada', texto: 'Agotada' },
  { valor: 'precio_falso', texto: 'Precio falso' },
  { valor: 'spam', texto: 'Spam' },
  { valor: 'contenido_inapropiado', texto: 'Contenido inapropiado' },
]

export interface ReporteRegistrado {
  /** La oferta quedó oculta con este reporte. */
  oculta: boolean
}

export function reportarOferta(id: string, motivo: MotivoReporte): Promise<ReporteRegistrado> {
  return pedirConSesion<ReporteRegistrado>(`/ofertas/${encodeURIComponent(id)}/reportes`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ motivo }),
  })
}
