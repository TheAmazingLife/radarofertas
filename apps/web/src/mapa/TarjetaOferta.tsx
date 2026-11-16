import { Clock, Navigation, X } from 'lucide-react'
import { PASTILLA, TARJETA } from '../ui/estilos'
import type { OfertaCercana } from './api'
import { formatearDistancia, formatearTiempoRestante } from './formato'

interface Props {
  oferta: OfertaCercana
  /** Desde la persona o, sin su ubicación, desde el centro predefinido. */
  distanciaM: number | null
  onCerrar: () => void
}

// Tarjeta de la oferta elegida en el mapa. Todavía no lleva a una ficha: RF-7
// queda para después de E3 (specs/005-mapa-lista/spec.md).
export default function TarjetaOferta({ oferta, distanciaM, onCerrar }: Props) {
  return (
    <article className={`${TARJETA} pointer-events-auto flex gap-space-sm p-space-sm shadow-xl`}>
      <img
        className="size-20 shrink-0 rounded-xl bg-surface-container object-cover"
        src={oferta.fotoUrl}
        alt=""
        width={80}
        height={80}
      />
      <div className="flex min-w-0 flex-1 flex-col gap-1.5">
        <p className="truncate text-label-md text-primary">{oferta.categoria.nombre}</p>
        <p className="line-clamp-2 text-title-md wrap-anywhere">{oferta.descripcion}</p>
        <p className="flex flex-wrap gap-1.5">
          {distanciaM !== null && (
            <span className={`${PASTILLA} bg-secondary-fixed text-on-secondary-fixed`}>
              <Navigation aria-hidden="true" size={12} />
              {formatearDistancia(distanciaM)}
            </span>
          )}
          <span className={`${PASTILLA} bg-tertiary-fixed text-on-tertiary-fixed`}>
            <Clock aria-hidden="true" size={12} />
            {formatearTiempoRestante(oferta.expiresAt)}
          </span>
        </p>
      </div>
      <button
        className="-mr-1 -mt-1 flex size-12 shrink-0 cursor-pointer items-center justify-center rounded-full text-on-surface-variant"
        type="button"
        onClick={onCerrar}
        aria-label="Cerrar"
      >
        <X aria-hidden="true" size={20} />
      </button>
    </article>
  )
}
