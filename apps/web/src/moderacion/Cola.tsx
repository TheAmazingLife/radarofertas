import { useCallback, useEffect, useState } from 'react'
import { ErrorApi } from '../sesion/api'
import { aprobarOferta, obtenerCola, rechazarOferta } from './api'
import type { OfertaPendiente } from './api'
import { formatearEspera } from './espera'
import './cola.css'

// Cola de aprobación (especificación 004, RF-15). Se monta dentro de
// <RequiereSesion soloModerador>, que es solo presentación: quien autoriza es
// la API. La cola no muestra ningún dato de quien publicó (FR-008).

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
    <section className="cola">
      <div className="cola__barra">
        <h2 className="cola__titulo">Ofertas por revisar</h2>
        <button className="boton" type="button" onClick={() => void cargar()} disabled={cargando}>
          {cargando ? 'Cargando…' : 'Recargar'}
        </button>
      </div>

      {/* Criterios de rechazo (FR-009): R-4, R-2 y RB-10 del PRD. */}
      <p className="aviso cola__criterios">
        Rechaza si la foto muestra <strong>rostros o patentes</strong>, si es{' '}
        <strong>spam evidente</strong> o si ofrece <strong>medicamentos con receta</strong>.
      </p>

      {error && (
        <p className="error" role="alert">
          {error}
        </p>
      )}
      {aviso && (
        <p className="aviso" role="status">
          {aviso}
        </p>
      )}

      {!cargando && !error && ofertas.length === 0 && (
        <p className="aviso">No hay ofertas pendientes.</p>
      )}

      <ul className="cola__ofertas">
        {ofertas.map((oferta) => (
          <li key={oferta.id} className="cola__tarjeta">
            {/* La foto se abre completa en otra pestaña para ver rostros o patentes. */}
            <a href={oferta.foto_url} target="_blank" rel="noopener noreferrer">
              <img
                className="cola__foto"
                src={oferta.foto_url}
                alt={`Foto de la oferta: ${oferta.descripcion}`}
              />
            </a>
            <p className="cola__categoria">{oferta.categoria.nombre}</p>
            <p className="cola__descripcion">{oferta.descripcion}</p>
            <p className="cola__detalle">
              {formatearEspera(oferta.espera_segundos)}
              {' · '}
              <a href={enOpenStreetMap(oferta.ubicacion)} target="_blank" rel="noopener noreferrer">
                Ver ubicación
              </a>
            </p>
            <div className="cola__acciones">
              <button
                className="boton"
                type="button"
                onClick={() => void decidir(oferta, 'aprobar')}
                disabled={enProceso !== null}
              >
                Aprobar
              </button>
              <button
                className="boton cola__rechazar"
                type="button"
                onClick={() => void decidir(oferta, 'rechazar')}
                disabled={enProceso !== null}
              >
                Rechazar
              </button>
            </div>
          </li>
        ))}
      </ul>
    </section>
  )
}
