import { MapContainer, Marker } from 'react-leaflet'
import type { Coordenadas } from '../lib/config'
import CapaBase from '../mapa/CapaBase'
import { PIN_OFERTA } from '../ui/pin'

// Vista fija y pequeña del pin, para el resumen del paso Detalles. No se puede
// mover ni enfocar: para cambiar el pin está el botón "Cambiar" (RF-3 EX-2).

const ZOOM = 16

export default function MiniMapa({ ubicacion }: { ubicacion: Coordenadas }) {
  return (
    <div aria-hidden="true" className="pointer-events-none h-full w-full">
      <MapContainer
        // El centro de MapContainer no cambia después de montarlo.
        key={`${ubicacion.lat},${ubicacion.lon}`}
        className="h-full w-full"
        center={[ubicacion.lat, ubicacion.lon]}
        zoom={ZOOM}
        zoomControl={false}
        attributionControl={false}
        dragging={false}
        touchZoom={false}
        doubleClickZoom={false}
        scrollWheelZoom={false}
        boxZoom={false}
        keyboard={false}
      >
        <CapaBase />
        <Marker position={[ubicacion.lat, ubicacion.lon]} icon={PIN_OFERTA} interactive={false} />
      </MapContainer>
    </div>
  )
}
