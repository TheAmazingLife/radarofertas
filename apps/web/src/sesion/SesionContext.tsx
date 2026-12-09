// Estado de sesión para toda la aplicación.
// Contrato en specs/001-cuentas-sesion/contracts/identidad.md.

import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react'
import type { ReactNode } from 'react'
import { borrarToken, guardarToken, leerToken } from './almacen'
import * as api from './api'
import type { Cuenta, SesionAbierta } from './api'

interface Sesion {
  /** La cuenta con sesión abierta, o null si no hay sesión. */
  cuenta: Cuenta | null
  /** Verdadero mientras se comprueba si había una sesión guardada. */
  cargando: boolean
  registrar: (email: string, password: string, aceptaTerminos: boolean) => Promise<void>
  iniciar: (email: string, password: string) => Promise<void>
  cerrar: () => void
  /** Vuelve a leer la cuenta (estado, advertencias y suspensión; P-33). */
  refrescar: () => Promise<void>
}

const SesionContext = createContext<Sesion | null>(null)

export function SesionProvider({ children }: { children: ReactNode }) {
  const [cuenta, setCuenta] = useState<Cuenta | null>(null)
  const [cargando, setCargando] = useState(() => leerToken() !== null)

  const abrir = useCallback((sesion: SesionAbierta) => {
    guardarToken(sesion.token)
    setCuenta(sesion.cuenta)
  }, [])

  const cerrar = useCallback(() => {
    borrarToken()
    setCuenta(null)
  }, [])

  // Si la API rechaza el token en cualquier solicitud, se cierra la sesión local.
  useEffect(() => {
    api.avisarAlPerderSesion(() => setCuenta(null))
    return () => api.avisarAlPerderSesion(() => {})
  }, [])

  // Al cargar la aplicación se restablece la sesión guardada, si sigue vigente.
  useEffect(() => {
    if (leerToken() === null) {
      return
    }
    let vigente = true
    api
      .obtenerCuenta()
      .then((recuperada) => {
        if (vigente) setCuenta(recuperada)
      })
      .catch(() => {
        // Un 401 ya borró el token; sin conexión se conserva para el próximo intento.
      })
      .finally(() => {
        if (vigente) setCargando(false)
      })
    return () => {
      vigente = false
    }
  }, [])

  const refrescar = useCallback(async () => {
    if (leerToken() === null) return
    try {
      setCuenta(await api.obtenerCuenta())
    } catch {
      // Un 401 ya cerró la sesión; sin conexión se conserva lo que había.
    }
  }, [])

  const sesion = useMemo<Sesion>(
    () => ({
      cuenta,
      cargando,
      registrar: async (email, password, aceptaTerminos) =>
        abrir(await api.registrar(email, password, aceptaTerminos)),
      iniciar: async (email, password) => abrir(await api.iniciarSesion(email, password)),
      cerrar,
      refrescar,
    }),
    [cuenta, cargando, abrir, cerrar, refrescar],
  )

  return <SesionContext.Provider value={sesion}>{children}</SesionContext.Provider>
}

export function useSesion(): Sesion {
  const sesion = useContext(SesionContext)
  if (sesion === null) {
    throw new Error('useSesion debe usarse dentro de <SesionProvider>')
  }
  return sesion
}
