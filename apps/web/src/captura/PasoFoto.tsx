import { useState } from 'react'
import type { FotoProcesada } from './tipos'

// Versión mínima del paso de foto, para integrar el contrato con la 003.
// Entrega una imagen fija generada en un canvas: nunca un archivo de la
// persona, que podría traer GPS (constitución III). Fuera de desarrollo no
// entrega nada. La reemplaza la historia 1 (tasks.md, fase 3).

interface Props {
  inicial?: FotoProcesada
  onConfirmar: (foto: FotoProcesada) => void
  onCancelar?: () => void
}

function fotoFija(): Promise<FotoProcesada | null> {
  const lienzo = document.createElement('canvas')
  lienzo.width = 640
  lienzo.height = 480
  const contexto = lienzo.getContext('2d')
  if (!contexto) return Promise.resolve(null)
  contexto.fillStyle = '#f4c20d'
  contexto.fillRect(0, 0, lienzo.width, lienzo.height)
  contexto.fillStyle = '#1a1a1a'
  contexto.font = '48px sans-serif'
  contexto.fillText('Foto de prueba', 150, 250)
  return new Promise((resolver) =>
    lienzo.toBlob(
      (archivo) =>
        resolver(
          archivo && { archivo, tipo: 'image/jpeg', ancho: lienzo.width, alto: lienzo.height },
        ),
      'image/jpeg',
      0.8,
    ),
  )
}

export function PasoFoto({ inicial, onConfirmar, onCancelar }: Props) {
  const [generando, setGenerando] = useState(false)

  async function usarFotoFija() {
    setGenerando(true)
    const foto = inicial ?? (await fotoFija())
    setGenerando(false)
    if (foto) onConfirmar(foto)
  }

  return (
    <section className="captura__paso">
      <h2 className="captura__titulo">Foto de la rebaja</h2>
      <p className="aviso captura__aviso">En construcción.</p>
      <div className="captura__relleno" />
      <div className="captura__acciones captura__acciones--columna">
        {import.meta.env.DEV && (
          <button className="boton" type="button" disabled={generando} onClick={usarFotoFija}>
            Usar una foto de prueba
          </button>
        )}
        {onCancelar && (
          <button className="captura__enlace" type="button" onClick={onCancelar}>
            Cancelar
          </button>
        )}
      </div>
    </section>
  )
}
