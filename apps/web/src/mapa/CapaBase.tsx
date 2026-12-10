import { useReducer } from 'react'
import { TileLayer } from 'react-leaflet'
import { ESTADO_INICIAL, siguienteEstado } from './proveedorTeselas'

/**
 * Mapa base de OpenStreetMap; si fallan tres teselas seguidas, cambia a CARTO
 * (RF-4 EX-2, FR-010; research D9). La `key` obliga a montar una capa nueva
 * con la URL y la atribución del otro proveedor.
 *
 * Las teselas van algo desaturadas y aclaradas para que los pines coral y los
 * grupos resalten; el proveedor no cambia.
 */
export default function CapaBase() {
  const [estado, despachar] = useReducer(siguienteEstado, ESTADO_INICIAL)
  const { proveedor } = estado

  return (
    <TileLayer
      key={proveedor.nombre}
      url={proveedor.url}
      attribution={proveedor.atribucion}
      className="saturate-[0.55] brightness-[1.04] contrast-[0.96]"
      eventHandlers={{
        tileerror: () => despachar('error'),
        tileload: () => despachar('carga'),
      }}
    />
  )
}
