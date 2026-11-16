import L from 'leaflet'

// Pines propios, dibujados con CSS: las imágenes por defecto de Leaflet no
// resuelven bien su ruta al empaquetar. El área de toque mide 48 × 48 px
// (RNF-U-3) y la punta de la gota queda en el ancla del icono (24, 44).

const GOTA =
  'absolute left-[10px] top-[10px] block size-7 -rotate-45 rounded-[50%_50%_50%_0] border-[3px] border-white shadow-md'

function pin(color: string): L.DivIcon {
  return L.divIcon({
    className: '',
    html: `<span class="${GOTA} ${color}"></span>`,
    iconSize: [48, 48],
    iconAnchor: [24, 44],
  })
}

/** Una oferta en el mapa. */
export const PIN_OFERTA = pin('bg-primary')

/** La oferta cuya tarjeta está abierta. */
export const PIN_ELEGIDO = pin('bg-on-surface')

/** Grupo de ofertas cercanas entre sí, con su cantidad (RF-4). */
export function iconoGrupo(cantidad: number): L.DivIcon {
  return L.divIcon({
    className: '',
    html: `<span class="m-0.5 flex size-11 items-center justify-center rounded-full bg-primary text-label-lg font-extrabold text-on-primary shadow-lg ring-4 ring-white">${cantidad}</span>`,
    iconSize: [48, 48],
  })
}
