// Botón y panel para reportar una oferta (especificación 008, RF-9).
// Decisiones en specs/008-reportes-control-cuenta/research.md (D10).
//
// Sin sesión, lleva a /ingresar y vuelve a la ficha. La pantalla no sabe quién
// publicó la oferta: si es propia, la API responde 403 y se muestra su texto.

import { Flag } from 'lucide-react'
import { useId, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import {
  AVISO,
  BOTON_PELIGRO,
  BOTON_SECUNDARIO,
  BOTON_TEXTO,
  ENLACE,
  ERROR,
  SECCION,
} from '../ui/estilos'
import { MOTIVOS, reportarOferta, type MotivoReporte } from './reportes'

const ERROR_GENERICO = 'No pudimos enviar el reporte. Inténtalo de nuevo.'

interface Props {
  ofertaId: string
  /** La oferta quedó oculta: la ficha debe dejar de mostrarla. */
  onOculta: () => void
}

export default function Reportar({ ofertaId, onOculta }: Props) {
  const { cuenta } = useSesion()
  const ubicacion = useLocation()
  const id = useId()
  const [abierto, setAbierto] = useState(false)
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

  if (!abierto) {
    return (
      <button className={`${BOTON_TEXTO} self-center`} type="button" onClick={() => setAbierto(true)}>
        <Flag aria-hidden="true" size={16} />
        Reportar esta oferta
      </button>
    )
  }

  if (cuenta === null) {
    return (
      <p className={AVISO}>
        Para reportar necesitas una cuenta.{' '}
        <Link className={ENLACE} to="/ingresar" state={{ desde: ubicacion.pathname }}>
          Inicia sesión
        </Link>
      </p>
    )
  }

  async function enviar() {
    if (motivo === null) return
    setEnviando(true)
    setError(null)
    try {
      const { oculta } = await reportarOferta(ofertaId, motivo)
      setEnviado(true)
      if (oculta) onOculta()
    } catch (causa) {
      setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
    } finally {
      setEnviando(false)
    }
  }

  return (
    <form
      className={SECCION}
      onSubmit={(evento) => {
        evento.preventDefault()
        void enviar()
      }}
    >
      <fieldset className="flex flex-col gap-1">
        <legend className="mb-1 text-title-md text-on-surface">¿Qué pasa con esta oferta?</legend>
        {MOTIVOS.map(({ valor, texto }) => (
          <label
            key={valor}
            className="flex min-h-12 cursor-pointer items-center gap-3 rounded-xl px-2 text-body-lg text-on-surface has-checked:bg-surface-container"
          >
            <input
              className="size-5 accent-primary"
              type="radio"
              name={`${id}-motivo`}
              value={valor}
              checked={motivo === valor}
              onChange={() => setMotivo(valor)}
            />
            {texto}
          </label>
        ))}
      </fieldset>
      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}
      <div className="flex gap-space-sm">
        <button
          className={`${BOTON_SECUNDARIO} flex-1`}
          type="button"
          onClick={() => {
            setAbierto(false)
            setError(null)
          }}
        >
          Cancelar
        </button>
        <button className={`${BOTON_PELIGRO} flex-1`} type="submit" disabled={motivo === null || enviando}>
          {enviando ? 'Enviando…' : 'Enviar reporte'}
        </button>
      </div>
    </form>
  )
}
