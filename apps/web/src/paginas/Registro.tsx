import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { BOTON_PRIMARIO, CAMPO, CONTROL, ENLACE, ERROR, FORMULARIO, PAGINA } from '../ui/estilos'
import Bienvenida from './Bienvenida'
import CampoContrasena from './CampoContrasena'
import { DESDE_REGISTRO } from './PaginaLegal'
import { conservarDesde, leerDesde, textoContexto } from './destino'

const LARGO_MINIMO = 8

// De la cuenta solo se piden el correo y la contraseña (Ley 21.719, PRD).
export default function Registro() {
  const { registrar } = useSesion()
  const navegar = useNavigate()
  const ubicacion = useLocation()
  // Al terminar vuelve a la pantalla de la que venía, igual que al ingresar.
  const desde = leerDesde(ubicacion.state)
  const estado = conservarDesde(desde)
  // Para que términos y privacidad ofrezcan volver aquí.
  const estadoLegal = { ...estado, [DESDE_REGISTRO]: true }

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
      navegar(desde ?? '/', { replace: true })
    } catch (causa) {
      setYaExiste(causa instanceof ErrorApi && causa.codigo === 409)
      setError(causa instanceof ErrorApi ? causa.message : 'Ocurrió un error. Inténtalo de nuevo.')
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className={PAGINA}>
      <Bienvenida titulo="Crear cuenta" contexto={textoContexto(desde, 'registro')}>
        <p className="text-body-lg text-on-surface-variant">
          Solo te pedimos un correo y una contraseña.
        </p>
      </Bienvenida>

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

        <CampoContrasena
          valor={password}
          onCambio={setPassword}
          autoComplete="new-password"
          minLength={LARGO_MINIMO}
          ayuda={`Al menos ${LARGO_MINIMO} caracteres.`}
        />

        <label className="flex min-h-12 cursor-pointer items-center gap-3 rounded-2xl bg-surface-container-low px-4 py-3 text-body-md">
          <input
            className="size-6 shrink-0 accent-primary"
            type="checkbox"
            checked={aceptaTerminos}
            onChange={(e) => setAceptaTerminos(e.target.checked)}
          />
          <span>
            Acepto los{' '}
            <Link className={ENLACE} to="/terminos" state={estadoLegal}>
              términos
            </Link>{' '}
            y la{' '}
            <Link className={ENLACE} to="/privacidad" state={estadoLegal}>
              política de privacidad
            </Link>
            .
          </span>
        </label>

        {error && (
          <p className={ERROR} role="alert">
            {error}{' '}
            {yaExiste && (
              <Link className={ENLACE} to="/ingresar" state={estado} replace>
                Ir a ingresar
              </Link>
            )}
          </p>
        )}

        <button className={`${BOTON_PRIMARIO} mt-space-sm min-h-14 w-full`} type="submit" disabled={enviando}>
          {enviando ? 'Creando cuenta…' : 'Crear cuenta'}
        </button>
      </form>

      <p className="text-center text-body-md text-on-surface-variant">
        ¿Ya tienes cuenta?{' '}
        <Link
          className={`${ENLACE} inline-flex min-h-12 items-center`}
          to="/ingresar"
          state={estado}
          replace
        >
          Ingresar
        </Link>
      </p>
    </section>
  )
}
