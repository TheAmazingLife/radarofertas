// Posición, consulta y refresco de las ofertas cercanas (005, historia 1).
// Decisiones en specs/005-mapa-lista/research.md (D7 y D8).
//
// La posición de la persona queda solo en el estado de React: no se guarda en
// el navegador ni se registra (constitución II). Viaja a la API únicamente en
// el cuerpo de la consulta (FR-008).

import { useCallback, useEffect, useRef, useState } from 'react'
import { pedirPosicion } from '../captura/geolocalizar'
import { CENTRO_PREDEFINIDO, RADIO_POR_DEFECTO_KM, type Coordenadas } from '../lib/config'
import { ErrorApi } from '../sesion/api'
import { buscarCercanas, type OfertaCercana } from './api'

const ERROR_GENERICO = 'No pudimos cargar las ofertas. Inténtalo de nuevo.'

export interface OfertasCercanas {
  /** Desde dónde se miden las distancias: la persona o el centro predefinido. */
  origen: Coordenadas | null
  esCentroPorDefecto: boolean
  /** Centro de la última consulta; puede ser el del mapa, no el de la persona. */
  centroConsultado: Coordenadas | null
  radioKm: number
  ofertas: OfertaCercana[]
  cargando: boolean
  error: string | null
  consultar: (centro: Coordenadas) => void
  recargar: () => void
}

export function useOfertasCercanas(radioKm: number = RADIO_POR_DEFECTO_KM): OfertasCercanas {
  const [origen, setOrigen] = useState<Coordenadas | null>(null)
  const [esCentroPorDefecto, setEsCentroPorDefecto] = useState(false)
  const [centroConsultado, setCentroConsultado] = useState<Coordenadas | null>(null)
  const [ofertas, setOfertas] = useState<OfertaCercana[]>([])
  const [cargando, setCargando] = useState(true)
  const [error, setError] = useState<string | null>(null)

  // Solo la respuesta de la última consulta cambia el estado: si la persona
  // mueve el mapa dos veces seguidas, la primera respuesta se descarta.
  const ultimaSolicitud = useRef(0)
  const centroActual = useRef<Coordenadas | null>(null)

  const consultar = useCallback(
    (centro: Coordenadas) => {
      const solicitud = ++ultimaSolicitud.current
      centroActual.current = centro
      setCentroConsultado(centro)
      setCargando(true)
      setError(null)
      buscarCercanas(centro, radioKm)
        .then((resultado) => {
          if (solicitud === ultimaSolicitud.current) setOfertas(resultado)
        })
        .catch((causa: unknown) => {
          if (solicitud === ultimaSolicitud.current) {
            setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
          }
        })
        .finally(() => {
          if (solicitud === ultimaSolicitud.current) setCargando(false)
        })
    },
    [radioKm],
  )

  const recargar = useCallback(() => {
    if (centroActual.current) consultar(centroActual.current)
  }, [consultar])

  // La versión vigente de `consultar`, para los efectos que no deben volver a
  // correr cuando cambia el radio.
  const consultarVigente = useRef(consultar)
  consultarVigente.current = consultar

  // Al abrir: la posición del dispositivo o, sin ella, el centro predefinido
  // (RF-4, RF-5 FA-1). Se pide una sola vez por pantalla.
  useEffect(() => {
    let vigente = true
    pedirPosicion()
      .then(({ lat, lon }): Coordenadas | null => ({ lat, lon }))
      .catch(() => null)
      .then((posicion) => {
        if (!vigente) return
        const punto = posicion ?? CENTRO_PREDEFINIDO
        setOrigen(punto)
        setEsCentroPorDefecto(posicion === null)
        consultarVigente.current(punto)
      })
    return () => {
      vigente = false
    }
  }, [])

  // Al cambiar el radio (RF-6) se consulta de nuevo la misma zona, sin volver
  // a pedir la posición. Antes de la primera consulta no hay zona que repetir.
  const radioAnterior = useRef(radioKm)
  useEffect(() => {
    if (radioAnterior.current === radioKm) return
    radioAnterior.current = radioKm
    recargar()
  }, [radioKm, recargar])

  // Al volver a la aplicación se consulta de nuevo (P-36, ADR-006).
  useEffect(() => {
    const alCambiarVisibilidad = () => {
      if (document.visibilityState === 'visible') recargar()
    }
    document.addEventListener('visibilitychange', alCambiarVisibilidad)
    return () => document.removeEventListener('visibilitychange', alCambiarVisibilidad)
  }, [recargar])

  return {
    origen,
    esCentroPorDefecto,
    centroConsultado,
    radioKm,
    ofertas,
    cargando,
    error,
    consultar,
    recargar,
  }
}
