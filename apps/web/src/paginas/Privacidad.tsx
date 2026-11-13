import { Link } from 'react-router-dom'

// Página enlazable desde el registro (PRD §11). Debe estar publicada con su
// texto definitivo antes del 01-12-2026, cuando rige la Ley 21.719. El texto lo
// redacta el equipo; aquí no se inventa contenido legal.
export default function Privacidad() {
  return (
    <section className="pagina">
      <h2>Política de privacidad</h2>
      <p className="aviso">Texto por redactar.</p>
      <p>
        <Link to="/registro">Volver al registro</Link>
      </p>
    </section>
  )
}
