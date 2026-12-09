import { Clock, Navigation, Plus, RefreshCw, Search, X } from 'lucide-react'
import { useDeferredValue, useMemo, useState, type ReactNode } from 'react'
import { Link } from 'react-router-dom'
import type { OfertaCercana } from '../mapa/api'
import BarraFiltros from '../mapa/BarraFiltros'
import ChipUbicacion from '../mapa/ChipUbicacion'
import { filtrarOfertas, radioSiguiente } from '../mapa/filtros'
import { clasesVigencia, formatearDistancia, formatearTiempoRestante } from '../mapa/formato'
import { distanciaM } from '../mapa/haversine'
import { useFiltros } from '../mapa/useFiltros'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'
import { iconoCategoria } from '../ui/categorias'
import { SimboloRadar } from '../ui/Marca'
import {
  BOTON_ACENTO,
  BOTON_SECUNDARIO,
  BOTON_TEXTO,
  ERROR,
  PASTILLA,
  TARJETA,
} from '../ui/estilos'

// Lista de ofertas ordenada por cercanía (RF-5). Se ve sin cuenta (ADR-003).
// La distancia que se muestra y el orden salen de Haversine en el cliente
// (P-40), medidos desde la persona o, sin su ubicación, desde el centro
// predefinido (RF-5 FA-1). Comparte el radio y la categoría con el mapa
// (RF-6) y suma una búsqueda por texto en la descripción (RF-12).
export default function Lista() {
  const { radioKm, categoria, elegirRadio, elegirCategoria } = useFiltros()
  const { origen, esCentroPorDefecto, ofertas, cargando, error, recargar } =
    useOfertasCercanas(radioKm)
  const [busqueda, setBusqueda] = useState('')
  // Filtrar no debe trabar la escritura en el campo.
  const busquedaDiferida = useDeferredValue(busqueda)

  // Primero los filtros (RF-6, RF-12) y después el orden por cercanía (RF-5).
  const visibles = useMemo(() => {
    if (!origen) return []
    return filtrarOfertas(ofertas, {
      categoriaId: categoria?.id ?? null,
      texto: busquedaDiferida,
    })
      .map((oferta) => ({ oferta, distancia: distanciaM(origen, oferta) }))
      .sort((a, b) => a.distancia - b.distancia)
  }, [ofertas, origen, categoria, busquedaDiferida])

  const ahora = new Date()
  // Antes de saber desde dónde medir tampoco hay nada que mostrar.
  const esperando = cargando || (!origen && !error)
  const hayFiltros = categoria !== null || busqueda.trim() !== ''
  const sinOfertas = !esperando && !error && ofertas.length === 0
  const sinCoincidencias = !esperando && !error && ofertas.length > 0 && visibles.length === 0
  const ampliarA = radioSiguiente(radioKm)

  const quitarFiltros = () => {
    setBusqueda('')
    elegirCategoria(null)
  }

  return (
    <div className="mx-auto flex w-full max-w-2xl flex-col gap-space-sm pb-space-lg">
      {/* Búsqueda y filtros quedan a mano al desplazarse. */}
      <div className="sticky top-0 z-10 flex flex-col gap-1 bg-surface/95 pt-space-sm backdrop-blur">
        <div className="px-3">
          <label className="relative block">
            <span className="sr-only">Buscar en las descripciones</span>
            <Search
              aria-hidden="true"
              size={20}
              className="pointer-events-none absolute left-4 top-1/2 -translate-y-1/2 text-on-surface-variant"
            />
            <input
              className="min-h-12 w-full rounded-full border border-outline-variant bg-surface-container-lowest py-3 pl-12 pr-12 text-body-lg text-on-surface placeholder:text-on-surface-variant/70 focus:border-primary focus:outline-3 focus:outline-primary-container [&::-webkit-search-cancel-button]:hidden"
              type="search"
              inputMode="search"
              enterKeyHint="search"
              autoComplete="off"
              placeholder="Buscar: leche, pan, detergente…"
              value={busqueda}
              onChange={(evento) => setBusqueda(evento.target.value)}
            />
            {busqueda !== '' && (
              <button
                className="absolute right-0 top-1/2 flex size-12 -translate-y-1/2 cursor-pointer items-center justify-center rounded-full text-on-surface-variant"
                type="button"
                onClick={() => setBusqueda('')}
                aria-label="Borrar la búsqueda"
              >
                <X aria-hidden="true" size={18} />
              </button>
            )}
          </label>
        </div>
        <BarraFiltros ofertas={ofertas} />
      </div>

      <div className="flex flex-col gap-space-sm px-3">
        <div className="flex items-center justify-between gap-space-sm">
          <p className="flex min-w-0 items-baseline gap-1.5 pl-1" role="status">
            {esperando ? (
              <span className="text-body-md text-on-surface-variant">Buscando ofertas…</span>
            ) : (
              <>
                <span className="font-display text-headline-sm">{visibles.length}</span>
                <span className="truncate text-body-md text-on-surface-variant">
                  {visibles.length === 1 ? 'oferta' : 'ofertas'} a {radioKm} km o menos
                </span>
              </>
            )}
          </p>
          <button
            className={`${BOTON_TEXTO} shrink-0`}
            type="button"
            onClick={recargar}
            disabled={cargando}
          >
            <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={18} />
            Recargar
          </button>
        </div>

        {esCentroPorDefecto && <ChipUbicacion />}

        {error && (
          <p className={ERROR} role="alert">
            {error}
          </p>
        )}

        {esperando && visibles.length === 0 ? (
          <Esqueletos />
        ) : sinOfertas ? (
          <EstadoVacio
            titulo={`No hay ofertas a ${radioKm} km`}
            texto="Todavía nadie publica rebajas por aquí. Amplía el radio o sé la primera persona en publicar una."
          >
            {ampliarA !== null && (
              <button
                className={BOTON_SECUNDARIO}
                type="button"
                onClick={() => elegirRadio(ampliarA)}
              >
                Ampliar a {ampliarA} km
              </button>
            )}
            <Link className={BOTON_ACENTO} to="/publicar">
              <Plus aria-hidden="true" size={20} />
              Publicar una oferta
            </Link>
          </EstadoVacio>
        ) : sinCoincidencias ? (
          <EstadoVacio
            titulo="Nada coincide"
            texto={
              busquedaDiferida.trim() !== ''
                ? `Ninguna oferta a ${radioKm} km menciona «${busquedaDiferida.trim()}».`
                : `Ninguna oferta de ${categoria?.nombre ?? 'esa categoría'} a ${radioKm} km.`
            }
          >
            {hayFiltros && (
              <button className={BOTON_SECUNDARIO} type="button" onClick={quitarFiltros}>
                Quitar filtros
              </button>
            )}
            {ampliarA !== null && (
              <button
                className={BOTON_SECUNDARIO}
                type="button"
                onClick={() => elegirRadio(ampliarA)}
              >
                Ampliar a {ampliarA} km
              </button>
            )}
          </EstadoVacio>
        ) : (
          <ul
            className={`flex flex-col gap-space-sm transition-opacity ${cargando ? 'opacity-60' : ''}`}
            aria-busy={cargando}
          >
            {visibles.map(({ oferta, distancia }) => (
              <FilaOferta key={oferta.id} oferta={oferta} distancia={distancia} ahora={ahora} />
            ))}
          </ul>
        )}

        {!esperando && !error && visibles.length > 0 && (
          <div className="mt-space-sm flex flex-col items-center gap-space-sm rounded-3xl bg-primary p-space-lg text-center text-on-primary">
            <p className="font-display text-headline-sm text-white">¿Viste una rebaja cerca?</p>
            <p className="text-body-md text-on-primary/80">
              Publícala para que otras personas la encuentren.
            </p>
            <Link className={BOTON_ACENTO} to="/publicar">
              <Plus aria-hidden="true" size={20} />
              Publicar una oferta
            </Link>
          </div>
        )}
      </div>
    </div>
  )
}

interface FilaProps {
  oferta: OfertaCercana
  distancia: number
  ahora: Date
}

/** Una oferta de la lista: foto a la izquierda, descripción y datos a la derecha. */
function FilaOferta({ oferta, distancia, ahora }: FilaProps) {
  const Icono = iconoCategoria(oferta.categoria.icono_slug)
  return (
    <li className={`${TARJETA} overflow-hidden [content-visibility:auto] [contain-intrinsic-size:auto_8rem]`}>
      <Link
        className="flex gap-space-md p-space-sm transition active:bg-surface-container-low"
        to={`/oferta/${oferta.id}`}
      >
        <img
          className="size-24 shrink-0 rounded-2xl bg-surface-container object-cover sm:size-28"
          src={oferta.fotoUrl}
          alt=""
          width={112}
          height={112}
          loading="lazy"
          decoding="async"
        />
        <div className="flex min-w-0 flex-1 flex-col gap-1.5 py-0.5 pr-1">
          <p className="flex items-center gap-1.5 text-label-md text-on-surface-variant">
            <Icono aria-hidden="true" size={14} className="shrink-0 text-oferta" />
            <span className="truncate">{oferta.categoria.nombre}</span>
          </p>
          <h2 className="line-clamp-2 font-display text-headline-sm wrap-anywhere">
            {oferta.descripcion}
          </h2>
          <p className="mt-auto flex flex-wrap gap-1.5">
            <span className={`${PASTILLA} bg-primary text-on-primary shadow-none`}>
              <Navigation aria-hidden="true" size={12} />
              {formatearDistancia(distancia)}
            </span>
            <span className={`${PASTILLA} shadow-none ${clasesVigencia(oferta.expiresAt, ahora)}`}>
              <Clock aria-hidden="true" size={12} />
              {formatearTiempoRestante(oferta.expiresAt, ahora)}
            </span>
          </p>
        </div>
      </Link>
    </li>
  )
}

/** Tarjetas grises con la forma de una fila mientras llega la consulta. */
function Esqueletos() {
  return (
    <ul className="flex flex-col gap-space-sm" aria-hidden="true">
      {[0, 1, 2, 3].map((indice) => (
        <li key={indice} className={`${TARJETA} flex gap-space-md p-space-sm`}>
          <div className="size-24 shrink-0 animate-pulse rounded-2xl bg-surface-container sm:size-28" />
          <div className="flex flex-1 flex-col gap-2 py-1">
            <div className="h-3 w-20 animate-pulse rounded-full bg-surface-container" />
            <div className="h-5 w-11/12 animate-pulse rounded-full bg-surface-container" />
            <div className="h-5 w-2/3 animate-pulse rounded-full bg-surface-container" />
            <div className="mt-auto flex gap-1.5">
              <div className="h-6 w-16 animate-pulse rounded-full bg-surface-container" />
              <div className="h-6 w-24 animate-pulse rounded-full bg-surface-container" />
            </div>
          </div>
        </li>
      ))}
    </ul>
  )
}

interface EstadoVacioProps {
  titulo: string
  texto: string
  children?: ReactNode
}

/** Lista vacía: no debe parecer una falla (RF-4 EX-1). */
function EstadoVacio({ titulo, texto, children }: EstadoVacioProps) {
  return (
    <div className="flex flex-col items-center gap-space-sm px-space-md py-space-xl text-center">
      <SimboloRadar tamano={72} animada />
      <p className="mt-space-sm font-display text-headline-md">{titulo}</p>
      <p className="max-w-xs text-body-md text-on-surface-variant">{texto}</p>
      <div className="mt-space-sm flex flex-wrap justify-center gap-space-sm">{children}</div>
    </div>
  )
}
