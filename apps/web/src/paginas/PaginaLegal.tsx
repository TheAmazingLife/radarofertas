import { ArrowLeft } from 'lucide-react'
import type { ReactNode } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { useSesion } from '../sesion/SesionContext'
import { AVISO, BOTON_SECUNDARIO, PAGINA, SOBRETITULO } from '../ui/estilos'
import { conservarDesde, leerDesde } from './destino'

/** Marca en `state` que se llegó desde el formulario de registro. */
export const DESDE_REGISTRO = 'deRegistro'

function vieneDelRegistro(state: unknown): boolean {
  return typeof state === 'object' && state !== null && DESDE_REGISTRO in state
}

// Términos y privacidad comparten la página. El texto lo redacta el equipo y
// llega como `children`; sin texto, la página avisa que está por redactar.
// Aquí no se inventa contenido legal.
export default function PaginaLegal({ titulo, children }: { titulo: string; children?: ReactNode }) {
  const { cuenta } = useSesion()
  const navegar = useNavigate()
  const { state } = useLocation()
  // Al volver, el registro sigue sabiendo a qué pantalla regresar.
  const desde = leerDesde(state)

  // "Volver al registro" solo si se viene de ahí o si no hay sesión (quien
  // abre el enlace directo sin cuenta probablemente va a crear una).
  const alRegistro = vieneDelRegistro(state) || cuenta === null
  const hayAnterior = ((window.history.state as { idx?: number } | null)?.idx ?? 0) > 0

  return (
    <section className={`${PAGINA} gap-space-lg`}>
      <header className="flex flex-col gap-1">
        <p className={SOBRETITULO}>RadarOfertas</p>
        <h2 className="font-display text-headline-lg-mobile">{titulo}</h2>
      </header>
      {children ?? <p className={AVISO}>Texto por redactar.</p>}
      {alRegistro ? (
        <Link className={`${BOTON_SECUNDARIO} self-start`} to="/registro" state={conservarDesde(desde)}>
          <ArrowLeft aria-hidden="true" size={18} />
          Volver al registro
        </Link>
      ) : (
        <button
          className={`${BOTON_SECUNDARIO} self-start`}
          type="button"
          onClick={() => (hayAnterior ? navegar(-1) : navegar('/cuenta'))}
        >
          <ArrowLeft aria-hidden="true" size={18} />
          Volver
        </button>
      )}
    </section>
  )
}
