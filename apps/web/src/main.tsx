import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { BrowserRouter } from 'react-router-dom'
import 'leaflet/dist/leaflet.css'
import '@fontsource-variable/inter/wght.css'
import '@fontsource-variable/bricolage-grotesque/wght.css'
import './tema.css'
import App from './App'
import { SesionProvider } from './sesion/SesionContext'
import { registrarServiceWorker } from './pwa/registrar'

const raiz = document.getElementById('root')
if (!raiz) {
  throw new Error('Falta el elemento #root en index.html')
}

createRoot(raiz).render(
  <StrictMode>
    <BrowserRouter>
      <SesionProvider>
        <App />
      </SesionProvider>
    </BrowserRouter>
  </StrictMode>,
)

// Solo en producción: en desarrollo un service worker serviría código viejo.
if (import.meta.env.PROD) {
  registrarServiceWorker()
}
