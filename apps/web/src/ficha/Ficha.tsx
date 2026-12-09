// Ficha de detalle y ruta al local (especificación 007, RF-7).
// Decisiones en specs/007-ficha-detalle-ruta/research.md (D1 y D5 a D8).
//
// Se ve sin cuenta (ADR-003). No muestra ni pide datos de la cuenta que
// publicó (FR-008) y no usa la posición de la persona: "Ir al local" parte de
// las coordenadas de la oferta.
//
// "Reportar esta oferta" es de la especificación 008 (RF-9, research D10).

import { Clock, Navigation, RefreshCw } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { formatearTiempoRestante, formatearTiempoTranscurrido } from '../mapa/formato'
import { ErrorApi } from '../sesion/api'
import {
  AVISO,
  BOTON_PRIMARIO,
  BOTON_SECUNDARIO,
  ENLACE,
  ERROR,
  PASTILLA,
  PAGINA,
  TARJETA,
} from '../ui/estilos'
import { obtenerOferta, type OfertaDetalle } from './api'
import { enlaceNavegacion } from './enlace'
import { haVencido } from './estado'
import Confirmar from './Confirmar'
import Reportar from './Reportar'

const ERROR_GENERICO = 'No pudimos cargar la oferta. Inténtalo de nuevo.'
const NO_DISPONIBLE = 'Esta oferta ya no está disponible.'
const UNA_HORA_MS = 60 * 60 * 1000

export default function Ficha() {
  const { id = '' } = useParams<{ id: string }>()
  const [oferta, setOferta] = useState<OfertaDetalle | null>(null)
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [noDisponible, setNoDisponible] = useState(false)
  const [fotoFalla, setFotoFalla] = useState(false)
  // La oferta se ocultó con el reporte de esta persona (008).
  const [ocultaPorReporte, setOcultaPorReporte] = useState(false)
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

  const ahora = new Date()
  const vencida = oferta !== null && haVencido(oferta.expiresAt, ahora)

  if (noDisponible || vencida) {
    return (
      <section className={PAGINA}>
        {ocultaPorReporte && (
          <p className={AVISO} role="status">
            Gracias. Tu reporte quedó registrado y la oferta dejó de mostrarse.
          </p>
        )}
        <p className={AVISO} role="status">
          {NO_DISPONIBLE}
        </p>
        <Link className={ENLACE} to="/lista">
          Ver otras ofertas cerca
        </Link>
      </section>
    )
  }

  if (oferta === null) {
    return (
      <section className={PAGINA}>
        <p className={AVISO} role="status">
          {cargando ? 'Cargando la oferta…' : NO_DISPONIBLE}
        </p>
      </section>
    )
  }

  const porVencer = new Date(oferta.expiresAt).getTime() - ahora.getTime() < UNA_HORA_MS
  const vigencia = porVencer
    ? 'bg-error-container text-on-error-container'
    : 'bg-tertiary-fixed text-on-tertiary-fixed'

  return (
    <section className={PAGINA}>
      <article className={`${TARJETA} overflow-hidden`}>
        {!fotoFalla && (
          <img
            className="h-56 w-full bg-surface-container object-cover sm:h-72"
            src={oferta.fotoUrl}
            alt=""
            onError={() => setFotoFalla(true)}
          />
        )}
        <div className="flex flex-col gap-space-sm p-space-md">
          <p className="flex flex-wrap gap-1.5">
            <span className={`${PASTILLA} bg-secondary-fixed text-on-secondary-fixed`}>
              {oferta.categoria.nombre}
            </span>
            <span className={`${PASTILLA} bg-surface-container text-on-surface-variant`}>
              <Clock aria-hidden="true" size={12} />
              {formatearTiempoTranscurrido(oferta.createdAt, ahora)}
            </span>
            <span className={`${PASTILLA} ${vigencia}`}>
              <Clock aria-hidden="true" size={12} />
              {formatearTiempoRestante(oferta.expiresAt, ahora)}
            </span>
          </p>

          <p className="text-headline-sm wrap-anywhere">{oferta.descripcion}</p>

          <p className={AVISO}>La disponibilidad no está garantizada.</p>

          <a
            className={BOTON_PRIMARIO}
            href={enlaceNavegacion(oferta.lat, oferta.lon)}
            target="_blank"
            rel="noreferrer"
          >
            <Navigation aria-hidden="true" size={20} />
            Ir al local
          </a>
        </div>
      </article>

      <Confirmar ofertaId={oferta.id} />

      <Reportar
        ofertaId={oferta.id}
        onOculta={() => {
          setOcultaPorReporte(true)
          setNoDisponible(true)
        }}
      />
    </section>
  )
}
