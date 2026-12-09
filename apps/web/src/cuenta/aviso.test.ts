import { describe, expect, it } from 'vitest'
import { ESTADO_CUENTA_ELIMINADA, vieneDeUnaBaja } from './aviso'

describe('vieneDeUnaBaja', () => {
  it('reconoce el estado que deja la baja', () => {
    expect(vieneDeUnaBaja(ESTADO_CUENTA_ELIMINADA)).toBe(true)
  })

  it.each([null, undefined, {}, { desde: '/publicar' }, { cuentaEliminada: 'si' }, 'cuentaEliminada'])(
    'no muestra el aviso con %j',
    (estado) => {
      expect(vieneDeUnaBaja(estado)).toBe(false)
    },
  )
})
