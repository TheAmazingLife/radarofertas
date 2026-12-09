// Ofertas ocultas por contenido inapropiado que esperan decisión
// (especificación 008, RB-5 y P-34; research D5 y D10).
//
// Un reporte de contenido inapropiado oculta la oferta de inmediato, pero la
// suspensión de quien publicó no es automática: la decide un moderador aquí.
// Si nadie decide, la oferta sigue oculta y la cuenta sigue habilitada.

import { RotateCcw, UserX } from 'lucide-react'
import { useCallback, useEffect, useState } from 'react'
import { ErrorApi } from '../sesion/api'
import { AVISO, BOTON_PELIGRO, BOTON_SECUNDARIO, ERROR, TARJETA } from '../ui/estilos'
import {
  obtenerRevisiones,
  restaurarOferta,
  resumirReportes,
  suspenderAutor,
  type OfertaEnRevision,
} from './apiRevisiones'

const ERROR_GENERICO = 'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.'

function mensajeDe(error: unknown): string {
  return error instanceof ErrorApi ? error.message : ERROR_GENERICO
}

interface Props {
  /** Cambia cada vez que la cola pide recargar: la sección se recarga también. */
  recarga?: number
}

export default function Revisiones({ recarga = 0 }: Props) {
  const [ofertas, setOfertas] = useState<OfertaEnRevision[]>([])
  const [error, setError] = useState<string | null>(null)
  const [aviso, setAviso] = useState<string | null>(null)
  const [enProceso, setEnProceso] = useState<string | null>(null)

  const cargar = useCallback(async () => {
    setError(null)
    try {
      setOfertas(await obtenerRevisiones())
    } catch (causa) {
      setError(mensajeDe(causa))
    }
  }, [])

  useEffect(() => {
    void cargar()
  }, [cargar, recarga])

  async function decidir(oferta: OfertaEnRevision, accion: 'suspender' | 'restaurar') {
    setEnProceso(oferta.id)
    setError(null)
    setAviso(null)
    try {
      if (accion === 'suspender') {
        await suspenderAutor(oferta.id)
        setAviso('Listo: quien la publicó no podrá publicar durante 7 días.')
      } else {
        const { estado } = await restaurarOferta(oferta.id)
        setAviso(
          estado === 'aprobada'
            ? 'Listo: la oferta volvió al mapa.'
            : 'Listo: la cuenta sigue habilitada; la oferta sigue oculta porque tiene 3 reportes.',
        )
      }
      setOfertas((actuales) => actuales.filter((o) => o.id !== oferta.id))
    } catch (causa) {
      setError(mensajeDe(causa))
      void cargar()
    } finally {
      setEnProceso(null)
    }
  }

  if (ofertas.length === 0 && error === null && aviso === null) {
    return null // Nada que revisar: la sección no ocupa espacio.
  }

  return (
    <section className="flex flex-col gap-space-md" aria-labelledby="titulo-revisiones">
      <h2 className="text-title-lg" id="titulo-revisiones">
        Ocultas por contenido inapropiado
      </h2>
      <p className={AVISO}>
        Se ocultaron por un reporte. Decide si quien publicó queda sin publicar durante 7 días, o
        restaura la oferta si el reporte no corresponde.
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
      <ul className="flex flex-col gap-space-md">
        {ofertas.map((oferta) => (
          <li key={oferta.id} className={`${TARJETA} flex flex-col overflow-hidden`}>
            <a href={oferta.foto_url} target="_blank" rel="noopener noreferrer">
              <img
                className="max-h-[60vh] w-full bg-surface-container object-contain"
                src={oferta.foto_url}
                alt={`Foto de la oferta: ${oferta.descripcion}`}
              />
            </a>
            <div className="flex flex-col gap-space-sm p-space-md">
              <p className="text-label-md text-primary">{oferta.categoria}</p>
              <p className="text-headline-sm wrap-anywhere">{oferta.descripcion}</p>
              <p className="text-body-md text-on-surface-variant">
                Reportes: {resumirReportes(oferta.reportes)}
              </p>
              <div className="grid grid-cols-2 gap-space-sm">
                <button
                  className={BOTON_PELIGRO}
                  type="button"
                  onClick={() => void decidir(oferta, 'suspender')}
                  disabled={enProceso !== null}
                >
                  <UserX aria-hidden="true" size={20} />
                  Suspender a quien publicó
                </button>
                <button
                  className={BOTON_SECUNDARIO}
                  type="button"
                  onClick={() => void decidir(oferta, 'restaurar')}
                  disabled={enProceso !== null}
                >
                  <RotateCcw aria-hidden="true" size={20} />
                  Restaurar
                </button>
              </div>
            </div>
          </li>
        ))}
      </ul>
    </section>
  )
}
