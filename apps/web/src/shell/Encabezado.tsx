import { ArrowLeft, LogIn, LogOut, Radar, ShieldCheck, UserRound } from 'lucide-react'
import { Link, useLocation } from 'react-router-dom'
import { useSesion } from '../sesion/SesionContext'
import { esPestana } from './rutas'

const ACCION =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-1.5 rounded-full px-2 text-label-lg text-on-surface-variant'

// Barra superior. En el mapa y la lista muestra la marca; en las demás
// pantallas agrega la flecha para volver al mapa.
export default function Encabezado() {
  const { cuenta, cerrar } = useSesion()
  const { pathname } = useLocation()

  return (
    <header className="z-10 flex min-h-14 shrink-0 items-center justify-between gap-space-sm bg-surface px-gutter-sm pt-[env(safe-area-inset-top)] shadow-[0_1px_8px_rgba(0,0,0,0.06)]">
      <div className="flex min-w-0 items-center gap-space-xs">
        {!esPestana(pathname) && (
          <Link className={ACCION} to="/" aria-label="Volver al mapa">
            <ArrowLeft aria-hidden="true" size={24} />
          </Link>
        )}
        <h1 className="min-w-0">
          <Link className="flex min-h-12 items-center gap-space-sm" to="/">
            <span className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-primary-container text-on-primary-container">
              <Radar aria-hidden="true" size={20} />
            </span>
            <span className="truncate text-title-md font-bold">RadarOfertas</span>
          </Link>
        </h1>
      </div>

      <div className="flex shrink-0 items-center">
        {cuenta?.rol === 'moderador' && (
          // En pantallas angostas queda solo el icono, para no cortar la marca.
          <Link className={ACCION} to="/moderacion" aria-label="Moderación">
            <ShieldCheck aria-hidden="true" size={20} />
            <span className="max-sm:hidden">Moderación</span>
          </Link>
        )}
        {cuenta && (
          // Mi cuenta y la baja voluntaria (especificación 011).
          <Link className={ACCION} to="/cuenta" aria-label="Mi cuenta">
            <UserRound aria-hidden="true" size={20} />
            <span className="max-sm:hidden">Cuenta</span>
          </Link>
        )}
        {cuenta ? (
          <button className={ACCION} type="button" onClick={cerrar}>
            <LogOut aria-hidden="true" size={20} />
            Salir
          </button>
        ) : (
          <Link className={ACCION} to="/ingresar">
            <LogIn aria-hidden="true" size={20} />
            Ingresar
          </Link>
        )}
      </div>
    </header>
  )
}
