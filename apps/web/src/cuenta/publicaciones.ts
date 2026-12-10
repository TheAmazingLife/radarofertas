// Mis publicaciones (P-33 reabierta; API en la especificación 012, rama
// `012-mis-publicaciones`).
//
// Contrato de la 012: GET /cuenta/ofertas (con sesión, también suspendida)
// → arreglo de hasta 100 ofertas propias creadas hace menos de 25 h (lo que la
// purga no borró), la más reciente primero. 401 sin sesión; 503 si falla la
// base. No trae motivo de rechazo (no se guarda) ni reportes. También trae
// lat y lon, que esta pantalla no usa.
// La forma del JSON se traduce solo en `normalizar`.

import type { Categoria } from '../mapa/api'
import { pedirConSesion } from '../sesion/api'

export type EstadoOferta = 'pendiente' | 'aprobada' | 'rechazada' | 'oculta'

export interface MiOferta {
  id: string
  descripcion: string
  categoria: Categoria
  fotoUrl: string
  estado: EstadoOferta
  createdAt: string
  expiresAt: string
  /** expires_at > now() según la API; una vencida aún no purgada llega en false. */
  vigente: boolean
  /** Oculta por contenido inapropiado, esperando la decisión de un moderador. */
  enRevision: boolean
}

/** Lo que entrega la API. */
interface OfertaApi {
  id: string
  descripcion: string
  categoria: Categoria
  foto_url: string
  estado: string
  created_at: string
  expires_at: string
  vigente: boolean
  en_revision: boolean
}

const ESTADOS: readonly EstadoOferta[] = ['pendiente', 'aprobada', 'rechazada', 'oculta']

export function normalizar(o: OfertaApi): MiOferta {
  return {
    id: o.id,
    descripcion: o.descripcion,
    categoria: o.categoria,
    fotoUrl: o.foto_url,
    // Un estado desconocido se trata como pendiente: no promete nada.
    estado: (ESTADOS as readonly string[]).includes(o.estado)
      ? (o.estado as EstadoOferta)
      : 'pendiente',
    createdAt: o.created_at,
    expiresAt: o.expires_at,
    vigente: o.vigente,
    enRevision: o.en_revision,
  }
}

export async function obtenerMisOfertas(): Promise<MiOferta[]> {
  const lista = await pedirConSesion<OfertaApi[]>('/cuenta/ofertas', { cache: 'no-store' })
  return lista.map(normalizar)
}

// --- Pestañas ---------------------------------------------------------------

export type Pestana = 'revision' | 'publicadas' | 'no_publicadas'

export const PESTANAS: { valor: Pestana; texto: string }[] = [
  { valor: 'revision', texto: 'Pendientes' },
  { valor: 'publicadas', texto: 'En el mapa' },
  { valor: 'no_publicadas', texto: 'No visibles' },
]

/**
 * Una vencida (aún no purgada) ya no se puede mostrar: va a "No visibles",
 * esté aprobada o se haya quedado pendiente sin revisar.
 */
export function pestanaDe({ estado, vigente }: Pick<MiOferta, 'estado' | 'vigente'>): Pestana {
  if (!vigente) return 'no_publicadas'
  if (estado === 'pendiente') return 'revision'
  if (estado === 'aprobada') return 'publicadas'
  return 'no_publicadas'
}

/** Cuántas ofertas hay en cada pestaña. */
export function contarPorPestana(ofertas: MiOferta[]): Record<Pestana, number> {
  const cuenta: Record<Pestana, number> = { revision: 0, publicadas: 0, no_publicadas: 0 }
  for (const o of ofertas) cuenta[pestanaDe(o)]++
  return cuenta
}

/** La primera pestaña con ofertas, para abrir donde hay algo que ver. */
export function pestanaInicial(ofertas: MiOferta[]): Pestana {
  const cuenta = contarPorPestana(ofertas)
  return PESTANAS.find(({ valor }) => cuenta[valor] > 0)?.valor ?? 'revision'
}

/** Qué significa el estado para quien publicó. Sin motivo de rechazo (no se guarda). */
export function explicacionEstado(
  oferta: Pick<MiOferta, 'estado' | 'vigente' | 'enRevision'>,
): string {
  if (!oferta.vigente && oferta.estado !== 'rechazada') {
    return 'Ya cumplió sus 24 horas y dejó de mostrarse. Se borrará pronto.'
  }
  switch (oferta.estado) {
    case 'pendiente':
      return 'Un moderador la revisará antes de que aparezca en el mapa.'
    case 'aprobada':
      return 'Está en el mapa y en la lista.'
    case 'rechazada':
      return 'Un moderador no la aprobó. No aparece en el mapa.'
    case 'oculta':
      return oferta.enRevision
        ? 'Se ocultó por un reporte y un moderador la está revisando.'
        : 'Se ocultó por reportes de la comunidad.'
  }
}
