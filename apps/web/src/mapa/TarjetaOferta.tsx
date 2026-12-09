import { ArrowRight, Clock, Navigation, Route, X } from 'lucide-react'
import { Link } from 'react-router-dom'
import { enlaceNavegacion } from '../ficha/enlace'
import { iconoCategoria } from '../ui/categorias'
import { BOTON_PRIMARIO, BOTON_SECUNDARIO, PASTILLA, TARJETA } from '../ui/estilos'
import type { OfertaCercana } from './api'
import { clasesVigencia, formatearDistancia, formatearTiempoRestante } from './formato'

interface Props {
  oferta: OfertaCercana
  /** Desde la persona o, sin su ubicación, desde el centro predefinido. */
  distanciaM: number | null
  onCerrar: () => void
}

// Tarjeta de la oferta elegida en el mapa: foto, categoría, descripción,
// distancia y vigencia, con dos acciones: abrir la ficha (RF-7) o ir al local
// con la misma URL de navegación que la ficha (RF-7, enlace.ts).
// Entra con un desliz corto; si la persona pidió menos movimiento, tema.css
// anula la transición.
export default function TarjetaOferta({ oferta, distanciaM, onCerrar }: Props) {
  const Icono = iconoCategoria(oferta.categoria.icono_slug)
  const ahora = new Date()

  return (
    <article
      className={`${TARJETA} pointer-events-auto mx-auto w-full max-w-md overflow-hidden shadow-[0_18px_40px_-12px_rgba(15,29,20,0.45)] transition duration-200 ease-out starting:translate-y-4 starting:opacity-0`}
      aria-label={`Oferta: ${oferta.descripcion}`}
    >
      <div className="flex gap-space-md p-space-sm pr-0">
        <Link
          className="shrink-0 rounded-2xl"
          to={`/oferta/${oferta.id}`}
          tabIndex={-1}
          aria-hidden="true"
        >
          <img
            className="size-24 rounded-2xl bg-surface-container object-cover"
            src={oferta.fotoUrl}
            alt=""
            width={96}
            height={96}
          />
        </Link>
        <div className="flex min-w-0 flex-1 flex-col gap-1.5 py-0.5">
          <p className="flex items-center gap-1.5 text-label-md text-on-surface-variant">
            <Icono aria-hidden="true" size={14} className="shrink-0 text-oferta" />
            <span className="truncate">{oferta.categoria.nombre}</span>
          </p>
          <h2 className="line-clamp-2 font-display text-headline-sm wrap-anywhere">
            {oferta.descripcion}
          </h2>
          <p className="mt-auto flex flex-wrap gap-1.5">
            {distanciaM !== null && (
              <span className={`${PASTILLA} bg-primary text-on-primary shadow-none`}>
                <Navigation aria-hidden="true" size={12} />
                {formatearDistancia(distanciaM)}
              </span>
            )}
            <span className={`${PASTILLA} shadow-none ${clasesVigencia(oferta.expiresAt, ahora)}`}>
              <Clock aria-hidden="true" size={12} />
              {formatearTiempoRestante(oferta.expiresAt, ahora)}
            </span>
          </p>
        </div>
        <button
          className="-mt-1 flex size-12 shrink-0 cursor-pointer items-center justify-center self-start rounded-full text-on-surface-variant hover:bg-surface-container-low"
          type="button"
          onClick={onCerrar}
          aria-label="Cerrar"
        >
          <X aria-hidden="true" size={20} />
        </button>
      </div>

      <div className="grid grid-cols-2 gap-space-sm border-t border-outline-variant/50 p-space-sm">
        <a
          className={`${BOTON_SECUNDARIO} px-3`}
          href={enlaceNavegacion(oferta.lat, oferta.lon)}
          target="_blank"
          rel="noopener noreferrer"
        >
          <Route aria-hidden="true" size={18} />
          Cómo llegar
        </a>
        <Link className={`${BOTON_PRIMARIO} px-3`} to={`/oferta/${oferta.id}`}>
          Ver oferta
          <ArrowRight aria-hidden="true" size={18} />
        </Link>
      </div>
    </article>
  )
}
