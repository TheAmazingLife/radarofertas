import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { BOTON_PRIMARIO, CAMPO, CONTROL, ENLACE, ERROR, FORMULARIO, PAGINA, TITULO } from '../ui/estilos'

const LARGO_MINIMO = 8

export default function Registro() {
  const { registrar } = useSesion()
  const navegar = useNavigate()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [aceptaTerminos, setAceptaTerminos] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [yaExiste, setYaExiste] = useState(false)
  const [enviando, setEnviando] = useState(false)

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    setYaExiste(false)

    if (!email.includes('@')) {
      setError('Escribe un correo válido.')
      return
    }
    if (password.length < LARGO_MINIMO) {
      setError(`La contraseña debe tener al menos ${LARGO_MINIMO} caracteres.`)
      return
    }
    if (!aceptaTerminos) {
      setError('Para crear la cuenta debes aceptar los términos y la política de privacidad.')
      return
    }

    setError(null)
    setEnviando(true)
    try {
      await registrar(email, password, aceptaTerminos)
      navegar('/', { replace: true })
    } catch (causa) {
      setYaExiste(causa instanceof ErrorApi && causa.codigo === 409)
      setError(causa instanceof ErrorApi ? causa.message : 'Ocurrió un error. Inténtalo de nuevo.')
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className={PAGINA}>
      <h2 className={TITULO}>Crear cuenta</h2>
      <p className="text-body-md text-on-surface-variant">
        Solo te pedimos un correo y una contraseña.
      </p>

      <form className={FORMULARIO} onSubmit={enviar} noValidate>
        <label className={CAMPO}>
          Correo
          <input
            className={CONTROL}
            type="email"
            autoComplete="email"
            inputMode="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </label>

        <label className={CAMPO}>
          Contraseña
          <input
            className={CONTROL}
            type="password"
            autoComplete="new-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            minLength={LARGO_MINIMO}
            required
          />
          <small className="text-body-sm">Al menos {LARGO_MINIMO} caracteres.</small>
        </label>

        <label className="flex min-h-12 items-center gap-3 text-body-md">
          <input
            className="size-6 shrink-0 accent-primary"
            type="checkbox"
            checked={aceptaTerminos}
            onChange={(e) => setAceptaTerminos(e.target.checked)}
          />
          <span>
            Acepto los{' '}
            <Link className={ENLACE} to="/terminos">
              términos
            </Link>{' '}
            y la{' '}
            <Link className={ENLACE} to="/privacidad">
              política de privacidad
            </Link>
            .
          </span>
        </label>

        {error && (
          <p className={ERROR} role="alert">
            {error}{' '}
            {yaExiste && (
              <Link className={ENLACE} to="/ingresar">
                Ir a ingresar
              </Link>
            )}
          </p>
        )}

        <button className={BOTON_PRIMARIO} type="submit" disabled={enviando}>
          {enviando ? 'Creando cuenta…' : 'Crear cuenta'}
        </button>
      </form>

      <p className="text-body-md text-on-surface-variant">
        ¿Ya tienes cuenta?{' '}
        <Link className={ENLACE} to="/ingresar">
          Ingresar
        </Link>
      </p>
    </section>
  )
}
