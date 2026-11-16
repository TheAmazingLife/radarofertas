import { useState } from 'react'
import { PasoFoto } from './PasoFoto'
import { PasoUbicacion } from './PasoUbicacion'
import type { CapturaOfertaProps, FotoProcesada } from './tipos'

const CAPTURA = 'mx-auto flex h-full min-h-0 w-full max-w-2xl flex-col'

/**
 * Captura de foto y ubicación (RF-1 y RF-2). Entrega el resultado por
 * `onListo` y no conserva nada después: el estado es de quien lo monta.
 * Contrato en specs/002-captura-foto-pin/contracts/captura.md.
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

  if (paso === 'ubicacion' && foto) {
    return (
      <div className={CAPTURA}>
        <PasoUbicacion
          inicial={inicial?.ubicacion}
          onConfirmar={(ubicacion) => onListo({ foto, ubicacion })}
          onVolver={() => setPaso('foto')}
        />
      </div>
    )
  }

  return (
    <div className={CAPTURA}>
      <PasoFoto
        inicial={foto ?? undefined}
        onConfirmar={(nueva) => {
          setFoto(nueva)
          setPaso('ubicacion')
        }}
        onCancelar={onCancelar}
      />
    </div>
  )
}
