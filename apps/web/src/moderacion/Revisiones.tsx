// Ofertas ocultas por contenido inapropiado que esperan decisión
// (especificación 008, RB-5 y P-34; research D5 y D10).
//
// Un reporte de contenido inapropiado oculta la oferta de inmediato, pero la
// suspensión de quien publicó no es automática: la decide un moderador aquí.
// Si nadie decide, la oferta sigue oculta y la cuenta sigue habilitada.

import { Flag, RotateCcw, Tag, UserX } from 'lucide-react'
import { useCallback, useEffect, useState } from 'react'
import { ErrorApi } from '../sesion/api'
import { AVISO, BOTON_PELIGRO, BOTON_SECUNDARIO, ERROR, SOBRETITULO, TARJETA } from '../ui/estilos'
import FotoRevision from './FotoRevision'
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
    <section
      className="mt-space-lg flex flex-col gap-space-md border-t border-outline-variant/60 pt-space-lg"
      aria-labelledby="titulo-revisiones"
    >
      <header className="flex flex-col gap-1">
        <p className={SOBRETITULO}>Reportes</p>
        <h2 className="text-headline-md" id="titulo-revisiones">
          Ocultas por contenido inapropiado
        </h2>
      </header>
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
            <FotoRevision url={oferta.foto_url} descripcion={oferta.descripcion} />
            <div className="flex flex-col gap-space-sm p-space-md">
              <p className="inline-flex items-center gap-1.5 text-label-lg text-on-surface-variant">
                <Tag aria-hidden="true" size={14} />
                {oferta.categoria}
              </p>
              <p className="font-display text-headline-sm wrap-anywhere">{oferta.descripcion}</p>
              <p className="inline-flex items-center gap-1.5 text-body-md text-on-surface-variant">
                <Flag aria-hidden="true" size={16} className="shrink-0 text-error" />
                Reportes: {resumirReportes(oferta.reportes)}
              </p>
              {/* Apilados en pantallas angostas: «Suspender a quien publicó» no
                  cabe en media columna a 375 px. */}
              <div className="grid grid-cols-1 gap-space-sm min-[420px]:grid-cols-2">
                <button
                  className={`${BOTON_PELIGRO} min-h-14`}
                  type="button"
                  onClick={() => void decidir(oferta, 'suspender')}
                  disabled={enProceso !== null}
                >
                  <UserX aria-hidden="true" size={20} className="shrink-0" />
                  Suspender a quien publicó
                </button>
                <button
                  className={`${BOTON_SECUNDARIO} min-h-14`}
                  type="button"
                  onClick={() => void decidir(oferta, 'restaurar')}
                  disabled={enProceso !== null}
                >
                  <RotateCcw aria-hidden="true" size={20} className="shrink-0" />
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
