import { Check, Clock, MapPin, RefreshCw, X } from 'lucide-react'
import { useCallback, useEffect, useState } from 'react'
import { ErrorApi } from '../sesion/api'
import { aprobarOferta, obtenerCola, rechazarOferta } from './api'
import type { OfertaPendiente } from './api'
import { formatearEspera } from './espera'
import Revisiones from './Revisiones'
import {
  AVISO,
  BOTON_PELIGRO,
  BOTON_POSITIVO,
  BOTON_SECUNDARIO,
  ENLACE,
  ERROR,
  TARJETA,
  TITULO,
} from '../ui/estilos'

// Cola de aprobación (especificación 004, RF-15). Se monta dentro de
// <RequiereSesion soloModerador>, que es solo presentación: quien autoriza es
// la API. La cola no muestra ningún dato de quien publicó (FR-008).
// Al final, las ocultas por contenido inapropiado (especificación 008, P-34).

const SIN_CONEXION = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'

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
  // "Recargar" también recarga las ocultas por contenido inapropiado (008).
  const [recarga, setRecarga] = useState(0)

  const cargar = useCallback(async () => {
    setCargando(true)
    setError(null)
    try {
      setOfertas(await obtenerCola())
    } catch (falla) {
      setError(mensajeDe(falla))
    } finally {
      setCargando(false)
    }
  }, [])

  useEffect(() => {
    void cargar()
  }, [cargar])

  async function decidir(oferta: OfertaPendiente, accion: 'aprobar' | 'rechazar') {
    setEnProceso(oferta.id)
    setAviso(null)
    setError(null)
    try {
      await (accion === 'aprobar' ? aprobarOferta : rechazarOferta)(oferta.id)
      setOfertas((actuales) => actuales.filter((o) => o.id !== oferta.id))
    } catch (falla) {
      if (falla instanceof ErrorApi && (falla.codigo === 409 || falla.codigo === 404)) {
        // Otro moderador ya la revisó, o venció: sale de la cola y se avisa.
        setOfertas((actuales) => actuales.filter((o) => o.id !== oferta.id))
        setAviso(falla.message)
      } else {
        setError(mensajeDe(falla))
      }
    } finally {
      setEnProceso(null)
    }
  }

  return (
    <section className="mx-auto flex w-full max-w-2xl flex-col gap-space-md p-gutter">
      <div className="flex items-center justify-between gap-space-sm">
        <h2 className={TITULO}>Ofertas por revisar</h2>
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
          {cargando ? 'Cargando…' : 'Recargar'}
        </button>
      </div>

      {/* Criterios de rechazo (FR-009): R-4, R-2 y RB-10 del PRD. */}
      <p className={AVISO}>
        Rechaza si la foto muestra <strong>rostros o patentes</strong>, si es{' '}
        <strong>spam evidente</strong> o si ofrece <strong>medicamentos con receta</strong>.
      </p>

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

      {!cargando && !error && ofertas.length === 0 && (
        <p className={AVISO}>No hay ofertas pendientes.</p>
      )}

      <ul className="flex flex-col gap-space-md">
        {ofertas.map((oferta) => (
          <li key={oferta.id} className={`${TARJETA} flex flex-col overflow-hidden`}>
            {/* La foto se ve entera y se abre completa en otra pestaña: el
                moderador busca rostros y patentes. */}
            <a href={oferta.foto_url} target="_blank" rel="noopener noreferrer">
              <img
                className="max-h-[60vh] w-full bg-surface-container object-contain"
                src={oferta.foto_url}
                alt={`Foto de la oferta: ${oferta.descripcion}`}
              />
            </a>
            <div className="flex flex-col gap-space-sm p-space-md">
              <p className="text-label-md text-primary">{oferta.categoria.nombre}</p>
              <p className="text-headline-sm wrap-anywhere">{oferta.descripcion}</p>
              <p className="flex flex-wrap items-center gap-x-space-md gap-y-1 text-body-md text-on-surface-variant">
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
                  className={BOTON_POSITIVO}
                  type="button"
                  onClick={() => void decidir(oferta, 'aprobar')}
                  disabled={enProceso !== null}
                >
                  <Check aria-hidden="true" size={20} />
                  Aprobar
                </button>
                <button
                  className={BOTON_PELIGRO}
                  type="button"
                  onClick={() => void decidir(oferta, 'rechazar')}
                  disabled={enProceso !== null}
                >
                  <X aria-hidden="true" size={20} />
                  Rechazar
                </button>
              </div>
            </div>
          </li>
        ))}
      </ul>

      <Revisiones recarga={recarga} />
    </section>
  )
}
