import { Link } from 'react-router-dom'
import { AVISO, ENLACE, PAGINA, TITULO } from '../ui/estilos'

// Página enlazable desde el registro (PRD §11). Debe estar publicada con su
// texto definitivo antes del 01-12-2026, cuando rige la Ley 21.719. El texto lo
// redacta el equipo; aquí no se inventa contenido legal.
export default function Privacidad() {
  return (
    <section className={PAGINA}>
      <h2 className={TITULO}>Política de privacidad</h2>
      <p className={AVISO}>Texto por redactar.</p>
      <p>
        <Link className={ENLACE} to="/registro">
          Volver al registro
        </Link>
      </p>
    </section>
  )
}
