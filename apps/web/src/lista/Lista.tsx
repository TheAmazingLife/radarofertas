import { Clock, Navigation, Plus, RefreshCw } from 'lucide-react'
import { useMemo } from 'react'
import { Link } from 'react-router-dom'
import { formatearDistancia, formatearTiempoRestante } from '../mapa/formato'
import { distanciaM } from '../mapa/haversine'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'
import {
  AVISO,
  BOTON_PRIMARIO,
  BOTON_SECUNDARIO,
  ENLACE,
  ERROR,
  PASTILLA,
  TARJETA,
} from '../ui/estilos'

const UNA_HORA_MS = 60 * 60 * 1000

/** La vigencia se destaca cuando queda menos de una hora. */
function clasesVigencia(expiresAt: string, ahora: Date): string {
  const porVencer = new Date(expiresAt).getTime() - ahora.getTime() < UNA_HORA_MS
  return porVencer
    ? 'bg-error-container text-on-error-container'
    : 'bg-tertiary-fixed text-on-tertiary-fixed'
}

// Lista de ofertas ordenada por cercanía (RF-5). Se ve sin cuenta (ADR-003).
// La distancia que se muestra y el orden salen de Haversine en el cliente
// (P-40), medidos desde la persona o, sin su ubicación, desde el centro
// predefinido (RF-5 FA-1).
export default function Lista() {
  const { origen, esCentroPorDefecto, radioKm, ofertas, cargando, error, recargar } =
    useOfertasCercanas()

  const ordenadas = useMemo(() => {
    if (!origen) return []
    return ofertas
      .map((oferta) => ({ oferta, distancia: distanciaM(origen, oferta) }))
      .sort((a, b) => a.distancia - b.distancia)
  }, [ofertas, origen])

  const ahora = new Date()
  const sinOfertas = !cargando && !error && ordenadas.length === 0

  return (
    <div className="mx-auto flex w-full max-w-2xl flex-col gap-space-md p-gutter">
      <div className="flex items-center justify-between gap-space-sm rounded-xl bg-surface-container-low p-space-sm pl-space-md">
        <p className="flex items-baseline gap-1.5" role="status">
          {cargando ? (
            <span className="text-body-md text-on-surface-variant">Cargando ofertas…</span>
          ) : (
            <>
              <span className="text-title-md font-bold">{ordenadas.length}</span>
              <span className="text-body-md text-on-surface-variant">
                {ordenadas.length === 1 ? 'oferta' : 'ofertas'} a {radioKm} km o menos
              </span>
            </>
          )}
        </p>
        <button className={BOTON_SECUNDARIO} type="button" onClick={recargar} disabled={cargando}>
          <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={18} />
          Recargar
        </button>
      </div>

      {esCentroPorDefecto && (
        <p className={AVISO}>
          No tenemos tu ubicación: las distancias se miden desde la Plaza de la Independencia.
        </p>
      )}

      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}

      {sinOfertas && (
        <p className={AVISO}>
          No hay ofertas cerca.{' '}
          <Link className={ENLACE} to="/publicar">
            Publica una
          </Link>
          .
        </p>
      )}

      <ul className="flex flex-col gap-space-md">
        {ordenadas.map(({ oferta, distancia }) => (
          <li key={oferta.id} className={`${TARJETA} overflow-hidden`}>
            <Link
              className="block"
              to={`/oferta/${oferta.id}`}
              aria-label={`Ver la oferta: ${oferta.descripcion}`}
            >
              <div className="relative h-44 bg-surface-container">
                <img
                  className="size-full object-cover"
                  src={oferta.fotoUrl}
                  alt={oferta.descripcion}
                  loading="lazy"
                />
                <span
                  className={`${PASTILLA} absolute left-2.5 top-2.5 max-w-[60%] bg-surface-container-lowest text-on-surface`}
                >
                  <span className="truncate">{oferta.categoria.nombre}</span>
                </span>
                <span
                  className={`${PASTILLA} absolute right-2.5 top-2.5 ${clasesVigencia(oferta.expiresAt, ahora)}`}
                >
                  <Clock aria-hidden="true" size={13} />
                  {formatearTiempoRestante(oferta.expiresAt, ahora)}
                </span>
                <span
                  className={`${PASTILLA} absolute bottom-2.5 left-2.5 bg-primary text-on-primary shadow-md`}
                >
                  <Navigation aria-hidden="true" size={13} />
                  {formatearDistancia(distancia)}
                </span>
              </div>
              <p className="p-space-md text-headline-sm wrap-anywhere">
                {oferta.descripcion}
              </p>
            </Link>
          </li>
        ))}
      </ul>

      {!cargando && !error && ordenadas.length > 0 && (
        <div className="flex flex-col items-center gap-space-sm rounded-2xl bg-surface-container-low p-space-md text-center">
          <p className="text-headline-sm">¿Viste una rebaja cerca?</p>
          <p className="text-body-md text-on-surface-variant">
            Publícala para que otras personas la encuentren.
          </p>
          <Link className={BOTON_PRIMARIO} to="/publicar">
            <Plus aria-hidden="true" size={20} />
            Publicar una oferta
          </Link>
        </div>
      )}
    </div>
  )
}
