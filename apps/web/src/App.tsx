import { Suspense, lazy } from 'react'
import { Route, Routes } from 'react-router-dom'
import Mapa from './components/Mapa'
import Cuenta from './cuenta/Cuenta'
import MisPublicaciones from './cuenta/MisPublicaciones'
import Ficha from './ficha/Ficha'
import Lista from './lista/Lista'
import InicioSesion from './paginas/InicioSesion'
import Privacidad from './paginas/Privacidad'
import Registro from './paginas/Registro'
import Terminos from './paginas/Terminos'
import Publicar from './publicar/Publicar'
import RequiereSesion from './sesion/RequiereSesion'
import Encabezado from './shell/Encabezado'
import NavInferior from './shell/NavInferior'
import Cola from './moderacion/Cola'

const PruebaCaptura = lazy(() => import('./captura/PaginaPrueba'))

export default function App() {
  return (
    <div className="flex h-full flex-col">
      <Encabezado />
      <main className="isolate min-h-0 flex-1 overflow-y-auto">
        <Routes>
          <Route path="/" element={<Mapa />} />
          <Route path="/registro" element={<Registro />} />
          <Route path="/ingresar" element={<InicioSesion />} />
          <Route path="/terminos" element={<Terminos />} />
          <Route path="/privacidad" element={<Privacidad />} />
          <Route path="/publicar" element={<RequiereSesion><Publicar /></RequiereSesion>} />
          <Route path="/lista" element={<Lista />} />
          <Route path="/cuenta" element={<Cuenta />} />
          <Route
            path="/mis-publicaciones"
            element={<RequiereSesion><MisPublicaciones /></RequiereSesion>}
          />
          <Route path="/oferta/:id" element={<Ficha />} />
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
      <NavInferior />
    </div>
  )
}