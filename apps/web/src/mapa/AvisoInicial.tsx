// Aviso de la primera visita al mapa (lógica en primeraVisita.ts).
//
// Es un <dialog> modal, como la hoja de Reportar: el navegador atrapa el foco,
// Escape lo cierra y queda sobre las capas de Leaflet. La X, Escape o un toque
// en el fondo lo cierran; la casilla decide si vuelve a salir.

import { Sprout, X } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { cerrarAviso, debeMostrarAviso } from './primeraVisita'

const DIALOGO =
  'm-auto w-[calc(100%-2*var(--spacing-gutter))] max-w-sm rounded-3xl bg-surface-container-lowest p-0 text-on-surface shadow-[0_1px_2px_rgba(15,29,20,0.06),0_24px_48px_-16px_rgba(15,29,20,0.4)] transition duration-200 ease-out starting:scale-95 starting:opacity-0 backdrop:bg-primary/55'

export default function AvisoInicial() {
  const id = useId()
  const dialogo = useRef<HTMLDialogElement>(null)
  const [noVolverAMostrar, setNoVolverAMostrar] = useState(false)
  // La casilla se lee al cerrar, desde el evento nativo.
  const marcada = useRef(false)
  marcada.current = noVolverAMostrar

  useEffect(() => {
    const elemento = dialogo.current
    if (elemento && !elemento.open && debeMostrarAviso()) elemento.showModal()
  }, [])

  const cerrar = () => dialogo.current?.close()

  return (
    <dialog
      ref={dialogo}
      className={DIALOGO}
      aria-labelledby={`${id}-titulo`}
      aria-describedby={`${id}-texto`}
      onClose={() => cerrarAviso(marcada.current)}
      // Un toque en el fondo oscuro (fuera de la tarjeta) lo cierra.
      onClick={(evento) => {
        if (evento.target === evento.currentTarget) cerrar()
      }}
    >
      <div className="flex flex-col gap-space-md p-space-md">
        <div className="flex items-start justify-between gap-space-sm">
          <div className="flex items-center gap-space-sm pt-1">
            <span
              aria-hidden="true"
              className="flex size-12 shrink-0 items-center justify-center rounded-2xl bg-primary-container text-on-primary-container"
            >
              <Sprout size={24} />
            </span>
            <h2 className="font-display text-title-lg" id={`${id}-titulo`}>
              RadarOfertas está empezando
            </h2>
          </div>
          <button
            className="-mt-1 -mr-2 flex size-12 shrink-0 cursor-pointer items-center justify-center rounded-full text-on-surface-variant hover:bg-surface-container"
            type="button"
            aria-label="Cerrar"
            onClick={cerrar}
          >
            <X aria-hidden="true" size={22} />
          </button>
        </div>

        <p className="text-body-lg text-on-surface-variant" id={`${id}-texto`}>
          Es posible que aún encuentres pocas ofertas en tu zona, ya que RadarOfertas está en sus
          primeras etapas y depende de la participación de la comunidad. ¡Te invitamos a compartir
          las ofertas que encuentres cerca de ti y ayudar a otras personas a ahorrar!
        </p>

        <label className="flex min-h-12 cursor-pointer items-center gap-3 rounded-2xl bg-surface-container-low px-4 py-3 text-body-md">
          <input
            className="size-6 shrink-0 accent-primary"
            type="checkbox"
            checked={noVolverAMostrar}
            onChange={(e) => setNoVolverAMostrar(e.target.checked)}
          />
          No volver a mostrar
        </label>
      </div>
    </dialog>
  )
}
