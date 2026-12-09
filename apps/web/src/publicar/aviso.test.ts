import { describe, expect, it } from 'vitest'
import { avisoAdvertencias, formatearHasta, textoSuspension } from './aviso'

describe('avisoAdvertencias', () => {
  it('no avisa con menos de 2 advertencias', () => {
    expect(avisoAdvertencias({ estado: 'activo', advertencias: 0 })).toBeNull()
    expect(avisoAdvertencias({ estado: 'activo', advertencias: 1 })).toBeNull()
    expect(avisoAdvertencias({ estado: 'activo' })).toBeNull()
  })

  it('con 2 advertencias avisa que una más suspende por 7 días (P-33)', () => {
    const texto = avisoAdvertencias({ estado: 'activo', advertencias: 2 })
    expect(texto).toContain('2 advertencias')
    expect(texto).toContain('7 días')
  })

  it('si ya está suspendida no repite el aviso de advertencias', () => {
    expect(avisoAdvertencias({ estado: 'suspendido', advertencias: 3 })).toBeNull()
  })
})

describe('textoSuspension', () => {
  it('muestra hasta cuándo, en la hora de Chile', () => {
    // 16-12-2026 15:30 UTC = 12:30 en Santiago (verano, UTC−3).
    const texto = textoSuspension({ suspendida_hasta: '2026-12-16T15:30:00Z' })
    expect(texto).toMatch(/^Tu cuenta no puede publicar ofertas hasta el 16 de diciembre/)
    expect(texto).toContain('12:30')
  })

  it('una suspensión sin plazo usa el texto general', () => {
    expect(textoSuspension({ suspendida_hasta: null })).toBe(
      'Tu cuenta está suspendida y no puede publicar ofertas.',
    )
  })
})

describe('formatearHasta', () => {
  it('incluye día, mes y hora', () => {
    expect(formatearHasta('2026-12-16T15:30:00Z')).toMatch(/16 de diciembre.*12:30/)
  })
})
