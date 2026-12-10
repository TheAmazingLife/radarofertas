import { List, Map as IconoMapa, Plus } from 'lucide-react'
import type { ReactNode } from 'react'
import { Link, NavLink, useLocation } from 'react-router-dom'
import { esPestana } from './rutas'

function clasesPestana({ isActive }: { isActive: boolean }): string {
  return `group flex min-h-12 min-w-20 flex-col items-center justify-center gap-1 text-label-md transition ${
    isActive ? 'text-on-surface' : 'text-on-surface-variant'
  }`
}

function Icono({ activa, children }: { activa: boolean; children: ReactNode }) {
  return (
    <span
      className={`flex h-8 w-14 items-center justify-center rounded-full transition ${
        activa ? 'bg-primary text-primary-container' : 'group-hover:bg-surface-container'
      }`}
    >
      {children}
    </span>
  )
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
      className="z-10 shrink-0 border-t border-outline-variant/50 bg-surface-bright pb-[env(safe-area-inset-bottom)]"
    >
      <div className="mx-auto flex h-[4.5rem] max-w-md items-center justify-around px-gutter">
        <NavLink className={clasesPestana} to="/" end>
          {({ isActive }) => (
            <>
              <Icono activa={isActive}>
                <IconoMapa aria-hidden="true" size={22} />
              </Icono>
              Mapa
            </>
          )}
        </NavLink>
        {/* Sin sesión, <RequiereSesion> lleva a ingresar y después vuelve a /publicar. */}
        <Link
          className="-mt-7 flex flex-col items-center gap-1 text-label-md font-bold text-on-surface"
          to="/publicar"
        >
          <span className="flex size-16 items-center justify-center rounded-[1.4rem] bg-primary-container text-on-primary-container shadow-[0_10px_24px_-8px_rgba(110,150,0,0.8)] ring-4 ring-surface-bright transition active:scale-95">
            <Plus aria-hidden="true" size={30} strokeWidth={2.75} />
          </span>
          Publicar
        </Link>
        <NavLink className={clasesPestana} to="/lista">
          {({ isActive }) => (
            <>
              <Icono activa={isActive}>
                <List aria-hidden="true" size={22} />
              </Icono>
              Lista
            </>
          )}
        </NavLink>
      </div>
    </nav>
  )
}
