import { ArrowLeft } from 'lucide-react'
import { Link, useLocation } from 'react-router-dom'
import { AVISO, BOTON_SECUNDARIO, PAGINA, SOBRETITULO } from '../ui/estilos'
import { conservarDesde, leerDesde } from './destino'

// Página enlazable desde el registro (PRD §11). Debe estar publicada con su
// texto definitivo antes del 01-12-2026, cuando rige la Ley 21.719. El texto lo
// redacta el equipo; aquí no se inventa contenido legal.
export default function Privacidad() {
  // Al volver, el registro sigue sabiendo a qué pantalla regresar.
  const desde = leerDesde(useLocation().state)

  return (
    <section className={`${PAGINA} gap-space-lg`}>
      <header className="flex flex-col gap-1">
        <p className={SOBRETITULO}>RadarOfertas</p>
        <h2 className="font-display text-headline-lg-mobile">Política de privacidad</h2>
      </header>
      <p className={AVISO}>Texto por redactar.</p>
      <Link className={`${BOTON_SECUNDARIO} self-start`} to="/registro" state={conservarDesde(desde)}>
        <ArrowLeft aria-hidden="true" size={18} />
        Volver al registro
      </Link>
    </section>
  )
}
