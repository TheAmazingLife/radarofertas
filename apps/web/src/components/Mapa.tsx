import { MapContainer, TileLayer } from 'react-leaflet'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL } from '../lib/config'

// Mapa base (RF-4). Todavía no carga ofertas ni agrupa marcadores.
export default function Mapa() {
  return (
    <MapContainer
      className="mapa"
      center={[CENTRO_PREDEFINIDO.lat, CENTRO_PREDEFINIDO.lon]}
      zoom={ZOOM_INICIAL}
    >
      <TileLayer
        url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
        attribution='&copy; colaboradores de <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
      />
    </MapContainer>
  )
}
