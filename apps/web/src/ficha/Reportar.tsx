// Botón y hoja inferior para reportar una oferta (especificación 008, RF-9).
// Decisiones en specs/008-reportes-control-cuenta/research.md (D10).
//
// Sin sesión, lleva a /ingresar y vuelve a la ficha. La pantalla no sabe quién
// publicó la oferta: si es propia, la API responde 403 y se muestra su texto.
//
// La hoja es un <dialog> modal: el navegador atrapa el foco, Escape la cierra y
// el foco vuelve al botón que la abrió.

import { Check, Flag, X } from 'lucide-react'
import { useId, useRef, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { AVISO, BOTON_PELIGRO, BOTON_PRIMARIO, BOTON_TEXTO, ERROR } from '../ui/estilos'
import { MOTIVOS, reportarOferta, type MotivoReporte } from './reportes'

const ERROR_GENERICO = 'No pudimos enviar el reporte. Inténtalo de nuevo.'

const HOJA =
  'fixed inset-x-0 top-auto bottom-0 m-0 mx-auto max-h-[85dvh] w-full max-w-lg overflow-y-auto rounded-t-[1.75rem] bg-surface-container-lowest p-0 text-on-surface shadow-[0_-12px_40px_-12px_rgba(15,29,20,0.35)] transition-transform duration-200 ease-out starting:translate-y-full backdrop:bg-primary/55'

const OPCION =
  'flex min-h-14 cursor-pointer items-center gap-3 rounded-2xl bg-surface-container-low px-4 text-body-lg font-medium text-on-surface ring-1 ring-transparent transition has-checked:bg-primary-fixed has-checked:ring-2 has-checked:ring-primary has-focus-visible:outline-3 has-focus-visible:outline-primary-container'

interface Props {
  ofertaId: string
  /** La oferta quedó oculta: la ficha debe dejar de mostrarla. */
  onOculta: () => void
}

export default function Reportar({ ofertaId, onOculta }: Props) {
  const { cuenta } = useSesion()
  const ubicacion = useLocation()
  const id = useId()
  const hoja = useRef<HTMLDialogElement>(null)
  const [motivo, setMotivo] = useState<MotivoReporte | null>(null)
  const [enviando, setEnviando] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [enviado, setEnviado] = useState(false)

  if (enviado) {
    return (
      <p className={AVISO} role="status">
        Gracias. Tu reporte quedó registrado.
      </p>
    )
  }

  const cerrar = () => hoja.current?.close()

  async function enviar() {
    if (motivo === null) return
    setEnviando(true)
    setError(null)
    try {
      const { oculta } = await reportarOferta(ofertaId, motivo)
      cerrar()
      setEnviado(true)
      if (oculta) onOculta()
    } catch (causa) {
      setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
    } finally {
      setEnviando(false)
    }
  }

  return (
    <>
      <button
        className={`${BOTON_TEXTO} self-center text-on-surface-variant`}
        type="button"
        aria-haspopup="dialog"
        onClick={() => hoja.current?.showModal()}
      >
        <Flag aria-hidden="true" size={16} />
        Reportar esta oferta
      </button>

      <dialog
        ref={hoja}
        className={HOJA}
        aria-labelledby={`${id}-titulo`}
        onClose={() => {
          setMotivo(null)
          setError(null)
        }}
        // Un toque en el fondo oscuro (fuera de la hoja) la cierra.
        onClick={(evento) => {
          if (evento.target === evento.currentTarget) cerrar()
        }}
      >
        <div className="flex flex-col gap-space-md px-gutter pt-space-sm pb-[max(1.5rem,env(safe-area-inset-bottom))]">
          <span aria-hidden="true" className="mx-auto h-1.5 w-10 rounded-full bg-outline-variant" />
          <div className="flex items-start justify-between gap-space-sm">
            <h2 className="pt-2.5 text-headline-md" id={`${id}-titulo`}>
              Reportar esta oferta
            </h2>
            <button
              className="flex size-12 shrink-0 cursor-pointer items-center justify-center rounded-full text-on-surface-variant hover:bg-surface-container"
              type="button"
              aria-label="Cerrar"
              onClick={cerrar}
            >
              <X aria-hidden="true" size={22} />
            </button>
          </div>

          {cuenta === null ? (
            <>
              <p className="text-body-lg text-on-surface-variant">
                Para reportar necesitas una cuenta. Después de ingresar vuelves a esta oferta.
              </p>
              <Link
                className={`${BOTON_PRIMARIO} w-full`}
                to="/ingresar"
                state={{ desde: ubicacion.pathname }}
              >
                Ingresar
              </Link>
            </>
          ) : (
            <form
              className="flex flex-col gap-space-md"
              onSubmit={(evento) => {
                evento.preventDefault()
                void enviar()
              }}
            >
              <fieldset className="flex flex-col gap-space-sm">
                <legend className="mb-space-sm text-body-lg text-on-surface-variant">
                  ¿Qué pasa con esta oferta?
                </legend>
                {MOTIVOS.map(({ valor, texto }) => (
                  <label key={valor} className={OPCION}>
                    <input
                      className="peer sr-only"
                      type="radio"
                      name={`${id}-motivo`}
                      value={valor}
                      checked={motivo === valor}
                      onChange={() => setMotivo(valor)}
                    />
                    <span
                      aria-hidden="true"
                      className="flex size-6 shrink-0 items-center justify-center rounded-full ring-2 ring-outline peer-checked:bg-primary peer-checked:text-primary-container peer-checked:ring-primary"
                    >
                      {motivo === valor && <Check size={16} strokeWidth={3} />}
                    </span>
                    {texto}
                  </label>
                ))}
              </fieldset>
              {error && (
                <p className={ERROR} role="alert">
                  {error}
                </p>
              )}
              <button
                className={`${BOTON_PELIGRO} min-h-14 w-full`}
                type="submit"
                disabled={motivo === null || enviando}
              >
                {enviando ? 'Enviando…' : 'Enviar reporte'}
              </button>
            </form>
          )}
        </div>
      </dialog>
    </>
  )
}
