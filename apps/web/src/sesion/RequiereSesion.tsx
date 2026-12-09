// Guardia para las pantallas que exigen cuenta (publicar, cola de aprobación).
//
//   <Route path="/publicar" element={<RequiereSesion><Publicar /></RequiereSesion>} />
//
// Es solo presentación: quien autoriza de verdad es la API.

import type { ReactNode } from 'react'
import { Navigate, useLocation } from 'react-router-dom'
import { SimboloRadar } from '../ui/Marca'
import { useSesion } from './SesionContext'

interface Props {
  children: ReactNode
  /** Exige además el rol de moderador (cola de aprobación). */
  soloModerador?: boolean
}

export default function RequiereSesion({ children, soloModerador = false }: Props) {
  const { cuenta, cargando } = useSesion()
  const ubicacion = useLocation()

  if (cargando) {
    return (
      <div
        className="flex h-full min-h-60 flex-col items-center justify-center gap-space-md p-gutter text-body-md text-on-surface-variant"
        role="status"
      >
        <SimboloRadar tamano={56} animada />
        Revisando tu sesión…
      </div>
    )
  }
  if (cuenta === null) {
    // Se recuerda de dónde venía para volver después de ingresar.
    return <Navigate to="/ingresar" replace state={{ desde: ubicacion.pathname }} />
  }
  if (soloModerador && cuenta.rol !== 'moderador') {
    return <Navigate to="/" replace />
  }
  return <>{children}</>
}
