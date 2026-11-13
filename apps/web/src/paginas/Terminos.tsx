import { Link } from 'react-router-dom'

// Página enlazable desde el registro (PRD §11). El texto lo redacta el equipo;
// aquí no se inventa contenido legal.
export default function Terminos() {
  return (
    <section className="pagina">
      <h2>Términos y condiciones</h2>
      <p className="aviso">Texto por redactar.</p>
      <p>
        <Link to="/registro">Volver al registro</Link>
      </p>
    </section>
  )
}
