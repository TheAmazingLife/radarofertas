import { describe, expect, it } from 'vitest'
import { FotoDemasiadoPesada, PESO_MAXIMO, REDUCCIONES_MAXIMAS, comprimir } from './comprimir'

interface Llamada {
  ancho: number
  alto: number
  calidad: number
}

// Codificador falso: el peso lo decide la prueba; no necesita canvas.
function codificadorFalso(peso: (llamada: Llamada) => number) {
  const llamadas: Llamada[] = []
  const codificar = async (ancho: number, alto: number, calidad: number) => {
    const llamada = { ancho, alto, calidad }
    llamadas.push(llamada)
    return { size: peso(llamada) } as Blob
  }
  return { codificar, llamadas }
}

describe('comprimir', () => {
  it('usa el primer intento si ya cumple', async () => {
    const { codificar, llamadas } = codificadorFalso(() => 300 * 1024)
    const resultado = await comprimir(codificar, 1280, 960)
    expect(llamadas).toEqual([{ ancho: 1280, alto: 960, calidad: 0.8 }])
    expect(resultado).toMatchObject({ ancho: 1280, alto: 960, calidad: 0.8 })
  })

  it('acepta exactamente 500 KB', async () => {
    const { codificar, llamadas } = codificadorFalso(() => PESO_MAXIMO)
    const resultado = await comprimir(codificar, 1280, 960)
    expect(llamadas).toHaveLength(1)
    expect(resultado.archivo.size).toBe(PESO_MAXIMO)
  })

  it('baja la calidad de 0,8 a 0,5 en pasos de 0,1', async () => {
    const { codificar, llamadas } = codificadorFalso(({ calidad }) =>
      calidad > 0.5 ? PESO_MAXIMO + 1 : PESO_MAXIMO - 1,
    )
    const resultado = await comprimir(codificar, 1280, 960)
    expect(llamadas.map((l) => l.calidad)).toEqual([0.8, 0.7, 0.6, 0.5])
    expect(resultado.calidad).toBe(0.5)
    expect(resultado.ancho).toBe(1280)
  })

  it('en el piso de calidad reduce el tamaño en 15 % y vuelve a 0,8', async () => {
    const { codificar, llamadas } = codificadorFalso(({ ancho }) =>
      ancho === 1280 ? PESO_MAXIMO + 1 : PESO_MAXIMO - 1,
    )
    const resultado = await comprimir(codificar, 1280, 960)
    expect(llamadas).toHaveLength(5)
    expect(llamadas[4]).toEqual({ ancho: 1088, alto: 816, calidad: 0.8 })
    expect(resultado).toMatchObject({ ancho: 1088, alto: 816, calidad: 0.8 })
  })

  it('falla si se agotan los intentos y nunca entrega algo sobre el límite', async () => {
    const { codificar, llamadas } = codificadorFalso(() => PESO_MAXIMO + 1)
    await expect(comprimir(codificar, 1280, 960)).rejects.toBeInstanceOf(FotoDemasiadoPesada)
    expect(llamadas).toHaveLength((REDUCCIONES_MAXIMAS + 1) * 4)
  })
})
