import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'

export default function InicioSesion() {
  const { iniciar } = useSesion()
  const navegar = useNavigate()
  const ubicacion = useLocation()
  // Si llegó desde una pantalla protegida, vuelve a ella (ver RequiereSesion).
  const destino = (ubicacion.state as { desde?: string } | null)?.desde ?? '/'

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [enviando, setEnviando] = useState(false)

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    if (!email || !password) {
      setError('Escribe tu correo y tu contraseña.')
      return
    }

    setError(null)
    setEnviando(true)
    try {
      await iniciar(email, password)
      navegar(destino, { replace: true })
    } catch (causa) {
      setError(causa instanceof ErrorApi ? causa.message : 'Ocurrió un error. Inténtalo de nuevo.')
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className="pagina">
      <h2>Ingresar</h2>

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
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
        </label>

        {error && (
          <p className="error" role="alert">
            {error}
          </p>
        )}

        <button className="boton" type="submit" disabled={enviando}>
          {enviando ? 'Ingresando…' : 'Ingresar'}
        </button>
      </form>

      <p>
        ¿No tienes cuenta? <Link to="/registro">Crear cuenta</Link>
      </p>
    </section>
  )
}
