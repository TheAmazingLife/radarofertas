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
import Cola from './moderacion/Cola'

const PruebaCaptura = lazy(() => import('./captura/PaginaPrueba'))

export default function App() {
  const { cuenta, cerrar } = useSesion()

  return (
    <div className="app">
      <header className="app__barra">
        <h1 className="app__titulo">
          <Link to="/">RadarOfertas</Link>
        </h1>
        
        {/* Sin sesión, <RequiereSesion> lleva a ingresar y después vuelve a /publicar. */}
        <Link className="app__accion" to="/publicar">
          Publicar
        </Link>

        {cuenta?.rol === 'moderador' && (
          <Link className="app__accion" to="/moderacion">
            Moderación
          </Link>
        )}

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
          <Route path="/" element={<Mapa />} />
          <Route path="/registro" element={<Registro />} />
          <Route path="/ingresar" element={<InicioSesion />} />
          <Route path="/terminos" element={<Terminos />} />
          <Route path="/privacidad" element={<Privacidad />} />
          <Route path="/publicar" element={<RequiereSesion><Publicar /></RequiereSesion>} />
          <Route path="/lista" element={<Lista />} />
          <Route path="/moderacion" element={<RequiereSesion soloModerador><Cola /></RequiereSesion>} />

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