// Ficha de detalle y ruta al local (especificación 007, RF-7).
// Decisiones en specs/007-ficha-detalle-ruta/research.md (D1 y D5 a D8).
//
// Se ve sin cuenta (ADR-003). No muestra ni pide datos de la cuenta que
// publicó (FR-008) y no usa la posición de la persona: "Ir al local" parte de
// las coordenadas de la oferta.
//
// "Reportar esta oferta" es de la especificación 008 (RF-9, research D10).

import { Info, Navigation, RefreshCw, Share2 } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { formatearTiempoRestante, formatearTiempoTranscurrido } from '../mapa/formato'
import { ErrorApi } from '../sesion/api'
import { iconoCategoria } from '../ui/categorias'
import { SimboloRadar } from '../ui/Marca'
import {
  AVISO,
  BOTON_ACENTO,
  BOTON_SECUNDARIO,
  ERROR,
  PAGINA,
} from '../ui/estilos'
import { obtenerOferta, type OfertaDetalle } from './api'
import { compartirEnlace, enlaceFicha, type ResultadoCompartir } from './compartir'
import { enlaceNavegacion } from './enlace'
import { haVencido } from './estado'
import Confirmar from './Confirmar'
import Reportar from './Reportar'
import { estaPorVencer, proporcionVigente } from './vigencia'

const ERROR_GENERICO = 'No pudimos cargar la oferta. Inténtalo de nuevo.'
const NO_DISPONIBLE = 'Esta oferta ya no está disponible.'
const UN_MINUTO_MS = 60 * 1000

const MENSAJE_COMPARTIR: Partial<Record<ResultadoCompartir, string>> = {
  copiado: 'Enlace copiado. Pégalo donde quieras compartirlo.',
  fallo: 'No pudimos compartir. Copia la dirección desde la barra del navegador.',
}

// Alto de la foto: generoso, sin tapar el texto en pantallas bajas.
const ALTO_FOTO = 'h-[min(52dvh,28rem)] min-h-60'

export default function Ficha() {
  const { id = '' } = useParams<{ id: string }>()
  const [oferta, setOferta] = useState<OfertaDetalle | null>(null)
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [noDisponible, setNoDisponible] = useState(false)
  const [fotoFalla, setFotoFalla] = useState(false)
  // La oferta se ocultó con el reporte de esta persona (008).
  const [ocultaPorReporte, setOcultaPorReporte] = useState(false)
  // Reloj de la pantalla: la vigencia avanza con la ficha abierta.
  const [ahora, setAhora] = useState(() => new Date())
  const [mensajeCompartir, setMensajeCompartir] = useState<string | null>(null)
  // Solo la respuesta de la última consulta cambia el estado.
  const ultimaSolicitud = useRef(0)

  const cargar = useCallback(
    async (mostrarCarga = true) => {
      const solicitud = ++ultimaSolicitud.current
      if (!id) {
        setNoDisponible(true)
        setCargando(false)
        return
      }
      if (mostrarCarga) {
        setCargando(true)
        setNoDisponible(false)
      }
      setError(null)
      try {
        const detalle = await obtenerOferta(id)
        if (solicitud !== ultimaSolicitud.current) return
        setAhora(new Date())
        if (haVencido(detalle.expiresAt)) {
          setOferta(null)
          setNoDisponible(true)
        } else {
          setOferta(detalle)
          setNoDisponible(false)
          setFotoFalla(false)
        }
      } catch (falla) {
        if (solicitud !== ultimaSolicitud.current) return
        if (falla instanceof ErrorApi && falla.codigo === 404) {
          setOferta(null)
          setNoDisponible(true)
        } else {
          setError(falla instanceof ErrorApi ? falla.message : ERROR_GENERICO)
        }
      } finally {
        if (solicitud === ultimaSolicitud.current) setCargando(false)
      }
    },
    [id],
  )

  useEffect(() => {
    void cargar()
  }, [cargar])

  // Al volver a la pestaña se consulta de nuevo, sin borrar lo que ya se ve
  // (FR-007; P-36, ADR-006).
  useEffect(() => {
    const alVolver = () => {
      if (document.visibilityState === 'visible') void cargar(false)
    }
    document.addEventListener('visibilitychange', alVolver)
    return () => document.removeEventListener('visibilitychange', alVolver)
  }, [cargar])

  useEffect(() => {
    const reloj = window.setInterval(() => setAhora(new Date()), UN_MINUTO_MS)
    return () => window.clearInterval(reloj)
  }, [])

  // El aviso de "Enlace copiado" se va solo.
  useEffect(() => {
    if (mensajeCompartir === null) return
    const espera = window.setTimeout(() => setMensajeCompartir(null), 3500)
    return () => window.clearTimeout(espera)
  }, [mensajeCompartir])

  async function compartir() {
    const resultado = await compartirEnlace(enlaceFicha(window.location.origin, id))
    setMensajeCompartir(MENSAJE_COMPARTIR[resultado] ?? null)
  }

  if (oferta === null && error !== null) {
    return (
      <section className={PAGINA}>
        <p className={ERROR} role="alert">
          {error}
        </p>
        <button className={BOTON_SECUNDARIO} type="button" onClick={() => void cargar()}>
          <RefreshCw aria-hidden="true" size={18} />
          Reintentar
        </button>
      </section>
    )
  }

  const vencida = oferta !== null && haVencido(oferta.expiresAt, ahora)

  if (noDisponible || vencida) {
    return <NoDisponible ocultaPorReporte={ocultaPorReporte} />
  }

  if (oferta === null) {
    return cargando ? <Esqueleto /> : <NoDisponible ocultaPorReporte={false} />
  }

  const Icono = iconoCategoria(oferta.categoria.icono_slug)
  const porVencer = estaPorVencer(oferta.expiresAt, ahora)
  const proporcion = proporcionVigente(oferta.createdAt, oferta.expiresAt, ahora)
  const restante = formatearTiempoRestante(oferta.expiresAt, ahora)

  return (
    <div className="flex min-h-full flex-col">
      <article className="mx-auto flex w-full max-w-2xl flex-1 flex-col">
        <div className={`relative ${ALTO_FOTO} w-full overflow-hidden bg-surface-container-high sm:rounded-b-3xl`}>
          {fotoFalla ? (
            <div className="flex h-full items-center justify-center text-on-surface-variant/60">
              <Icono aria-hidden="true" size={72} strokeWidth={1.5} />
            </div>
          ) : (
            <img
              className="h-full w-full object-cover"
              src={oferta.fotoUrl}
              alt=""
              onError={() => setFotoFalla(true)}
            />
          )}
          {/* Degradado para que la categoría se lea sobre cualquier foto. */}
          <div
            aria-hidden="true"
            className="pointer-events-none absolute inset-x-0 bottom-0 h-24 bg-gradient-to-t from-primary/70 to-transparent"
          />
          <p className="absolute bottom-space-md left-gutter inline-flex items-center gap-1.5 rounded-full bg-surface-container-lowest/95 py-1.5 pr-3 pl-2 text-label-lg text-on-surface shadow-sm">
            <span className="flex size-7 items-center justify-center rounded-full bg-primary text-primary-container">
              <Icono aria-hidden="true" size={16} />
            </span>
            {oferta.categoria.nombre}
          </p>
        </div>

        <div className="flex flex-col gap-space-lg px-gutter pt-space-lg pb-space-md">
          <h2 className="font-display text-headline-lg-mobile wrap-anywhere sm:text-headline-lg">
            {oferta.descripcion}
          </h2>

          <div className="flex flex-col gap-space-sm">
            <div className="flex items-baseline justify-between gap-space-sm">
              <p className="text-body-md text-on-surface-variant">
                Publicada {formatearTiempoTranscurrido(oferta.createdAt, ahora)}
              </p>
              <p
                className={`font-display text-title-lg ${porVencer ? 'text-error' : 'text-on-tertiary-fixed-variant'}`}
              >
                {restante}
              </p>
            </div>
            <div
              className="h-2.5 w-full overflow-hidden rounded-full bg-surface-container-high"
              role="meter"
              aria-label="Vigencia restante de la oferta"
              aria-valuemin={0}
              aria-valuemax={100}
              aria-valuenow={Math.round(proporcion * 100)}
              aria-valuetext={restante}
            >
              <div
                className={`h-full rounded-full transition-[width] duration-500 ${porVencer ? 'bg-error' : 'bg-tertiary-fixed-dim'}`}
                style={{ width: `${proporcion * 100}%` }}
              />
            </div>
          </div>

          <p className="flex items-start gap-2 text-body-md text-on-surface-variant">
            <Info aria-hidden="true" size={16} className="mt-0.5 shrink-0" />
            La disponibilidad no está garantizada.
          </p>

          <Confirmar ofertaId={oferta.id} />

          <Reportar
            ofertaId={oferta.id}
            onOculta={() => {
              setOcultaPorReporte(true)
              setNoDisponible(true)
            }}
          />
        </div>
      </article>

      {/* Barra de acciones, fija al pie de la pantalla mientras se desplaza. */}
      <div className="sticky bottom-0 z-10 border-t border-outline-variant/50 bg-surface-bright/95 pb-[env(safe-area-inset-bottom)] backdrop-blur">
        <p className="sr-only" role="status" aria-live="polite">
          {mensajeCompartir}
        </p>
        {mensajeCompartir && (
          <p
            aria-hidden="true"
            className="mx-auto max-w-2xl px-gutter pt-space-sm text-center text-label-lg text-on-surface"
          >
            {mensajeCompartir}
          </p>
        )}
        <div className="mx-auto flex max-w-2xl gap-space-sm px-gutter py-space-sm">
          <a
            className={`${BOTON_ACENTO} min-h-14 flex-1`}
            href={enlaceNavegacion(oferta.lat, oferta.lon)}
            target="_blank"
            rel="noreferrer"
          >
            <Navigation aria-hidden="true" size={20} />
            Ir al local
          </a>
          <button
            className={`${BOTON_SECUNDARIO} min-h-14`}
            type="button"
            onClick={() => void compartir()}
          >
            <Share2 aria-hidden="true" size={20} />
            Compartir
          </button>
        </div>
      </div>
    </div>
  )
}

function NoDisponible({ ocultaPorReporte }: { ocultaPorReporte: boolean }) {
  return (
    <section className={`${PAGINA} items-center pt-space-xl text-center`}>
      <SimboloRadar tamano={72} className="opacity-90" />
      {ocultaPorReporte && (
        <p className={AVISO} role="status">
          Gracias. Tu reporte quedó registrado y la oferta dejó de mostrarse.
        </p>
      )}
      <h2 className="text-headline-md">{NO_DISPONIBLE}</h2>
      <p className="text-body-lg text-on-surface-variant">
        Cada oferta dura 24 horas como máximo.
      </p>
      <Link className={`${BOTON_SECUNDARIO} w-full`} to="/lista">
        Ver otras ofertas cerca
      </Link>
    </section>
  )
}

function Esqueleto() {
  return (
    <div className="mx-auto w-full max-w-2xl" role="status" aria-label="Cargando la oferta">
      <div className={`${ALTO_FOTO} w-full animate-pulse bg-surface-container-high sm:rounded-b-3xl`} />
      <div className="flex animate-pulse flex-col gap-space-md px-gutter pt-space-lg">
        <div className="h-7 w-4/5 rounded-full bg-surface-container-high" />
        <div className="h-7 w-3/5 rounded-full bg-surface-container-high" />
        <div className="mt-space-sm h-2.5 w-full rounded-full bg-surface-container-high" />
        <div className="h-4 w-1/2 rounded-full bg-surface-container" />
      </div>
    </div>
  )
}
