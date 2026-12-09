import { LocateOff, X } from 'lucide-react'
import { useId, useState } from 'react'
import { BOTON_TEXTO } from '../ui/estilos'

interface Props {
  /** Sobre el mapa lleva sombra para despegarse de las teselas. */
  flotante?: boolean
}

/**
 * Sin permiso de ubicación se explora desde el centro predefinido (RF-4,
 * RF-5 FA-1). En vez de un aviso largo, un chip compacto que se toca para
 * leer la explicación o se descarta.
 */
export default function ChipUbicacion({ flotante = false }: Props) {
  const [abierto, setAbierto] = useState(false)
  const [descartado, setDescartado] = useState(false)
  const idDetalle = useId()

  if (descartado) return null

  const sombra = flotante ? 'shadow-[0_2px_10px_rgba(15,29,20,0.16)]' : ''

  return (
    <div className="pointer-events-auto flex max-w-full flex-col items-start gap-1.5">
      <button
        className="group flex min-h-12 min-w-0 max-w-full cursor-pointer items-center outline-none"
        type="button"
        aria-expanded={abierto}
        aria-controls={idDetalle}
        onClick={() => setAbierto((valor) => !valor)}
      >
        <span
          className={`inline-flex h-9 min-w-0 items-center gap-1.5 rounded-full bg-tertiary-fixed px-3 text-label-md text-on-tertiary-fixed ring-1 ring-tertiary-fixed-dim group-focus-visible:outline-3 group-focus-visible:outline-offset-2 group-focus-visible:outline-primary-container ${sombra}`}
        >
          <LocateOff aria-hidden="true" size={14} className="shrink-0" />
          <span className="truncate">Desde Plaza de la Independencia</span>
        </span>
      </button>
      {abierto && (
        <div
          id={idDetalle}
          className={`max-w-xs rounded-2xl bg-surface-container-lowest p-space-sm pl-space-md text-body-md text-on-surface-variant ring-1 ring-outline-variant/60 transition duration-150 starting:-translate-y-1 starting:opacity-0 ${sombra}`}
        >
          <p>
            No tenemos tu ubicación: las ofertas y las distancias se miden desde la Plaza de
            la Independencia. Para usar la tuya, permite el acceso a la ubicación en el
            navegador y vuelve a abrir la página.
          </p>
          <div className="mt-1 flex justify-end">
            <button
              className={BOTON_TEXTO}
              type="button"
              onClick={() => setDescartado(true)}
            >
              <X aria-hidden="true" size={16} />
              Entendido
            </button>
          </div>
        </div>
      )}
    </div>
  )
}
