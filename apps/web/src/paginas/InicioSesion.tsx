import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { BOTON_PRIMARIO, CAMPO, CONTROL, ENLACE, ERROR, FORMULARIO, PAGINA, TITULO } from '../ui/estilos'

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
    <section className={PAGINA}>
      <h2 className={TITULO}>Ingresar</h2>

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
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
        </label>

        {error && (
          <p className={ERROR} role="alert">
            {error}
          </p>
        )}

        <button className={BOTON_PRIMARIO} type="submit" disabled={enviando}>
          {enviando ? 'Ingresando…' : 'Ingresar'}
        </button>
      </form>

      <p className="text-body-md text-on-surface-variant">
        ¿No tienes cuenta?{' '}
        <Link className={ENLACE} to="/registro">
          Crear cuenta
        </Link>
      </p>
    </section>
  )
}
