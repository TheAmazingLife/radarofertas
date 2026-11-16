import L from 'leaflet'
// Después de leaflet: el plugin se cuelga de `window.L`, que leaflet expone.
import 'leaflet.markercluster'
import 'leaflet.markercluster/dist/MarkerCluster.css'
import { useEffect, useRef } from 'react'
import { useMap } from 'react-leaflet'
import { iconoGrupo, PIN_ELEGIDO, PIN_OFERTA } from '../ui/pin'
import type { OfertaCercana } from './api'

interface Props {
  ofertas: OfertaCercana[]
  /** La oferta cuya tarjeta está abierta, si hay una. */
  elegidaId: string | null
  onElegir: (oferta: OfertaCercana) => void
}

/** Marcadores agrupados con Leaflet.markercluster (RF-4, FR-004; research D6). */
export default function Agrupador({ ofertas, elegidaId, onElegir }: Props) {
  const mapa = useMap()
  const grupo = useRef<L.MarkerClusterGroup | null>(null)
  const marcadores = useRef(new Map<string, L.Marker>())
  const alElegir = useRef(onElegir)
  alElegir.current = onElegir

  useEffect(() => {
    const capa = L.markerClusterGroup({
      showCoverageOnHover: false,
      iconCreateFunction: (cluster) => iconoGrupo(cluster.getChildCount()),
    })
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
    marcadores.current = new Map(
      ofertas.map((oferta) => [
        oferta.id,
        // La descripción la escribe quien publica: va como texto en `title` y
        // `alt`, nunca como HTML.
        L.marker([oferta.lat, oferta.lon], {
          icon: PIN_OFERTA,
          title: oferta.descripcion,
          alt: oferta.descripcion,
        }).on('click', () => alElegir.current(oferta)),
      ]),
    )
    capa.addLayers([...marcadores.current.values()])
  }, [ofertas])

  useEffect(() => {
    marcadores.current.forEach((marcador, id) =>
      marcador.setIcon(id === elegidaId ? PIN_ELEGIDO : PIN_OFERTA),
    )
  }, [ofertas, elegidaId])

  return null
}
