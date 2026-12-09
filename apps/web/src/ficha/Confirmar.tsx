// Botón "Sigue disponible" y su contador (especificación 010, RF-8).
// Decisiones en specs/010-should-sprint-3/research.md (D5).
//
// Sin sesión, lleva a /ingresar y vuelve a la ficha (ADR-003). La pantalla no
// sabe quién publicó la oferta: si es propia, la API responde 403 y se muestra
// su texto. Si el contador no se puede leer, el componente no se muestra: la
// ficha (RF-7) sigue funcionando sin él.

import { CircleCheck, ThumbsUp, Users } from 'lucide-react'
import { useEffect, useState } from 'react'
import { useLocation, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { ERROR } from '../ui/estilos'
import {
  confirmarOferta,
  obtenerConfirmaciones,
  textoConfirmaciones,
  type Confirmaciones,
} from './confirmaciones'

const ERROR_GENERICO = 'No pudimos registrar tu confirmación. Inténtalo de nuevo.'

interface Props {
  ofertaId: string
}

export default function Confirmar({ ofertaId }: Props) {
  const { cuenta } = useSesion()
  const ubicacion = useLocation()
  const navegar = useNavigate()
  const [datos, setDatos] = useState<Confirmaciones | null>(null)
  const [enviando, setEnviando] = useState(false)
  const [error, setError] = useState<string | null>(null)

  // Se vuelve a leer al cambiar la sesión: con cuenta, la API dice si ya confirmó.
  const cuentaId = cuenta?.id ?? null
  useEffect(() => {
    let vigente = true
    setError(null)
    obtenerConfirmaciones(ofertaId)
      .then((leidos) => {
        if (vigente) setDatos(leidos)
      })
      .catch(() => {
        if (vigente) setDatos(null)
      })
    return () => {
      vigente = false
    }
  }, [ofertaId, cuentaId])

  if (datos === null) return null

  const confirmada = datos.confirmada === true

  async function confirmar() {
    if (cuenta === null) {
      // Ingresar muestra "Ingresa para confirmar…" y vuelve a esta ficha.
      navegar('/ingresar', { state: { desde: ubicacion.pathname } })
      return
    }
    setEnviando(true)
    setError(null)
    try {
      setDatos(await confirmarOferta(ofertaId))
    } catch (causa) {
      if (causa instanceof ErrorApi && causa.codigo === 409) {
        // Ya había confirmado (por ejemplo, en otra pestaña): se relee el contador.
        setDatos(await obtenerConfirmaciones(ofertaId).catch(() => datos))
      } else {
        setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
      }
    } finally {
      setEnviando(false)
    }
  }

  const n = datos.n_confirmaciones

  return (
    <section
      className="flex flex-col gap-space-sm rounded-3xl bg-secondary-fixed/60 p-space-md ring-1 ring-secondary/15"
      aria-labelledby="titulo-confirmar"
    >
      <div className="flex items-center gap-space-sm">
        <span
          aria-hidden="true"
          className="flex size-12 shrink-0 items-center justify-center rounded-2xl bg-secondary text-on-secondary"
        >
          {n > 0 ? (
            <span className="font-display text-title-lg">{n}</span>
          ) : (
            <Users size={22} />
          )}
        </span>
        <div className="flex min-w-0 flex-col">
          <h3 className="font-display text-title-md" id="titulo-confirmar">
            ¿Sigue disponible?
          </h3>
          <p className="text-body-md text-on-secondary-fixed" role="status">
            {textoConfirmaciones(n)}
          </p>
        </div>
      </div>

      {confirmada ? (
        <p className="flex min-h-12 items-center justify-center gap-2 rounded-full bg-surface-container-lowest text-label-lg text-secondary">
          <CircleCheck aria-hidden="true" size={20} />
          Confirmaste que sigue disponible
        </p>
      ) : (
        <button
          className="inline-flex min-h-12 cursor-pointer items-center justify-center gap-2 rounded-full bg-secondary px-5 text-title-md text-on-secondary transition active:scale-[0.97] disabled:cursor-default disabled:opacity-50"
          type="button"
          onClick={() => void confirmar()}
          disabled={enviando}
        >
          <ThumbsUp aria-hidden="true" size={20} />
          {enviando ? 'Enviando…' : cuenta ? 'Sí, la vi disponible' : 'Ingresa para confirmar'}
        </button>
      )}

      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}
    </section>
  )
}
