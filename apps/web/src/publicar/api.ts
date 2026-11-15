// Llamadas a la API para publicar (especificación 003).
// Contrato en specs/003-publicar-oferta/contracts/publicar.openapi.yaml.

import type { FotoProcesada } from '../captura'
import type { Coordenadas } from '../lib/config'
import { pedirConSesion } from '../sesion/api'

export interface Categoria {
  id: number
  nombre: string
  icono_slug: string
  orden_ui: number
}

export interface OfertaPublicada {
  id: string
  estado: 'pendiente' | 'aprobada' | 'rechazada'
  created_at: string
  expires_at: string
}

export interface SolicitudPublicar {
  /** El id del borrador: un reintento con el mismo id no duplica la oferta. */
  id: string
  foto: FotoProcesada
  descripcion: string
  categoriaId: number
  ubicacion: Coordenadas
}

export function obtenerCategorias(): Promise<Categoria[]> {
  return pedirConSesion<Categoria[]>('/ofertas/categorias')
}

/**
 * Publica la oferta. Los errores llegan como ErrorApi con un mensaje para
 * mostrar; ante un 401, pedirConSesion ya cerró la sesión local.
 */
export function publicarOferta(solicitud: SolicitudPublicar): Promise<OfertaPublicada> {
  const cuerpo = new FormData()
  cuerpo.append('id', solicitud.id)
  cuerpo.append('descripcion', solicitud.descripcion.trim())
  cuerpo.append('categoria_id', String(solicitud.categoriaId))
  cuerpo.append('lat', String(solicitud.ubicacion.lat))
  cuerpo.append('lon', String(solicitud.ubicacion.lon))
  const extension = solicitud.foto.tipo === 'image/webp' ? 'webp' : 'jpg'
  cuerpo.append('foto', solicitud.foto.archivo, `foto.${extension}`)
  // Sin Content-Type: el navegador lo pone con el separador del multipart.
  return pedirConSesion<OfertaPublicada>('/ofertas', { method: 'POST', body: cuerpo })
}
