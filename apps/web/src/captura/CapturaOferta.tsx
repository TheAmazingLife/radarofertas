import { useState } from 'react'
import { PasoFoto } from './PasoFoto'
import { PasoUbicacion } from './PasoUbicacion'
import type { NavegacionPasos, PasoPublicar } from './PlantillaPaso'
import type { CapturaOfertaProps, FotoProcesada } from './tipos'

/**
 * Captura de foto y ubicación (RF-1 y RF-2). Entrega el resultado por
 * `onListo` y no conserva nada después: el estado es de quien lo monta.
 * Contrato en specs/002-captura-foto-pin/contracts/captura.md.
 *
 * Con una captura previa completa (`inicial` con foto y ubicación), el paso
 * "Detalles" del indicador vuelve con lo que haya; y confirmar otra foto
 * vuelve directo, con el mismo pin.
 */
export function CapturaOferta({
  onListo,
  inicial,
  pasoInicial = 'foto',
  onCancelar,
}: CapturaOfertaProps) {
  const [foto, setFoto] = useState<FotoProcesada | null>(inicial?.foto ?? null)
  // Sin foto no se puede partir en la ubicación: onListo nunca va a medias.
  const [paso, setPaso] = useState<'foto' | 'ubicacion'>(
    pasoInicial === 'ubicacion' && inicial?.foto ? 'ubicacion' : 'foto',
  )
  const ubicacionPrevia = inicial?.ubicacion

  const completos: PasoPublicar[] = []
  if (foto) completos.push('foto')
  if (ubicacionPrevia) completos.push('ubicacion')
  if (foto && ubicacionPrevia) completos.push('detalles')

  const navegacion: NavegacionPasos = {
    actual: paso === 'ubicacion' && foto ? 'ubicacion' : 'foto',
    completos,
    onIr: (destino) => {
      if (destino === 'detalles') {
        if (foto && ubicacionPrevia) onListo({ foto, ubicacion: ubicacionPrevia })
      } else {
        setPaso(destino)
      }
    },
    onSalir: onCancelar,
  }

  if (paso === 'ubicacion' && foto) {
    return (
      <PasoUbicacion
        inicial={ubicacionPrevia}
        navegacion={navegacion}
        onConfirmar={(ubicacion) => onListo({ foto, ubicacion })}
      />
    )
  }

  return (
    <PasoFoto
      inicial={foto ?? undefined}
      navegacion={navegacion}
      onConfirmar={(nueva) => {
        setFoto(nueva)
        // Si el local ya estaba marcado, cambiar la foto no obliga a
        // confirmar el pin otra vez.
        if (ubicacionPrevia) {
          onListo({ foto: nueva, ubicacion: ubicacionPrevia })
        } else {
          setPaso('ubicacion')
        }
      }}
    />
  )
}
