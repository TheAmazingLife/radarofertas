import { Plus, RefreshCw, SearchX } from 'lucide-react'
import { useEffect, useMemo, useRef, useState } from 'react'
import { MapContainer, useMap, useMapEvents, ZoomControl } from 'react-leaflet'
import { Link } from 'react-router-dom'
import { CENTRO_PREDEFINIDO, ZOOM_INICIAL, type Coordenadas } from '../lib/config'
import Agrupador from '../mapa/Agrupador'
import AvisoInicial from '../mapa/AvisoInicial'
import BarraFiltros from '../mapa/BarraFiltros'
import CapaBase from '../mapa/CapaBase'
import ChipUbicacion from '../mapa/ChipUbicacion'
import { filtrarOfertas, radioSiguiente } from '../mapa/filtros'
import { distanciaM } from '../mapa/haversine'
import TarjetaOferta from '../mapa/TarjetaOferta'
import { useFiltros } from '../mapa/useFiltros'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'
import { BOTON_ACENTO, BOTON_FLOTANTE, BOTON_SECUNDARIO, ERROR, TARJETA } from '../ui/estilos'

interface SeguimientoProps {
  origen: Coordenadas | null
  centroConsultado: Coordenadas | null
  radioKm: number
  consultar: (centro: Coordenadas) => void
  /** Tocar el mapa fuera de un pin cierra la tarjeta abierta. */
  onTocarMapa: () => void
}

/**
 * Centra el mapa en la persona cuando llega su posición y, si el mapa se
 * mueve fuera del círculo ya cargado, consulta la zona nueva (RF-4 FA-1).
 */
function Seguimiento({
  origen,
  centroConsultado,
  radioKm,
  consultar,
  onTocarMapa,
}: SeguimientoProps) {
  const mapa = useMap()
  const centrado = useRef(false)
  const ultimo = useRef(centroConsultado)
  ultimo.current = centroConsultado
  const radio = useRef(radioKm)
  radio.current = radioKm

  useEffect(() => {
    if (origen && !centrado.current) {
      centrado.current = true
      mapa.setView([origen.lat, origen.lon], ZOOM_INICIAL)
    }
  }, [mapa, origen])

  useMapEvents({
    click: onTocarMapa,
    moveend: () => {
      const cargado = ultimo.current
      if (!cargado) return
      const { lat, lng } = mapa.getCenter()
      const centro = { lat, lon: lng }
      if (distanciaM(cargado, centro) > radio.current * 1000) consultar(centro)
    },
  })

  return null
}

// Sombra de lo que flota sobre el mapa.
const FLOTA = 'shadow-[0_2px_10px_rgba(15,29,20,0.16)]'

// Mapa de ofertas aprobadas y vigentes con marcadores agrupados (RF-4), con
// filtros de radio y categoría compartidos con la lista (RF-6, RB-8).
// Se ve sin cuenta (ADR-003).
export default function Mapa() {
  const { radioKm, categoria, elegirRadio, elegirCategoria } = useFiltros()
  const {
    origen,
    esCentroPorDefecto,
    centroConsultado,
    ofertas,
    cargando,
    error,
    consultar,
    recargar,
  } = useOfertasCercanas(radioKm)

  // La categoría se filtra en el cliente, sobre lo que devolvió la API (RF-6).
  const visibles = useMemo(
    () => filtrarOfertas(ofertas, { categoriaId: categoria?.id ?? null }),
    [ofertas, categoria],
  )
  const sinOfertas = !cargando && !error && ofertas.length === 0
  const sinCoincidencias = !cargando && !error && ofertas.length > 0 && visibles.length === 0
  const ampliarA = radioSiguiente(radioKm)

  const [elegidaId, setElegidaId] = useState<string | null>(null)
  // Si la oferta elegida ya no viene en la consulta o queda fuera del filtro,
  // la tarjeta se cierra sola.
  const elegida = visibles.find((oferta) => oferta.id === elegidaId) ?? null

  return (
    <div className="relative h-full">
      <MapContainer
        className="h-full w-full"
        center={[CENTRO_PREDEFINIDO.lat, CENTRO_PREDEFINIDO.lon]}
        zoom={ZOOM_INICIAL}
        zoomControl={false}
      >
        <CapaBase />
        {/* Abajo a la derecha: arriba quedan los filtros. */}
        <ZoomControl position="bottomright" />
        <Agrupador
          ofertas={visibles}
          elegidaId={elegida?.id ?? null}
          onElegir={(oferta) => setElegidaId(oferta.id)}
        />
        <Seguimiento
          origen={origen}
          centroConsultado={centroConsultado}
          radioKm={radioKm}
          consultar={consultar}
          onTocarMapa={() => setElegidaId(null)}
        />
      </MapContainer>

      {/* Sobre las capas de Leaflet, que llegan hasta z-index 1000. */}
      <div className="pointer-events-none absolute inset-x-0 top-0 z-[1000] flex flex-col gap-1 pt-1">
        <BarraFiltros ofertas={ofertas} flotante />

        <div className="flex items-start justify-between gap-space-sm px-3">
          <div className="flex min-w-0 flex-col items-start">
            <p
              className={`pointer-events-auto my-1.5 inline-flex h-9 items-center gap-2 rounded-full bg-primary pl-2.5 pr-3.5 text-label-md text-on-primary ${FLOTA}`}
              role="status"
            >
              <span aria-hidden="true" className="relative flex size-2.5">
                {cargando && (
                  <span className="absolute inset-0 animate-pulso rounded-full bg-primary-container" />
                )}
                <span className="relative size-2.5 rounded-full bg-primary-container" />
              </span>
              {cargando ? (
                'Buscando ofertas…'
              ) : error ? (
                'Sin conexión'
              ) : (
                <span>
                  <span className="font-display text-label-lg font-extrabold">
                    {visibles.length}
                  </span>{' '}
                  {visibles.length === 1 ? 'oferta' : 'ofertas'}
                  <span className="sr-only"> a {radioKm} km o menos</span>
                </span>
              )}
            </p>
            {esCentroPorDefecto && <ChipUbicacion flotante />}
          </div>
          {/* Recarga manual (P-36, ADR-006): lo aprobado se ve al recargar. */}
          <button
            className={`${BOTON_FLOTANTE} pointer-events-auto shrink-0`}
            type="button"
            onClick={recargar}
            disabled={cargando}
            aria-label={cargando ? 'Cargando ofertas' : 'Recargar ofertas'}
          >
            <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={22} />
          </button>
        </div>

        {error && (
          <p className={`${ERROR} pointer-events-auto mx-3 shadow-md`} role="alert">
            {error}
          </p>
        )}
      </div>

      {/* Abajo, sobre la atribución del mapa base. */}
      <div className="pointer-events-none absolute inset-x-3 bottom-7 z-[1000]">
        {elegida ? (
          <TarjetaOferta
            // Cada oferta monta su tarjeta para repetir la entrada.
            key={elegida.id}
            oferta={elegida}
            distanciaM={origen ? distanciaM(origen, elegida) : null}
            onCerrar={() => setElegidaId(null)}
          />
        ) : sinOfertas ? (
          // RF-4 EX-1: el mapa vacío no debe parecer una falla.
          <div
            className={`${TARJETA} pointer-events-auto mx-auto flex max-w-md flex-col gap-space-sm p-space-md transition duration-200 starting:translate-y-3 starting:opacity-0`}
            role="status"
          >
            <p className="font-display text-headline-sm">No hay ofertas a {radioKm} km</p>
            <p className="text-body-md text-on-surface-variant">
              Prueba con un radio mayor o publica la primera rebaja de la zona.
            </p>
            <div className="flex flex-wrap gap-space-sm">
              {ampliarA !== null && (
                <button
                  className={BOTON_SECUNDARIO}
                  type="button"
                  onClick={() => elegirRadio(ampliarA)}
                >
                  Ampliar a {ampliarA} km
                </button>
              )}
              <Link className={BOTON_ACENTO} to="/publicar">
                <Plus aria-hidden="true" size={18} />
                Publicar
              </Link>
            </div>
          </div>
        ) : sinCoincidencias && categoria ? (
          <div
            className={`${TARJETA} pointer-events-auto mx-auto flex max-w-md items-center gap-space-sm p-space-sm pl-space-md transition duration-200 starting:translate-y-3 starting:opacity-0`}
            role="status"
          >
            <SearchX aria-hidden="true" size={20} className="shrink-0 text-on-surface-variant" />
            <p className="min-w-0 flex-1 text-body-md">
              Ninguna oferta de <strong>{categoria.nombre}</strong> a {radioKm} km.
            </p>
            <button
              className={BOTON_SECUNDARIO}
              type="button"
              onClick={() => elegirCategoria(null)}
            >
              Ver todas
            </button>
          </div>
        ) : null}
      </div>

      <AvisoInicial />
    </div>
  )
}
