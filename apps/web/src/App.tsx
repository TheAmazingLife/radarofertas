import { Suspense, lazy } from 'react'
import { Link, Route, Routes } from 'react-router-dom'
import Mapa from './components/Mapa'
import Lista from './lista/Lista'
import InicioSesion from './paginas/InicioSesion'
import Privacidad from './paginas/Privacidad'
import Registro from './paginas/Registro'
import Terminos from './paginas/Terminos'
import Publicar from './publicar/Publicar'
import RequiereSesion from './sesion/RequiereSesion'
import { useSesion } from './sesion/SesionContext'

// Página de prueba de la captura (002). Solo en desarrollo; se quita cuando
// la 003 monte el componente en /publicar.
const PruebaCaptura = lazy(() => import('./captura/PaginaPrueba'))

export default function App() {
  const { cuenta, cerrar } = useSesion()

  return (
    <div className="app">
      <header className="app__barra">
        <h1 className="app__titulo">
          <Link to="/">RadarOfertas</Link>
        </h1>
        {cuenta ? (
          <button className="app__accion" type="button" onClick={cerrar}>
            Cerrar sesión
          </button>
        ) : (
          <Link className="app__accion" to="/ingresar">
            Ingresar
          </Link>
        )}
      </header>
      <main className="app__contenido">
        <Routes>
          {/* El mapa se ve sin cuenta (ADR-003). */}
          <Route path="/" element={<Mapa />} />
          <Route path="/registro" element={<Registro />} />
          <Route path="/ingresar" element={<InicioSesion />} />
          <Route path="/terminos" element={<Terminos />} />
          <Route path="/privacidad" element={<Privacidad />} />
          <Route path="/publicar" element={<RequiereSesion><Publicar /></RequiereSesion>} />
          <Route path="/lista" element={<Lista />} />
          {import.meta.env.DEV && (
            <Route
              path="/captura"
              element={
                <Suspense fallback={null}>
                  <PruebaCaptura />
                </Suspense>
              }
            />
          )}
        </Routes>
      </main>
    </div>
  )
}
