import { Compass, Plus, Tag } from 'lucide-react'
import { Link, NavLink, useLocation } from 'react-router-dom'
import { esPestana } from './rutas'

function clasesPestana({ isActive }: { isActive: boolean }): string {
  return `flex min-h-12 min-w-16 flex-col items-center justify-center gap-0.5 text-label-md ${
    isActive ? 'text-primary' : 'text-on-surface-variant'
  }`
}

// Navegación inferior, al alcance del pulgar: mapa, publicar y lista. Solo se
// muestra en el mapa y la lista; las demás pantallas vuelven con la flecha de
// la barra superior.
export default function NavInferior() {
  const { pathname } = useLocation()
  if (!esPestana(pathname)) return null

  return (
    <nav
      aria-label="Principal"
      className="z-10 shrink-0 bg-surface pb-[env(safe-area-inset-bottom)] shadow-[0_-4px_12px_rgba(0,0,0,0.05)]"
    >
      <div className="flex h-16 items-center justify-around px-gutter">
        <NavLink className={clasesPestana} to="/" end>
          <Compass aria-hidden="true" size={24} />
          Mapa
        </NavLink>
        {/* Sin sesión, <RequiereSesion> lleva a ingresar y después vuelve a /publicar. */}
        <Link
          className="flex h-12 items-center gap-space-xs rounded-xl bg-primary-container px-space-lg text-title-md text-on-primary-container shadow-[0_4px_12px_rgba(213,61,33,0.35)] transition active:scale-95"
          to="/publicar"
        >
          <Plus aria-hidden="true" size={22} strokeWidth={2.5} />
          Publicar
        </Link>
        <NavLink className={clasesPestana} to="/lista">
          <Tag aria-hidden="true" size={24} />
          Lista
        </NavLink>
      </div>
    </nav>
  )
}
