import { describe, expect, it } from 'vitest'
import {
  contarPorPestana,
  explicacionEstado,
  normalizar,
  pestanaDe,
  pestanaInicial,
  type MiOferta,
} from './publicaciones'

const BASE = {
  id: 'a',
  descripcion: 'Pan 2x1',
  categoria: { id: 1, nombre: 'Panadería', icono_slug: 'panaderia' },
  foto_url: 'http://x/f.webp',
  created_at: '2026-12-09T10:00:00Z',
  expires_at: '2026-12-10T10:00:00Z',
  vigente: true,
  en_revision: false,
}

function oferta(estado: MiOferta['estado']): MiOferta {
  return normalizar({ ...BASE, estado })
}

describe('mis publicaciones', () => {
  it('normaliza la respuesta de la API', () => {
    expect(normalizar({ ...BASE, estado: 'aprobada' })).toEqual({
      id: 'a',
      descripcion: 'Pan 2x1',
      categoria: BASE.categoria,
      fotoUrl: 'http://x/f.webp',
      estado: 'aprobada',
      createdAt: BASE.created_at,
      expiresAt: BASE.expires_at,
      vigente: true,
      enRevision: false,
    })
  })

  it('un estado desconocido se muestra como pendiente', () => {
    expect(normalizar({ ...BASE, estado: 'otra-cosa' }).estado).toBe('pendiente')
  })

  it('reparte los estados en tres pestañas', () => {
    expect(pestanaDe({ estado: 'pendiente', vigente: true })).toBe('revision')
    expect(pestanaDe({ estado: 'aprobada', vigente: true })).toBe('publicadas')
    expect(pestanaDe({ estado: 'rechazada', vigente: true })).toBe('no_publicadas')
    expect(pestanaDe({ estado: 'oculta', vigente: true })).toBe('no_publicadas')
  })

  it('una aprobada vencida sale del mapa y va a No visibles', () => {
    expect(pestanaDe({ estado: 'aprobada', vigente: false })).toBe('no_publicadas')
    expect(pestanaDe({ estado: 'pendiente', vigente: false })).toBe('no_publicadas')
  })

  it('cuenta por pestaña y abre en la primera con ofertas', () => {
    const lista = [oferta('aprobada'), oferta('oculta'), oferta('rechazada')]
    expect(contarPorPestana(lista)).toEqual({ revision: 0, publicadas: 1, no_publicadas: 2 })
    expect(pestanaInicial(lista)).toBe('publicadas')
    expect(pestanaInicial([])).toBe('revision')
  })

  it('explica cada estado sin inventar un motivo de rechazo', () => {
    const base = { vigente: true, enRevision: false }
    expect(explicacionEstado({ ...base, estado: 'rechazada' })).not.toMatch(/porque/)
    expect(explicacionEstado({ ...base, estado: 'pendiente' })).toMatch(/moderador/)
  })

  it('distingue la oculta en revisión y la vencida aún no purgada', () => {
    expect(explicacionEstado({ estado: 'oculta', vigente: true, enRevision: true })).toMatch(
      /revisando/,
    )
    expect(explicacionEstado({ estado: 'aprobada', vigente: false, enRevision: false })).toMatch(
      /24 horas/,
    )
  })

  it('lee vigente y en_revision de la API', () => {
    const o = normalizar({ ...BASE, estado: 'oculta', vigente: false, en_revision: true })
    expect(o.vigente).toBe(false)
    expect(o.enRevision).toBe(true)
  })
})
