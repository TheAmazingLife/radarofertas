import { useEffect, useRef } from 'react'
import { MapContainer, TileLayer, useMap, useMapEvents } from 'react-leaflet'
import { Link } from 'react-router-dom'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL, type Coordenadas } from '../lib/config'
import Agrupador from '../mapa/Agrupador'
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
  const { origen, centroConsultado, radioKm, ofertas, cargando, error, consultar, recargar } =
    useOfertasCercanas()

  return (
    <div className="mapa-vista">
      <MapContainer
        className="mapa"
        center={[CENTRO_PREDEFINIDO.lat, CENTRO_PREDEFINIDO.lon]}
        zoom={ZOOM_INICIAL}
      >
        <TileLayer
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          attribution='&copy; colaboradores de <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        />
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
    </div>
  )
}
