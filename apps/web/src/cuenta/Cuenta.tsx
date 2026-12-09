// Pantalla /cuenta: la cuenta con sesión abierta, sus avisos, cerrar sesión y
// la baja voluntaria (SRS §5.3, P-31; API en la especificación 011).
//
// De la cuenta solo existen el correo y el rol (Ley 21.719, minimización): no
// hay nada más que mostrar ni que editar. Las ofertas propias están en
// /mis-publicaciones (P-33 reabierta, especificación 012).
//
// No va dentro de <RequiereSesion>: después de la baja la sesión ya no existe
// y la pantalla tiene que poder decir que la cuenta se eliminó.

import {
  ChevronRight,
  FileText,
  LayoutList,
  LogOut,
  Plus,
  ShieldCheck,
  ShieldAlert,
  Trash2,
  TriangleAlert,
} from 'lucide-react'
import type { LucideIcon } from 'lucide-react'
import { useState } from 'react'
import type { FormEvent } from 'react'
import { Link, Navigate, useNavigate } from 'react-router-dom'
import CampoContrasena from '../paginas/CampoContrasena'
import { avisoAdvertencias, textoSuspension } from '../publicar/aviso'
import { ErrorApi } from '../sesion/api'
import { useSesion } from '../sesion/SesionContext'
import { SimboloRadar } from '../ui/Marca'
import {
  AVISO,
  BOTON_PELIGRO,
  BOTON_PRIMARIO,
  BOTON_SECUNDARIO,
  ERROR,
  PAGINA,
  SOBRETITULO,
  TARJETA,
} from '../ui/estilos'
import { ContrasenaIncorrecta, eliminarCuenta } from './baja'

const FILA =
  'flex min-h-14 items-center gap-3 px-4 text-body-lg text-on-surface transition hover:bg-surface-container-low'

function Fila({ a, icono: Icono, children }: { a: string; icono: LucideIcon; children: string }) {
  return (
    <li>
      <Link className={FILA} to={a}>
        <Icono aria-hidden="true" size={20} className="shrink-0 text-on-surface-variant" />
        <span className="flex-1">{children}</span>
        <ChevronRight aria-hidden="true" size={18} className="text-on-surface-variant" />
      </Link>
    </li>
  )
}

export default function Cuenta() {
  const { cuenta, cargando, cerrar } = useSesion()
  const navegar = useNavigate()
  const [eliminada, setEliminada] = useState(false)

  if (eliminada) {
    return (
      <section className={`${PAGINA} items-center pt-space-xl text-center`}>
        <SimboloRadar tamano={64} />
        <h2 className="font-display text-headline-md">Tu cuenta fue eliminada</h2>
        <p className="text-body-lg text-on-surface-variant">
          Borramos tu correo, tu contraseña y todas tus ofertas con sus fotos. Gracias por
          haber sido parte de la comunidad.
        </p>
        <Link className={`${BOTON_PRIMARIO} w-full`} to="/" replace>
          Volver al mapa
        </Link>
      </section>
    )
  }

  if (cargando) {
    return (
      <section className={`${PAGINA} items-center pt-space-xl`} role="status">
        <SimboloRadar tamano={48} animada />
        <p className="text-body-md text-on-surface-variant">Revisando tu sesión…</p>
      </section>
    )
  }

  if (cuenta === null) {
    return <Navigate to="/ingresar" replace state={{ desde: '/cuenta' }} />
  }

  const advertencias = avisoAdvertencias(cuenta)
  const suspendida = cuenta.estado === 'suspendido'

  return (
    <section className={PAGINA}>
      <header className="flex items-center gap-space-md rounded-3xl bg-primary p-space-md text-on-primary">
        <span
          aria-hidden="true"
          className="flex size-14 shrink-0 items-center justify-center rounded-2xl bg-primary-container font-display text-headline-md text-on-primary-container uppercase"
        >
          {cuenta.email.charAt(0)}
        </span>
        <div className="flex min-w-0 flex-col gap-1">
          <h2 className="truncate font-display text-headline-sm text-white">{cuenta.email}</h2>
          <p className="flex flex-wrap gap-1.5">
            {cuenta.rol === 'moderador' && (
              <span className="inline-flex items-center gap-1 rounded-full bg-primary-container px-2.5 py-0.5 text-label-md text-on-primary-container">
                <ShieldCheck aria-hidden="true" size={13} />
                Moderación
              </span>
            )}
            <span
              className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-label-md ${
                suspendida ? 'bg-error-container text-on-error-container' : 'bg-white/10 text-white'
              }`}
            >
              {suspendida ? 'Sin poder publicar' : 'Cuenta activa'}
            </span>
          </p>
        </div>
      </header>

      {suspendida && (
        <p className={`${ERROR} flex items-start gap-2`} role="status">
          <ShieldAlert aria-hidden="true" className="mt-0.5 shrink-0" size={18} />
          {textoSuspension(cuenta)}
        </p>
      )}
      {advertencias && (
        <p
          className="flex items-start gap-2 rounded-2xl bg-tertiary-fixed px-4 py-3 text-body-md text-on-tertiary-fixed"
          role="status"
        >
          <TriangleAlert aria-hidden="true" className="mt-0.5 shrink-0" size={18} />
          {advertencias}
        </p>
      )}

      <nav aria-label="Accesos de la cuenta" className={`${TARJETA} overflow-hidden`}>
        <ul className="divide-y divide-outline-variant/50">
          <Fila a="/mis-publicaciones" icono={LayoutList}>
            Mis publicaciones
          </Fila>
          {!suspendida && (
            <Fila a="/publicar" icono={Plus}>
              Publicar una oferta
            </Fila>
          )}
          {cuenta.rol === 'moderador' && (
            <Fila a="/moderacion" icono={ShieldCheck}>
              Ofertas por revisar
            </Fila>
          )}
          <Fila a="/terminos" icono={FileText}>
            Términos de uso
          </Fila>
          <Fila a="/privacidad" icono={FileText}>
            Política de privacidad
          </Fila>
        </ul>
      </nav>

      <p className="text-body-sm text-on-surface-variant">
        De tu cuenta solo guardamos el correo. La contraseña se guarda como hash, nunca como texto. Tus ofertas se borran
        solas 24 horas después de publicarlas.
      </p>

      <button
        className={`${BOTON_SECUNDARIO} w-full`}
        type="button"
        onClick={() => {
          cerrar()
          navegar('/', { replace: true })
        }}
      >
        <LogOut aria-hidden="true" size={20} />
        Cerrar sesión
      </button>

      <EliminarCuenta
        onEliminada={() => {
          setEliminada(true)
          cerrar()
        }}
        // Un 401 que no es de contraseña: la sesión ya no sirve (vuelve a ingresar).
        onSesionInvalida={cerrar}
      />
    </section>
  )
}

function EliminarCuenta({
  onEliminada,
  onSesionInvalida,
}: {
  onEliminada: () => void
  onSesionInvalida: () => void
}) {
  const [abierto, setAbierto] = useState(false)
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [enviando, setEnviando] = useState(false)

  if (!abierto) {
    return (
      <button
        className="inline-flex min-h-12 cursor-pointer items-center justify-center gap-2 self-center rounded-full px-4 text-label-lg text-error underline decoration-2 underline-offset-4"
        type="button"
        onClick={() => setAbierto(true)}
      >
        <Trash2 aria-hidden="true" size={16} />
        Eliminar mi cuenta
      </button>
    )
  }

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    if (!password) {
      setError('Escribe tu contraseña para confirmar.')
      return
    }
    setEnviando(true)
    setError(null)
    try {
      await eliminarCuenta(password)
      onEliminada()
    } catch (causa) {
      if (
        causa instanceof ErrorApi &&
        causa.codigo === 401 &&
        !(causa instanceof ContrasenaIncorrecta)
      ) {
        onSesionInvalida()
        return
      }
      setError(causa instanceof ErrorApi ? causa.message : 'Ocurrió un error. Inténtalo de nuevo.')
      setEnviando(false)
    }
  }

  return (
    <form
      className="flex flex-col gap-space-md rounded-3xl bg-error-container/50 p-space-md ring-1 ring-error/30"
      onSubmit={enviar}
      noValidate
      aria-labelledby="titulo-baja"
    >
      <div className="flex flex-col gap-1">
        <p className={`${SOBRETITULO} text-error`}>No se puede deshacer</p>
        <h3 className="font-display text-headline-sm" id="titulo-baja">
          Eliminar mi cuenta
        </h3>
      </div>
      <ul className="flex list-disc flex-col gap-1 pl-5 text-body-md text-on-surface">
        <li>Se borran tu correo y tu contraseña.</li>
        <li>Se borran todas tus ofertas, también las pendientes, con sus fotos.</li>
        <li>Se borran tus reportes y confirmaciones.</li>
      </ul>
      <CampoContrasena
        valor={password}
        onCambio={setPassword}
        autoComplete="current-password"
        ayuda="Escribe tu contraseña para confirmar que eres tú."
      />
      {error && (
        <p className={ERROR} role="alert">
          {error}
        </p>
      )}
      <div className="grid grid-cols-2 gap-space-sm">
        <button
          className={BOTON_SECUNDARIO}
          type="button"
          onClick={() => {
            setAbierto(false)
            setPassword('')
            setError(null)
          }}
          disabled={enviando}
        >
          Cancelar
        </button>
        <button className={BOTON_PELIGRO} type="submit" disabled={enviando}>
          {enviando ? 'Eliminando…' : 'Eliminar'}
        </button>
      </div>
      <p className={`${AVISO} bg-transparent px-0 py-0 text-body-sm`}>
        Si solo quieres dejar de usar la app en este teléfono, usa «Cerrar sesión».
      </p>
    </form>
  )
}
