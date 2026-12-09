// Botón "Sigue disponible" y su contador (especificación 010, RF-8).
// Decisiones en specs/010-should-sprint-3/research.md (D5).
//
// Sin sesión, lleva a /ingresar y vuelve a la ficha (ADR-003). La pantalla no
// sabe quién publicó la oferta: si es propia, la API responde 403 y se muestra
// su texto. Si el contador no se puede leer, el componente no se muestra: la
// ficha (RF-7) sigue funcionando sin él.

import { CircleCheck, ThumbsUp } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Link, useLocation } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { AVISO, BOTON_POSITIVO, ENLACE, ERROR, SECCION } from '../ui/estilos'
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
  const [datos, setDatos] = useState<Confirmaciones | null>(null)
  const [enviando, setEnviando] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [pideSesion, setPideSesion] = useState(false)

  // Se vuelve a leer al cambiar la sesión: con cuenta, la API dice si ya confirmó.
  const cuentaId = cuenta?.id ?? null
  useEffect(() => {
    let vigente = true
    setError(null)
    setPideSesion(false)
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
      setPideSesion(true)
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

  return (
    <div className={SECCION}>
      <button
        className={BOTON_POSITIVO}
        type="button"
        onClick={() => void confirmar()}
        disabled={confirmada || enviando}
      >
        {confirmada ? (
          <>
            <CircleCheck aria-hidden="true" size={20} />
            Confirmaste que sigue disponible
          </>
        ) : (
          <>
            <ThumbsUp aria-hidden="true" size={20} />
            {enviando ? 'Enviando…' : 'Sigue disponible'}
          </>
        )}
      </button>
      <p className="text-center text-body-md text-on-surface-variant" role="status">
        {textoConfirmaciones(datos.n_confirmaciones)}
      </p>
      {pideSesion && cuenta === null && (
        <p className={AVISO}>
          Para confirmar necesitas una cuenta.{' '}
          <Link className={ENLACE} to="/ingresar" state={{ desde: ubicacion.pathname }}>
            Inicia sesión
          </Link>
        </p>
      )}
      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}
    </div>
  )
}
