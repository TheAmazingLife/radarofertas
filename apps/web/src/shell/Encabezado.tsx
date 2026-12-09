import { ArrowLeft, CircleUserRound, LogIn, ShieldCheck } from 'lucide-react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { useSesion } from '../sesion/SesionContext'
import Marca from '../ui/Marca'
import { esPestana } from './rutas'

const ACCION =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-1.5 rounded-full px-3 text-label-lg text-inverse-on-surface/85 transition hover:bg-white/10 hover:text-white'

// Barra superior. En el mapa y la lista muestra la marca; en las demás
// pantallas agrega la flecha para volver.
export default function Encabezado() {
  const { cuenta } = useSesion()
  const { pathname } = useLocation()
  const navegar = useNavigate()
  // Si se llegó navegando dentro de la app (por ejemplo, de la lista a una
  // ficha), la flecha vuelve a la pantalla anterior; si no, al mapa.
  const hayAnterior = (window.history.state as { idx?: number } | null)?.idx

  return (
    <header className="foco-oscuro z-10 flex min-h-14 shrink-0 items-center justify-between gap-space-sm bg-primary px-gutter-sm pt-[env(safe-area-inset-top)] text-on-primary">
      <div className="flex min-w-0 items-center gap-space-xs">
        {!esPestana(pathname) && (
          <button
            className={ACCION}
            type="button"
            aria-label="Volver"
            onClick={() => (hayAnterior ? navegar(-1) : navegar('/'))}
          >
            <ArrowLeft aria-hidden="true" size={24} />
          </button>
        )}
        <h1 className="min-w-0">
          <Link className="flex min-h-12 items-center rounded-full pr-2" to="/" aria-label="RadarOfertas, ir al mapa">
            <Marca tamano={32} />
          </Link>
        </h1>
      </div>

      <div className="flex shrink-0 items-center">
        {cuenta?.rol === 'moderador' && (
          // En pantallas angostas queda solo el icono, para no cortar la marca.
          <Link className={ACCION} to="/moderacion" aria-label="Moderación">
            <ShieldCheck aria-hidden="true" size={20} className="text-primary-container" />
            <span className="max-sm:hidden">Moderación</span>
          </Link>
        )}
        {cuenta ? (
          // Cerrar sesión y eliminar la cuenta viven en /cuenta.
          <Link
            className={`${ACCION} ${pathname === '/cuenta' ? 'bg-white/10 text-white' : ''}`}
            to="/cuenta"
            aria-label="Mi cuenta"
          >
            <CircleUserRound aria-hidden="true" size={22} />
            <span className="max-sm:hidden">Mi cuenta</span>
          </Link>
        ) : pathname === '/ingresar' || pathname === '/registro' ? null : (
          <Link
            className="ml-1 inline-flex min-h-10 items-center gap-1.5 rounded-full bg-primary-container px-4 text-label-lg font-bold text-on-primary-container transition active:scale-95"
            to="/ingresar"
            state={{ desde: pathname }}
          >
            <LogIn aria-hidden="true" size={18} />
            Ingresar
          </Link>
        )}
      </div>
    </header>
  )
}
