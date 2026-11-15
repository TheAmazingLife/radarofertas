// Cliente de las consultas públicas (especificación 005).
// Contrato en specs/005-mapa-lista/contracts/consultas.openapi.yaml.
//
// No pide cuenta (ADR-003). La posición viaja en el cuerpo del POST y no en
// la URL (FR-008, P-37): así no queda en los registros de la API ni de Vercel.

import { apiUrl, type Coordenadas } from '../lib/config'
import { ErrorApi } from '../sesion/api'

export interface Categoria {
  id: number
  nombre: string
  icono_slug: string
}

/** Una oferta aprobada y vigente, aplanada desde su Feature GeoJSON. */
export interface OfertaCercana {
  id: string
  lat: number
  lon: number
  descripcion: string
  categoria: Categoria
  fotoUrl: string
  createdAt: string
  expiresAt: string
  /** Geodésica de PostGIS desde el punto consultado: referencia de CI-1. */
  distanciaReferenciaM: number
}

interface Feature {
  geometry: { coordinates: [number, number] }
  properties: {
    id: string
    descripcion: string
    categoria: Categoria
    foto_url: string
    created_at: string
    expires_at: string
    distancia_m: number
  }
}

interface FeatureCollection {
  features: Feature[]
}

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'
const ERROR_GENERICO = 'No pudimos cargar las ofertas. Inténtalo de nuevo.'

function aplanar({ geometry, properties: p }: Feature): OfertaCercana {
  const [lon, lat] = geometry.coordinates
  return {
    id: p.id,
    lat,
    lon,
    descripcion: p.descripcion,
    categoria: p.categoria,
    fotoUrl: p.foto_url,
    createdAt: p.created_at,
    expiresAt: p.expires_at,
    distanciaReferenciaM: p.distancia_m,
  }
}

async function mensajeDeError(respuesta: Response): Promise<string> {
  try {
    const cuerpo = (await respuesta.json()) as { detail?: unknown }
    if (typeof cuerpo.detail === 'string') {
      return cuerpo.detail
    }
  } catch {
    // Respuesta sin cuerpo JSON.
  }
  return ERROR_GENERICO
}

/** Ofertas aprobadas y vigentes a `radioKm` o menos de `centro`, por cercanía. */
export async function buscarCercanas(
  centro: Coordenadas,
  radioKm: number,
): Promise<OfertaCercana[]> {
  let respuesta: Response
  try {
    respuesta = await fetch(apiUrl('/ofertas/cercanas'), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ lat: centro.lat, lon: centro.lon, radio_km: radioKm }),
      // Las respuestas con ofertas no se guardan en caché (ADR-006).
      cache: 'no-store',
    })
  } catch {
    throw new ErrorApi(0, SIN_CONEXION)
  }

  if (!respuesta.ok) {
    throw new ErrorApi(respuesta.status, await mensajeDeError(respuesta))
  }
  const coleccion = (await respuesta.json()) as FeatureCollection
  return coleccion.features.map(aplanar)
}
