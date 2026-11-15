import L from 'leaflet'
// Después de leaflet: el plugin se cuelga de `window.L`, que leaflet expone.
import 'leaflet.markercluster'
import 'leaflet.markercluster/dist/MarkerCluster.css'
import 'leaflet.markercluster/dist/MarkerCluster.Default.css'
import { useEffect, useRef } from 'react'
import { useMap } from 'react-leaflet'
import type { OfertaCercana } from './api'

// Pin propio, dibujado con CSS: las imágenes por defecto de Leaflet no
// resuelven bien su ruta al empaquetar (mismo criterio que la 002). El área
// de toque mide 48 × 48 px (RNF-U-3).
const ICONO_OFERTA = L.divIcon({
  className: 'mapa__pin',
  iconSize: [48, 48],
  iconAnchor: [24, 44],
  popupAnchor: [0, -40],
})

/**
 * Contenido del popup armado con nodos y textContent, nunca con HTML: la
 * descripción la escribe quien publica.
 */
function contenidoPopup(oferta: OfertaCercana): HTMLElement {
  const caja = document.createElement('div')
  caja.className = 'mapa__popup'
  const categoria = document.createElement('p')
  categoria.className = 'mapa__popup-categoria'
  categoria.textContent = oferta.categoria.nombre
  const descripcion = document.createElement('p')
  descripcion.className = 'mapa__popup-descripcion'
  descripcion.textContent = oferta.descripcion
  caja.append(categoria, descripcion)
  return caja
}

interface Props {
  ofertas: OfertaCercana[]
}

/** Marcadores agrupados con Leaflet.markercluster (RF-4, FR-004; research D6). */
export default function Agrupador({ ofertas }: Props) {
  const mapa = useMap()
  const grupo = useRef<L.MarkerClusterGroup | null>(null)

  useEffect(() => {
    const capa = L.markerClusterGroup({ showCoverageOnHover: false })
    grupo.current = capa
    mapa.addLayer(capa)
    return () => {
      mapa.removeLayer(capa)
      grupo.current = null
    }
  }, [mapa])

  useEffect(() => {
    const capa = grupo.current
    if (!capa) return
    capa.clearLayers()
    capa.addLayers(
      ofertas.map((oferta) =>
        L.marker([oferta.lat, oferta.lon], {
          icon: ICONO_OFERTA,
          title: oferta.descripcion,
          alt: oferta.descripcion,
        }).bindPopup(() => contenidoPopup(oferta)),
      ),
    )
  }, [ofertas])

  return null
}
