// Pantalla "Mi cuenta" con la baja voluntaria (especificación 011).
// Decisiones en specs/011-baja-cuenta/research.md (D2 y D7).
//
// Va tras RequiereSesion. La baja pide la contraseña: si es errada, la API
// responde 403 y la sesión sigue. Si sale bien, se navega al mapa con el aviso
// y recién después se cierra la sesión local, para que RequiereSesion no mande
// a /ingresar.

import { Trash2 } from 'lucide-react'
import { useState } from 'react'
import type { FormEvent } from 'react'
import { useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { BOTON_PELIGRO, CAMPO, CONTROL, ERROR, PAGINA, SECCION, TITULO } from '../ui/estilos'
import { eliminarCuenta } from './api'
import { ESTADO_CUENTA_ELIMINADA } from './aviso'

const ERROR_GENERICO = 'No pudimos eliminar tu cuenta. Inténtalo de nuevo.'

export default function MiCuenta() {
  const { cuenta, cerrar } = useSesion()
  const navegar = useNavigate()
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [enviando, setEnviando] = useState(false)

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    if (!password) {
      setError('Escribe tu contraseña para confirmar.')
      return
    }

    setError(null)
    setEnviando(true)
    try {
      await eliminarCuenta(password)
      navegar('/', { replace: true, state: ESTADO_CUENTA_ELIMINADA })
      cerrar()
    } catch (causa) {
      setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
      setEnviando(false)
    }
  }

  return (
    <section className={PAGINA}>
      <h2 className={TITULO}>Mi cuenta</h2>
      {cuenta && (
        <p className="text-body-lg">
          Sesión abierta con <strong className="break-all">{cuenta.email}</strong>
        </p>
      )}

      <form className={SECCION} onSubmit={enviar} noValidate>
        <h3 className="text-title-md">Eliminar mi cuenta</h3>
        <p className="text-body-md text-on-surface-variant">
          Se borran de inmediato tu cuenta, tus ofertas con sus fotos, tus reportes y tus
          confirmaciones. <strong>No se puede deshacer.</strong> Podrás crear una cuenta nueva con
          el mismo correo, pero empezará de cero.
        </p>

        <label className={CAMPO}>
          Escribe tu contraseña para confirmar
          <input
            className={CONTROL}
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            aria-invalid={error !== null}
            required
          />
        </label>

        {error && (
          <p className={ERROR} role="alert">
            {error}
          </p>
        )}

        <button className={BOTON_PELIGRO} type="submit" disabled={enviando}>
          <Trash2 aria-hidden="true" size={20} />
          {enviando ? 'Eliminando…' : 'Eliminar mi cuenta'}
        </button>
      </form>
    </section>
  )
}
