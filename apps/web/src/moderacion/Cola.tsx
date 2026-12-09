import { Check, ChevronDown, Clock, MapPin, RefreshCw, ShieldAlert, Tag, X } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import { ErrorApi } from '../sesion/api'
import { SimboloRadar } from '../ui/Marca'
import { aprobarOferta, obtenerCola, rechazarOferta } from './api'
import type { OfertaPendiente } from './api'
import { formatearEspera } from './espera'
import FotoRevision from './FotoRevision'
import { textoPendientes } from './resumen'
import Revisiones from './Revisiones'
import {
  AVISO,
  BOTON_PELIGRO,
  BOTON_POSITIVO,
  BOTON_SECUNDARIO,
  ENLACE,
  ERROR,
  SOBRETITULO,
  TARJETA,
} from '../ui/estilos'

// Cola de aprobación (especificación 004, RF-15). Se monta dentro de
// <RequiereSesion soloModerador>, que es solo presentación: quien autoriza es
// la API. La cola no muestra ningún dato de quien publicó (FR-008).
// Al final, las ocultas por contenido inapropiado (especificación 008, P-34).

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'

/** Lo que dura la salida de una tarjeta decidida (coincide con `duration-300`). */
const SALIDA_MS = 320
const AVISO_BREVE_MS = 2500

type Decision = 'aprobar' | 'rechazar'

function mensajeDe(error: unknown): string {
  return error instanceof ErrorApi ? error.message : SIN_CONEXION
}

function enOpenStreetMap({ lat, lon }: { lat: number; lon: number }): string {
  return `https://www.openstreetmap.org/?mlat=${lat}&mlon=${lon}#map=18/${lat}/${lon}`
}

export default function Cola() {
  const [ofertas, setOfertas] = useState<OfertaPendiente[]>([])
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [aviso, setAviso] = useState<string | null>(null)
  const [enProceso, setEnProceso] = useState<string | null>(null)
  // Tarjetas ya decididas que están saliendo con su transición.
  const [saliendo, setSaliendo] = useState<Record<string, Decision>>({})
  // Aviso breve "Aprobada" / "Rechazada"; `n` reinicia su temporizador.
  const [avisoBreve, setAvisoBreve] = useState<{ texto: string; n: number } | null>(null)
  // "Recargar" también recarga las ocultas por contenido inapropiado (008).
  const [recarga, setRecarga] = useState(0)
  const temporizadores = useRef<number[]>([])

  const cargar = useCallback(async () => {
    setCargando(true)
    setError(null)
    try {
      setOfertas(await obtenerCola())
      setSaliendo({})
    } catch (falla) {
      setError(mensajeDe(falla))
    } finally {
      setCargando(false)
    }
  }, [])

  useEffect(() => {
    void cargar()
  }, [cargar])

  useEffect(() => {
    const pendientes = temporizadores.current
    return () => pendientes.forEach((t) => window.clearTimeout(t))
  }, [])

  useEffect(() => {
    if (avisoBreve === null) return
    const t = window.setTimeout(() => setAvisoBreve(null), AVISO_BREVE_MS)
    return () => window.clearTimeout(t)
  }, [avisoBreve])

  function quitar(id: string) {
    setOfertas((actuales) => actuales.filter((o) => o.id !== id))
  }

  async function decidir(oferta: OfertaPendiente, accion: Decision) {
    setEnProceso(oferta.id)
    setAviso(null)
    setError(null)
    try {
      await (accion === 'aprobar' ? aprobarOferta : rechazarOferta)(oferta.id)
      // La tarjeta sale con una transición y después se quita de la lista.
      setSaliendo((actuales) => ({ ...actuales, [oferta.id]: accion }))
      setAvisoBreve((previo) => ({
        texto: accion === 'aprobar' ? 'Aprobada' : 'Rechazada',
        n: (previo?.n ?? 0) + 1,
      }))
      temporizadores.current.push(
        window.setTimeout(() => {
          quitar(oferta.id)
          setSaliendo((actuales) => {
            const resto = { ...actuales }
            delete resto[oferta.id]
            return resto
          })
        }, SALIDA_MS),
      )
    } catch (falla) {
      if (falla instanceof ErrorApi && (falla.codigo === 409 || falla.codigo === 404)) {
        // Otro moderador ya la revisó, o venció: sale de la cola y se avisa.
        quitar(oferta.id)
        setAviso(falla.message)
      } else {
        setError(mensajeDe(falla))
      }
    } finally {
      setEnProceso(null)
    }
  }

  const pendientes = ofertas.length - Object.keys(saliendo).length
  const primeraCarga = cargando && ofertas.length === 0

  return (
    <section className="mx-auto flex w-full max-w-2xl flex-col gap-space-md px-gutter py-space-lg">
      <header className="flex items-end justify-between gap-space-sm">
        <div className="flex flex-col gap-1">
          <p className={SOBRETITULO}>Moderación</p>
          <h2 className="flex items-center gap-2.5 font-display text-headline-lg-mobile">
            Por revisar
            {!primeraCarga && (
              <span
                aria-hidden="true"
                className="inline-flex min-w-10 items-center justify-center rounded-xl bg-primary px-2 py-0.5 text-headline-md text-primary-container"
              >
                {pendientes}
              </span>
            )}
          </h2>
          <p className="text-body-md text-on-surface-variant" aria-live="polite">
            {primeraCarga ? 'Cargando la cola…' : textoPendientes(pendientes)}
          </p>
        </div>
        <button
          className={BOTON_SECUNDARIO}
          type="button"
          onClick={() => {
            void cargar()
            setRecarga((n) => n + 1)
          }}
          disabled={cargando}
        >
          <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={18} />
          <span className="max-sm:sr-only">{cargando ? 'Cargando…' : 'Recargar'}</span>
        </button>
      </header>

      {/* Criterios de rechazo (FR-009): R-4, R-2 y RB-10 del PRD. */}
      <details className="group rounded-2xl bg-surface-container-low">
        <summary className="flex min-h-12 cursor-pointer list-none items-center gap-2 rounded-2xl px-4 text-title-md text-on-surface [&::-webkit-details-marker]:hidden">
          <ShieldAlert aria-hidden="true" size={18} className="text-error" />
          Criterios de rechazo
          <ChevronDown
            aria-hidden="true"
            size={18}
            className="ml-auto transition-transform group-open:rotate-180"
          />
        </summary>
        <div className="px-4 pb-3 text-body-md text-on-surface-variant">
          <p>Rechaza si:</p>
          <ul className="mt-1 list-disc pl-5 marker:text-error">
            <li>
              la foto muestra <strong className="text-on-surface">rostros o patentes</strong>,
            </li>
            <li>
              es <strong className="text-on-surface">spam evidente</strong>, o
            </li>
            <li>
              ofrece <strong className="text-on-surface">medicamentos con receta</strong>.
            </li>
          </ul>
        </div>
      </details>

      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}
      {aviso && (
        <p className={AVISO} role="status">
          {aviso}
        </p>
      )}

      {primeraCarga && !error && <TarjetaCargando />}

      {!cargando && !error && ofertas.length === 0 && (
        <div className="flex flex-col items-center gap-space-sm py-space-xl text-center">
          <SimboloRadar tamano={64} />
          <p className="mt-space-sm font-display text-headline-md">Todo al día</p>
          <p className="text-body-md text-on-surface-variant">No hay ofertas pendientes.</p>
        </div>
      )}

      <ul className="flex flex-col gap-space-md">
        {ofertas.map((oferta) => {
          const decision = saliendo[oferta.id]
          return (
            <li
              key={oferta.id}
              className={`grid transition-all duration-300 ease-out ${
                decision === undefined
                  ? 'grid-rows-[1fr] opacity-100'
                  : `grid-rows-[0fr] scale-95 opacity-0 ${decision === 'aprobar' ? 'translate-x-10' : '-translate-x-10'}`
              }`}
              aria-hidden={decision !== undefined || undefined}
            >
              <article className={`${TARJETA} flex min-h-0 flex-col overflow-hidden`}>
                <FotoRevision url={oferta.foto_url} descripcion={oferta.descripcion} />
                <div className="flex flex-col gap-space-sm p-space-md">
                  <p className="inline-flex items-center gap-1.5 text-label-lg text-on-surface-variant">
                    <Tag aria-hidden="true" size={14} />
                    {oferta.categoria.nombre}
                  </p>
                  <p className="font-display text-headline-sm wrap-anywhere">{oferta.descripcion}</p>
                  <p className="flex flex-wrap items-center gap-x-space-md text-body-md text-on-surface-variant">
                    <span className="inline-flex items-center gap-1">
                      <Clock aria-hidden="true" size={16} />
                      {formatearEspera(oferta.espera_segundos)}
                    </span>
                    <a
                      className={`${ENLACE} inline-flex min-h-12 items-center gap-1`}
                      href={enOpenStreetMap(oferta.ubicacion)}
                      target="_blank"
                      rel="noopener noreferrer"
                    >
                      <MapPin aria-hidden="true" size={16} />
                      Ver ubicación
                    </a>
                  </p>
                  <div className="grid grid-cols-2 gap-space-sm">
                    <button
                      className={`${BOTON_POSITIVO} min-h-14`}
                      type="button"
                      onClick={() => void decidir(oferta, 'aprobar')}
                      disabled={enProceso !== null || decision !== undefined}
                    >
                      <Check aria-hidden="true" size={22} strokeWidth={2.5} />
                      Aprobar
                    </button>
                    <button
                      className={`${BOTON_PELIGRO} min-h-14`}
                      type="button"
                      onClick={() => void decidir(oferta, 'rechazar')}
                      disabled={enProceso !== null || decision !== undefined}
                    >
                      <X aria-hidden="true" size={22} strokeWidth={2.5} />
                      Rechazar
                    </button>
                  </div>
                </div>
              </article>
            </li>
          )
        })}
      </ul>

      <Revisiones recarga={recarga} />

      {/* Aviso breve tras decidir. La región existe siempre para que los
          lectores de pantalla anuncien cada cambio. */}
      <div
        className="pointer-events-none fixed inset-x-0 bottom-[max(1.5rem,env(safe-area-inset-bottom))] z-50 flex justify-center"
        role="status"
        aria-live="polite"
      >
        {avisoBreve && (
          <p
            key={avisoBreve.n}
            className="inline-flex items-center gap-2 rounded-full bg-primary px-5 py-3 text-title-md text-on-primary shadow-lg transition duration-200 starting:translate-y-4 starting:opacity-0"
          >
            {avisoBreve.texto === 'Aprobada' ? (
              <Check aria-hidden="true" size={18} className="text-primary-container" />
            ) : (
              <X aria-hidden="true" size={18} className="text-oferta-fixed" />
            )}
            {avisoBreve.texto}
          </p>
        )}
      </div>
    </section>
  )
}

function TarjetaCargando() {
  return (
    <div className={`${TARJETA} animate-pulse overflow-hidden`} aria-hidden="true">
      <div className="h-56 bg-surface-container-high" />
      <div className="flex flex-col gap-space-sm p-space-md">
        <div className="h-3 w-24 rounded-full bg-surface-container-high" />
        <div className="h-5 w-3/4 rounded-full bg-surface-container-high" />
        <div className="grid grid-cols-2 gap-space-sm pt-space-sm">
          <div className="h-14 rounded-full bg-surface-container" />
          <div className="h-14 rounded-full bg-surface-container" />
        </div>
      </div>
    </div>
  )
}
