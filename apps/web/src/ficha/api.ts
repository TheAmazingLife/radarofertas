// Cliente de la ficha (especificación 007, RF-7).
// Contrato en specs/007-ficha-detalle-ruta/contracts/detalle.openapi.yaml.
//
// No pide cuenta (ADR-003) y no envía la posición de la persona: la ficha usa
// las coordenadas de la oferta para "Ir al local" (research D6). La respuesta
// no se guarda en caché (ADR-006).

import { apiUrl } from '../lib/config'
import type { Categoria } from '../mapa/api'
import { ErrorApi } from '../sesion/api'

export interface OfertaDetalle {
  id: string
  descripcion: string
  categoria: Categoria
  fotoUrl: string
  createdAt: string
  expiresAt: string
  lat: number
  lon: number
}

interface RespuestaDetalle {
  id: string
  descripcion: string
  categoria: Categoria
  foto_url: string
  created_at: string
  expires_at: string
  lat: number
  lon: number
}

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'
const NO_DISPONIBLE = 'Esta oferta ya no está disponible.'
const ERROR_GENERICO = 'No pudimos cargar la oferta. Inténtalo de nuevo.'

async function mensajeDeError(respuesta: Response): Promise<string> {
  try {
    const cuerpo = (await respuesta.json()) as { detail?: unknown }
    if (typeof cuerpo.detail === 'string') {
      return cuerpo.detail
    }
  } catch {
    // Respuesta sin cuerpo JSON.
  }
  return respuesta.status === 404 ? NO_DISPONIBLE : ERROR_GENERICO
}

/** Detalle de una oferta aprobada y vigente; 404 si ya no está disponible. */
export async function obtenerOferta(id: string): Promise<OfertaDetalle> {
  let respuesta: Response
  try {
    respuesta = await fetch(apiUrl(`/ofertas/${encodeURIComponent(id)}`), {
      // Sin caché: una ficha guardada seguiría visible tras vencer u ocultarse.
      cache: 'no-store',
    })
  } catch {
    throw new ErrorApi(0, SIN_CONEXION)
  }

  if (!respuesta.ok) {
    throw new ErrorApi(respuesta.status, await mensajeDeError(respuesta))
  }

  const detalle = (await respuesta.json()) as RespuestaDetalle
  return {
    id: detalle.id,
    descripcion: detalle.descripcion,
    categoria: detalle.categoria,
    fotoUrl: detalle.foto_url,
    createdAt: detalle.created_at,
    expiresAt: detalle.expires_at,
    lat: detalle.lat,
    lon: detalle.lon,
  }
}
