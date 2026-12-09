import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { BOTON_PRIMARIO, CAMPO, CONTROL, ENLACE, ERROR, FORMULARIO, PAGINA } from '../ui/estilos'
import Bienvenida from './Bienvenida'
import CampoContrasena from './CampoContrasena'
import { conservarDesde, leerDesde, textoContexto } from './destino'

export default function InicioSesion() {
  const { iniciar } = useSesion()
  const navegar = useNavigate()
  const ubicacion = useLocation()
  // Si llegó desde otra pantalla (RequiereSesion, Reportar o el encabezado),
  // vuelve a ella; el enlace a registro conserva ese destino.
  const desde = leerDesde(ubicacion.state)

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
      navegar(desde ?? '/', { replace: true })
    } catch (causa) {
      setError(causa instanceof ErrorApi ? causa.message : 'Ocurrió un error. Inténtalo de nuevo.')
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className={PAGINA}>
      <Bienvenida titulo="Ingresar" contexto={textoContexto(desde, 'ingresar')} />

      <form className={FORMULARIO} onSubmit={enviar} noValidate>
        <label className={CAMPO}>
          Correo
          <input
            className={CONTROL}
            type="email"
            autoComplete="email"
            inputMode="email"
            autoCapitalize="none"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
        </label>

        <CampoContrasena valor={password} onCambio={setPassword} autoComplete="current-password" />

        {error && (
          <p className={ERROR} role="alert">
            {error}
          </p>
        )}

        <button className={`${BOTON_PRIMARIO} mt-space-sm min-h-14 w-full`} type="submit" disabled={enviando}>
          {enviando ? 'Ingresando…' : 'Ingresar'}
        </button>
      </form>

      <p className="text-center text-body-md text-on-surface-variant">
        ¿No tienes cuenta?{' '}
        <Link
          className={`${ENLACE} inline-flex min-h-12 items-center`}
          to="/registro"
          state={conservarDesde(desde)}
          replace
        >
          Crear cuenta
        </Link>
      </p>
    </section>
  )
}
