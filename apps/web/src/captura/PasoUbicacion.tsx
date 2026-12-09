import { CircleCheck, Hand, LocateFixed, TriangleAlert } from 'lucide-react'
import { useCallback, useEffect, useMemo, useReducer, useRef, useState } from 'react'
import type L from 'leaflet'
import { Circle, MapContainer, Marker, useMap, useMapEvents, ZoomControl } from 'react-leaflet'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL } from '../lib/config'
import type { Coordenadas } from '../lib/config'
import CapaBase from '../mapa/CapaBase'
import {
  estadoInicial,
  pinDe,
  precisionDe,
  puedeConfirmar,
  reducir,
} from './estadoUbicacion'
import type { EstadoUbicacion } from './estadoUbicacion'
import { ErrorUbicacion, pedirPosicion } from './geolocalizar'
import { PlantillaPaso } from './PlantillaPaso'
import type { NavegacionPasos } from './PlantillaPaso'
import { SimboloRadar } from '../ui/Marca'
import { BOTON_PRIMARIO } from '../ui/estilos'
import { PIN_OFERTA } from '../ui/pin'

// Paso de ubicación (RF-2). Estados en data-model.md; decisiones en
// research.md D5. La posición del dispositivo no sale de este componente: no
// se guarda, no se envía ni se registra (FR-011).

const ZOOM_CON_PIN = 17

// Por encima de los paneles y controles de Leaflet (z-index hasta 1000).
const SOBRE_MAPA = 'absolute z-[1000]'

// Botón flotante con texto, para volver a pedir la posición.
const FLOTANTE =
  'flex min-h-12 cursor-pointer items-center gap-2 rounded-full bg-surface-container-lowest px-4 text-label-lg text-on-surface shadow-[0_4px_14px_rgba(15,29,20,0.22)] transition active:scale-95'

interface Props {
  inicial?: Coordenadas
  navegacion: NavegacionPasos
  onConfirmar: (ubicacion: Coordenadas) => void
}

function TocarMapa({ onTocar }: { onTocar: (punto: Coordenadas) => void }) {
  useMapEvents({
    click: (evento) => onTocar({ lat: evento.latlng.lat, lon: evento.latlng.lng }),
  })
  return null
}

/** Lleva el mapa a la posición detectada; no se mueve al arrastrar el pin. */
function Centrar({ centro }: { centro: Coordenadas | null }) {
  const mapa = useMap()
  useEffect(() => {
    if (centro) {
      mapa.setView([centro.lat, centro.lon], Math.max(mapa.getZoom(), ZOOM_CON_PIN))
    }
  }, [centro, mapa])
  return null
}

function mensaje(estado: EstadoUbicacion): string {
  switch (estado.fase) {
    case 'detectando':
      return 'Buscando tu ubicación…'
    case 'precisa':
      return 'Si el pin no está sobre el local, arrástralo o toca el mapa.'
    case 'imprecisa':
      return `La ubicación es poco precisa (unos ${Math.round(estado.precisionM)} m). Revisa que el pin esté sobre el local; puedes arrastrarlo o tocar el mapa.`
    case 'manual':
      return estado.motivo === 'denegado'
        ? 'No tenemos permiso para ver tu ubicación. Toca el mapa para marcar el local.'
        : 'No pudimos encontrar tu ubicación. Toca el mapa para marcar el local.'
    case 'ajustada':
      return 'El pin marca el local. Puedes arrastrarlo o tocar el mapa para moverlo.'
  }
}

/** Mensaje compacto que flota sobre el mapa, con un color según el estado. */
function Estado({ estado }: { estado: EstadoUbicacion }) {
  const tono =
    estado.fase === 'imprecisa'
      ? 'bg-tertiary-fixed text-on-tertiary-fixed'
      : estado.fase === 'manual'
        ? 'bg-primary text-inverse-on-surface'
        : 'bg-surface-container-lowest text-on-surface'

  return (
    <div className={`${SOBRE_MAPA} inset-x-3 top-3 flex justify-center pointer-events-none`}>
      <p
        className={`flex max-w-md items-start gap-2 rounded-2xl px-3 py-2.5 text-body-md shadow-[0_6px_20px_-6px_rgba(15,29,20,0.4)] ${tono}`}
        role="status"
      >
        <span className="mt-px shrink-0">
          {estado.fase === 'detectando' ? (
            <SimboloRadar tamano={20} animada />
          ) : estado.fase === 'imprecisa' ? (
            <TriangleAlert aria-hidden="true" size={20} />
          ) : estado.fase === 'manual' ? (
            <Hand aria-hidden="true" size={20} className="text-primary-container" />
          ) : (
            <CircleCheck aria-hidden="true" size={20} className="text-secondary" />
          )}
        </span>
        {mensaje(estado)}
      </p>
    </div>
  )
}

export function PasoUbicacion({ inicial, navegacion, onConfirmar }: Props) {
  const [estado, despachar] = useReducer(reducir, inicial, estadoInicial)
  const [centro, setCentro] = useState<Coordenadas | null>(null)
  const partioDetectando = useRef(inicial === undefined)
  // Número del último pedido de posición; las respuestas de pedidos anteriores
  // se descartan.
  const [intento] = useState(() => ({ actual: 0 }))

  const detectar = useCallback(() => {
    const id = ++intento.actual
    pedirPosicion().then(
      (posicion) => {
        if (intento.actual !== id) return
        despachar({ tipo: 'posicion', ...posicion })
        setCentro({ lat: posicion.lat, lon: posicion.lon })
      },
      (causa: unknown) => {
        if (intento.actual !== id) return
        despachar({
          tipo: 'fallo',
          motivo: causa instanceof ErrorUbicacion ? causa.motivo : 'sin_posicion',
        })
      },
    )
  }, [intento])

  useEffect(() => {
    // Entrar al paso cuenta como pedir la ubicación (research.md D5).
    if (partioDetectando.current) detectar()
    return () => {
      intento.actual++ // descarta una respuesta que llegue después de salir
    }
  }, [detectar, intento])

  function reintentar() {
    despachar({ tipo: 'reintentar' })
    detectar()
  }

  const pin = pinDe(estado)
  const precision = precisionDe(estado)
  const centroInicial = inicial ?? CENTRO_PREDEFINIDO

  const arrastre = useMemo(
    () => ({
      dragend: (evento: L.DragEndEvent) => {
        const punto = (evento.target as L.Marker).getLatLng()
        despachar({ tipo: 'pin_movido', pin: { lat: punto.lat, lon: punto.lng } })
      },
    }),
    [],
  )

  const sePuedeReintentar =
    estado.fase !== 'detectando' && !(estado.fase === 'manual' && estado.motivo === 'denegado')
  const textoReintentar = estado.fase === 'manual' ? 'Reintentar' : 'Volver a detectar'

  return (
    <PlantillaPaso
      navegacion={navegacion}
      titulo="¿Dónde está la rebaja?"
      lleno
      acciones={
        <button
          className={BOTON_PRIMARIO}
          type="button"
          disabled={!puedeConfirmar(estado)}
          onClick={() => pin && onConfirmar(pin)}
        >
          {estado.fase === 'imprecisa' ? 'El pin está bien, confirmar' : 'Confirmar ubicación'}
        </button>
      }
    >
      <MapContainer
        className="min-h-[240px] w-full flex-1"
        center={[centroInicial.lat, centroInicial.lon]}
        zoom={inicial ? ZOOM_CON_PIN : ZOOM_INICIAL}
        zoomControl={false}
      >
        <CapaBase />
        <ZoomControl position="bottomleft" />
        <TocarMapa onTocar={(punto) => despachar({ tipo: 'pin_movido', pin: punto })} />
        <Centrar centro={centro} />
        {pin && precision !== null ? (
          <Circle
            center={[pin.lat, pin.lon]}
            radius={precision}
            interactive={false}
            pathOptions={{ color: '#0b6e4b', weight: 1, fillOpacity: 0.12 }}
          />
        ) : null}
        {pin ? (
          <Marker
            position={[pin.lat, pin.lon]}
            icon={PIN_OFERTA}
            draggable
            keyboard={false}
            eventHandlers={arrastre}
          />
        ) : null}
      </MapContainer>

      <Estado estado={estado} />

      {sePuedeReintentar ? (
        <button className={`${SOBRE_MAPA} right-3 bottom-8 ${FLOTANTE}`} type="button" onClick={reintentar}>
          <LocateFixed aria-hidden="true" size={20} />
          {textoReintentar}
        </button>
      ) : null}
    </PlantillaPaso>
  )
}
