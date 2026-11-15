import { useReducer } from 'react'
import { TileLayer } from 'react-leaflet'
import { ESTADO_INICIAL, siguienteEstado } from './proveedorTeselas'

/**
 * Mapa base de OpenStreetMap; si fallan tres teselas seguidas, cambia a CARTO
 * (RF-4 EX-2, FR-010; research D9). La `key` obliga a montar una capa nueva
 * con la URL y la atribución del otro proveedor.
 */
export default function CapaBase() {
  const [estado, despachar] = useReducer(siguienteEstado, ESTADO_INICIAL)
  const { proveedor } = estado

  return (
    <TileLayer
      key={proveedor.nombre}
      url={proveedor.url}
      attribution={proveedor.atribucion}
      eventHandlers={{
        tileerror: () => despachar('error'),
        tileload: () => despachar('carga'),
      }}
    />
  )
}
