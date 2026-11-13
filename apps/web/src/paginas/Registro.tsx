import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'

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
    <section className="pagina">
      <h2>Crear cuenta</h2>
      <p>Solo te pedimos un correo y una contraseña.</p>

      <form className="formulario" onSubmit={enviar} noValidate>
        <label className="campo">
          Correo
          <input
            type="email"
            autoComplete="email"
            inputMode="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </label>

        <label className="campo">
          Contraseña
          <input
            type="password"
            autoComplete="new-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            minLength={LARGO_MINIMO}
            required
          />
          <small>Al menos {LARGO_MINIMO} caracteres.</small>
        </label>

        <label className="casilla">
          <input
            type="checkbox"
            checked={aceptaTerminos}
            onChange={(e) => setAceptaTerminos(e.target.checked)}
          />
          <span>
            Acepto los <Link to="/terminos">términos</Link> y la{' '}
            <Link to="/privacidad">política de privacidad</Link>.
          </span>
        </label>

        {error && (
          <p className="error" role="alert">
            {error} {yaExiste && <Link to="/ingresar">Ir a ingresar</Link>}
          </p>
        )}

        <button className="boton" type="submit" disabled={enviando}>
          {enviando ? 'Creando cuenta…' : 'Crear cuenta'}
        </button>
      </form>

      <p>
        ¿Ya tienes cuenta? <Link to="/ingresar">Ingresar</Link>
      </p>
    </section>
  )
}
