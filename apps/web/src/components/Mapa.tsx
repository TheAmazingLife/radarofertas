import { useEffect, useRef } from 'react'
import { MapContainer, useMap, useMapEvents } from 'react-leaflet'
import { Link } from 'react-router-dom'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL, type Coordenadas } from '../lib/config'
import Agrupador from '../mapa/Agrupador'
import CapaBase from '../mapa/CapaBase'
import { distanciaM } from '../mapa/haversine'
import '../mapa/mapa.css'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'

interface SeguimientoProps {
  origen: Coordenadas | null
  centroConsultado: Coordenadas | null
  radioKm: number
  consultar: (centro: Coordenadas) => void
}

/**
 * Centra el mapa en la persona cuando llega su posición y, si el mapa se
 * mueve fuera del círculo ya cargado, consulta la zona nueva (RF-4 FA-1).
 */
function Seguimiento({ origen, centroConsultado, radioKm, consultar }: SeguimientoProps) {
  const mapa = useMap()
  const centrado = useRef(false)
  const ultimo = useRef(centroConsultado)
  ultimo.current = centroConsultado

  useEffect(() => {
    if (origen && !centrado.current) {
      centrado.current = true
      mapa.setView([origen.lat, origen.lon], ZOOM_INICIAL)
    }
  }, [mapa, origen])

  useMapEvents({
    moveend: () => {
      const cargado = ultimo.current
      if (!cargado) return
      const { lat, lng } = mapa.getCenter()
      const centro = { lat, lon: lng }
      if (distanciaM(cargado, centro) > radioKm * 1000) consultar(centro)
    },
  })

  return null
}

// Mapa de ofertas aprobadas y vigentes con marcadores agrupados (RF-4).
// Se ve sin cuenta (ADR-003).
export default function Mapa() {
  const {
    origen,
    esCentroPorDefecto,
    centroConsultado,
    radioKm,
    ofertas,
    cargando,
    error,
    consultar,
    recargar,
  } = useOfertasCercanas()
  const sinOfertas = !cargando && !error && ofertas.length === 0

  return (
    <div className="mapa-vista">
      <MapContainer
        className="mapa"
        center={[CENTRO_PREDEFINIDO.lat, CENTRO_PREDEFINIDO.lon]}
        zoom={ZOOM_INICIAL}
      >
        <CapaBase />
        <Agrupador ofertas={ofertas} />
        <Seguimiento
          origen={origen}
          centroConsultado={centroConsultado}
          radioKm={radioKm}
          consultar={consultar}
        />
      </MapContainer>
      <div className="mapa-vista__controles">
        {/* Recarga manual (P-36, ADR-006): lo aprobado se ve al recargar. */}
        <button
          className="boton mapa-vista__boton"
          type="button"
          onClick={recargar}
          disabled={cargando}
        >
          {cargando ? 'Cargando…' : 'Recargar'}
        </button>
        <Link className="boton mapa-vista__boton mapa-vista__enlace" to="/lista">
          Ver lista
        </Link>
        {error && (
          <p className="error mapa-vista__error" role="alert">
            {error}
          </p>
        )}
      </div>
      {(esCentroPorDefecto || sinOfertas) && (
        <div className="mapa-vista__avisos">
          {esCentroPorDefecto && (
            // Sin permiso de ubicación se explora desde el centro predefinido (RF-4).
            <p className="aviso mapa-vista__aviso">
              No tenemos tu ubicación: mostramos las ofertas alrededor de la Plaza de la
              Independencia.
            </p>
          )}
          {sinOfertas && (
            // RF-4 EX-1: el mapa vacío no debe parecer una falla.
            <p className="aviso mapa-vista__aviso" role="status">
              No hay ofertas cerca. <Link to="/publicar">Publica una</Link>.
            </p>
          )}
        </div>
      )}
    </div>
  )
}
