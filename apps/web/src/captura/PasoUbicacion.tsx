import { useCallback, useEffect, useMemo, useReducer, useRef, useState } from 'react'
import type L from 'leaflet'
import { Circle, MapContainer, Marker, TileLayer, useMap, useMapEvents } from 'react-leaflet'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL } from '../lib/config'
import type { Coordenadas } from '../lib/config'
import {
  estadoInicial,
  pinDe,
  precisionDe,
  puedeConfirmar,
  reducir,
} from './estadoUbicacion'
import type { EstadoUbicacion } from './estadoUbicacion'
import { ErrorUbicacion, pedirPosicion } from './geolocalizar'
import { AVISO, BOTON_PRIMARIO, BOTON_TEXTO, ERROR, TITULO } from '../ui/estilos'
import { PIN_OFERTA } from '../ui/pin'

// Paso de ubicación (RF-2). Estados en data-model.md; decisiones en
// research.md D5. La posición del dispositivo no sale de este componente: no
// se guarda, no se envía ni se registra (FR-011).

const ZOOM_CON_PIN = 17

interface Props {
  inicial?: Coordenadas
  onConfirmar: (ubicacion: Coordenadas) => void
  onVolver?: () => void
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

export function PasoUbicacion({ inicial, onConfirmar, onVolver }: Props) {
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

  return (
    <section className="flex min-h-0 flex-1 flex-col gap-space-md p-gutter">
      <h2 className={TITULO}>Ubicación del local</h2>
      <p className={estado.fase === 'imprecisa' ? ERROR : AVISO} role="status">
        {mensaje(estado)}
      </p>

      <div className="min-h-[200px] flex-1 overflow-hidden rounded-2xl shadow-sm">
        <MapContainer
          className="h-full w-full"
          center={[centroInicial.lat, centroInicial.lon]}
          zoom={inicial ? ZOOM_CON_PIN : ZOOM_INICIAL}
        >
          <TileLayer
            url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
            attribution='&copy; colaboradores de <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
          />
          <TocarMapa onTocar={(punto) => despachar({ tipo: 'pin_movido', pin: punto })} />
          <Centrar centro={centro} />
          {pin && precision !== null && (
            <Circle
              center={[pin.lat, pin.lon]}
              radius={precision}
              interactive={false}
              pathOptions={{ color: '#006c49', weight: 1, fillOpacity: 0.12 }}
            />
          )}
          {pin && (
            <Marker
              position={[pin.lat, pin.lon]}
              icon={PIN_OFERTA}
              draggable
              keyboard={false}
              eventHandlers={arrastre}
            />
          )}
        </MapContainer>
      </div>

      <div className="flex flex-col gap-space-xs">
        <button
          className={BOTON_PRIMARIO}
          type="button"
          disabled={!puedeConfirmar(estado)}
          onClick={() => pin && onConfirmar(pin)}
        >
          {estado.fase === 'imprecisa' ? 'El pin está bien, confirmar' : 'Confirmar ubicación'}
        </button>
        <div className="flex justify-around gap-space-sm">
          {onVolver && (
            <button className={BOTON_TEXTO} type="button" onClick={onVolver}>
              Cambiar la foto
            </button>
          )}
          {sePuedeReintentar && (
            <button className={BOTON_TEXTO} type="button" onClick={reintentar}>
              {estado.fase === 'manual' ? 'Reintentar' : 'Volver a detectar'}
            </button>
          )}
        </div>
      </div>
    </section>
  )
}
