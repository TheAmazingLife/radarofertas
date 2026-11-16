// Guardia para las pantallas que exigen cuenta (publicar, cola de aprobación).
//
//   <Route path="/publicar" element={<RequiereSesion><Publicar /></RequiereSesion>} />
//
// Es solo presentación: quien autoriza de verdad es la API.

import type { ReactNode } from 'react'
import { Navigate, useLocation } from 'react-router-dom'
import { AVISO } from '../ui/estilos'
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
    return <p className={`${AVISO} m-gutter`}>Cargando…</p>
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
