import { Link } from 'react-router-dom'
import { AVISO, ENLACE, PAGINA, TITULO } from '../ui/estilos'

// Página enlazable desde el registro (PRD §11). El texto lo redacta el equipo;
// aquí no se inventa contenido legal.
export default function Terminos() {
  return (
    <section className={PAGINA}>
      <h2 className={TITULO}>Términos y condiciones</h2>
      <p className={AVISO}>Texto por redactar.</p>
      <p>
        <Link className={ENLACE} to="/registro">
          Volver al registro
        </Link>
      </p>
    </section>
  )
}
