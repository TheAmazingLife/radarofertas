import { RefreshCw } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { MapContainer, useMap, useMapEvents } from 'react-leaflet'
import { Link } from 'react-router-dom'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL, type Coordenadas } from '../lib/config'
import Agrupador from '../mapa/Agrupador'
import CapaBase from '../mapa/CapaBase'
import { distanciaM } from '../mapa/haversine'
import TarjetaOferta from '../mapa/TarjetaOferta'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'
import { AVISO, BOTON_FLOTANTE, ENLACE, ERROR } from '../ui/estilos'

interface SeguimientoProps {
  origen: Coordenadas | null
  centroConsultado: Coordenadas | null
  radioKm: number
  consultar: (centro: Coordenadas) => void
  /** Tocar el mapa fuera de un pin cierra la tarjeta abierta. */
  onTocarMapa: () => void
}

/**
 * Centra el mapa en la persona cuando llega su posición y, si el mapa se
 * mueve fuera del círculo ya cargado, consulta la zona nueva (RF-4 FA-1).
 */
function Seguimiento({
  origen,
  centroConsultado,
  radioKm,
  consultar,
  onTocarMapa,
}: SeguimientoProps) {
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
    click: onTocarMapa,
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
  const [elegidaId, setElegidaId] = useState<string | null>(null)
  // Si la oferta elegida ya no viene en la consulta, la tarjeta se cierra sola.
  const elegida = ofertas.find((oferta) => oferta.id === elegidaId) ?? null

  return (
    <div className="relative h-full">
      <MapContainer
        className="h-full w-full"
        center={[CENTRO_PREDEFINIDO.lat, CENTRO_PREDEFINIDO.lon]}
        zoom={ZOOM_INICIAL}
      >
        <CapaBase />
        <Agrupador
          ofertas={ofertas}
          elegidaId={elegida?.id ?? null}
          onElegir={(oferta) => setElegidaId(oferta.id)}
        />
        <Seguimiento
          origen={origen}
          centroConsultado={centroConsultado}
          radioKm={radioKm}
          consultar={consultar}
          onTocarMapa={() => setElegidaId(null)}
        />
      </MapContainer>

      {/* Sobre las capas de Leaflet, que llegan hasta z-index 1000. A la
          izquierda queda libre el control de zoom. */}
      <div className="pointer-events-none absolute left-[60px] right-3 top-3 z-[1000] flex items-start justify-between gap-space-sm">
        <div className="flex min-w-0 flex-col items-start gap-space-sm">
          {!sinOfertas && !error && (
            <p
              className="pointer-events-auto flex items-center gap-1.5 rounded-full bg-surface-container-lowest px-3 py-1.5 text-label-md shadow-sm"
              role="status"
            >
              <span aria-hidden="true" className="size-2 rounded-full bg-primary" />
              {cargando
                ? 'Cargando ofertas…'
                : `${ofertas.length} ${ofertas.length === 1 ? 'oferta' : 'ofertas'} a ${radioKm} km o menos`}
            </p>
          )}
          {error && (
            <p className={`${ERROR} pointer-events-auto shadow-md`} role="alert">
              {error}
            </p>
          )}
          {esCentroPorDefecto && (
            // Sin permiso de ubicación se explora desde el centro predefinido (RF-4).
            <p className={`${AVISO} pointer-events-auto shadow-md`}>
              No tenemos tu ubicación: mostramos las ofertas alrededor de la Plaza de la
              Independencia.
            </p>
          )}
          {sinOfertas && (
            // RF-4 EX-1: el mapa vacío no debe parecer una falla.
            <p className={`${AVISO} pointer-events-auto shadow-md`} role="status">
              No hay ofertas cerca.{' '}
              <Link className={ENLACE} to="/publicar">
                Publica una
              </Link>
              .
            </p>
          )}
        </div>
        {/* Recarga manual (P-36, ADR-006): lo aprobado se ve al recargar. */}
        <button
          className={`${BOTON_FLOTANTE} pointer-events-auto shrink-0`}
          type="button"
          onClick={recargar}
          disabled={cargando}
          aria-label={cargando ? 'Cargando ofertas' : 'Recargar ofertas'}
        >
          <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={22} />
        </button>
      </div>

      {/* Abajo, sobre la atribución del mapa base. */}
      {elegida && (
        <div className="pointer-events-none absolute inset-x-3 bottom-7 z-[1000]">
          <TarjetaOferta
            oferta={elegida}
            distanciaM={origen ? distanciaM(origen, elegida) : null}
            onCerrar={() => setElegidaId(null)}
          />
        </div>
      )}
    </div>
  )
}
