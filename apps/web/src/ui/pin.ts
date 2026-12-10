import L from 'leaflet'

// Pines propios, dibujados con CSS: las imágenes por defecto de Leaflet no
// resuelven bien su ruta al empaquetar. El área de toque mide 48 × 48 px
// (RNF-U-3) y la punta de la gota queda en el ancla del icono (24, 44).

const GOTA =
  'absolute left-[10px] top-[10px] block size-7 -rotate-45 rounded-[50%_50%_50%_0] border-[3px] shadow-[0_4px_10px_rgba(15,29,20,0.35)]'

// Punto central de la gota, que no gira con ella.
const PUNTO = 'absolute left-[20px] top-[20px] block size-2 rounded-full'

// La gota y su punto se escalan juntos desde el ancla (la punta, 24 × 44):
// escalar solo la gota, que está girada, la corría y dejaba el punto afuera.
function pin(color: string, escala = ''): L.DivIcon {
  return L.divIcon({
    className: '',
    html: `<span class="absolute inset-0 block origin-[24px_44px] ${escala}"><span class="${GOTA} ${color}"></span><span class="${PUNTO} bg-white"></span></span>`,
    iconSize: [48, 48],
    iconAnchor: [24, 44],
  })
}

/** Una oferta en el mapa. */
export const PIN_OFERTA = pin('bg-oferta border-white')

/** La oferta cuya tarjeta está abierta. */
export const PIN_ELEGIDO = pin('bg-primary border-primary-container', 'scale-125')

/** Grupo de ofertas cercanas entre sí, con su cantidad (RF-4). */
export function iconoGrupo(cantidad: number): L.DivIcon {
  return L.divIcon({
    className: '',
    html: `<span class="m-0.5 flex size-11 items-center justify-center rounded-full bg-primary font-display text-label-lg font-extrabold text-primary-container shadow-lg ring-4 ring-primary-container/60">${cantidad}</span>`,
    iconSize: [48, 48],
  })
}
