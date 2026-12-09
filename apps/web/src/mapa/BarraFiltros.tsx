import { Check, ChevronDown, LayoutGrid } from 'lucide-react'
import { useEffect, useId, useMemo, useRef, useState } from 'react'
import { iconoCategoria } from '../ui/categorias'
import type { Categoria, OfertaCercana } from './api'
import { categoriasPresentes, RADIOS_KM } from './filtros'
import { useFiltros } from './useFiltros'

// El botón mide 48 px de alto (RNF-U-3); la pastilla visible, 40 px, para que
// la fila no tape tanto mapa.
const BOTON_CHIP =
  'group flex min-h-12 shrink-0 cursor-pointer items-center outline-none'

const CHIP =
  'inline-flex h-10 items-center gap-1.5 whitespace-nowrap rounded-full px-3.5 text-label-lg transition duration-150 group-active:scale-[0.96] group-focus-visible:outline-3 group-focus-visible:outline-offset-2 group-focus-visible:outline-primary'

const CHIP_ACTIVO = 'bg-primary text-on-primary'
const CHIP_INACTIVO = 'bg-surface-container-lowest text-on-surface ring-1 ring-outline-variant'

interface Props {
  /** Ofertas cargadas: de ellas salen las categorías que se ofrecen. */
  ofertas: readonly OfertaCercana[]
  /** Sobre el mapa los chips llevan sombra para despegarse de las teselas. */
  flotante?: boolean
}

/**
 * Fila de chips desplazable con el radio y las categorías (RF-6, RB-8). El
 * estado es común al mapa y a la lista (useFiltros).
 */
export default function BarraFiltros({ ofertas, flotante = false }: Props) {
  const { radioKm, categoria, elegirRadio, elegirCategoria } = useFiltros()
  const [radioAbierto, setRadioAbierto] = useState(false)
  const contenedor = useRef<HTMLDivElement>(null)
  const botonRadio = useRef<HTMLButtonElement>(null)
  const idPanel = useId()

  const categorias = useMemo(
    () => categoriasPresentes(ofertas, categoria),
    [ofertas, categoria],
  )

  // Al cerrar con el teclado o eligiendo, el foco vuelve al botón del radio
  // (si no, cae en <body> y quien navega con teclado pierde su lugar).
  const cerrarRadio = () => {
    setRadioAbierto(false)
    botonRadio.current?.focus()
  }

  // El selector de radio se cierra con Escape o al tocar fuera de él.
  useEffect(() => {
    if (!radioAbierto) return
    const alTocar = (evento: PointerEvent) => {
      if (!contenedor.current?.contains(evento.target as Node)) setRadioAbierto(false)
    }
    const alTeclear = (evento: KeyboardEvent) => {
      if (evento.key === 'Escape') {
        setRadioAbierto(false)
        botonRadio.current?.focus()
      }
    }
    document.addEventListener('pointerdown', alTocar)
    document.addEventListener('keydown', alTeclear)
    return () => {
      document.removeEventListener('pointerdown', alTocar)
      document.removeEventListener('keydown', alTeclear)
    }
  }, [radioAbierto])

  const sombra = flotante ? 'shadow-[0_2px_10px_rgba(15,29,20,0.16)]' : ''
  const chip = (activo: boolean) =>
    `${CHIP} ${sombra} ${activo ? CHIP_ACTIVO : CHIP_INACTIVO}`

  const elegir = (elegida: Categoria | null) =>
    // Tocar la categoría ya elegida la quita.
    elegirCategoria(elegida && elegida.id === categoria?.id ? null : elegida)

  return (
    <div ref={contenedor} className="pointer-events-auto relative">
      <div
        className="flex gap-2 overflow-x-auto px-3 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden"
        role="toolbar"
        aria-label="Filtros de ofertas"
      >
        <button
          ref={botonRadio}
          className={BOTON_CHIP}
          type="button"
          aria-expanded={radioAbierto}
          aria-controls={idPanel}
          aria-label={`Radio de búsqueda: ${radioKm} km. Cambiar`}
          onClick={() => setRadioAbierto((abierto) => !abierto)}
        >
          <span className={`${chip(true)} font-display font-bold`}>
            {radioKm} km
            <ChevronDown
              aria-hidden="true"
              size={16}
              className={`transition-transform ${radioAbierto ? 'rotate-180' : ''}`}
            />
          </span>
        </button>

        <span aria-hidden="true" className="my-auto h-6 w-px shrink-0 bg-outline-variant" />

        <button
          className={BOTON_CHIP}
          type="button"
          aria-pressed={categoria === null}
          onClick={() => elegirCategoria(null)}
        >
          <span className={chip(categoria === null)}>
            <LayoutGrid aria-hidden="true" size={16} />
            Todas
          </span>
        </button>
        {categorias.map((item) => {
          const Icono = iconoCategoria(item.icono_slug)
          const activa = item.id === categoria?.id
          return (
            <button
              key={item.id}
              className={BOTON_CHIP}
              type="button"
              aria-pressed={activa}
              onClick={() => elegir(item)}
            >
              <span className={chip(activa)}>
                <Icono aria-hidden="true" size={16} />
                {item.nombre}
              </span>
            </button>
          )
        })}
      </div>

      {radioAbierto && (
        <div
          id={idPanel}
          className="absolute left-3 top-full z-10 mt-1 w-[min(20rem,calc(100%-1.5rem))] rounded-3xl bg-surface-container-lowest p-space-md shadow-[0_12px_32px_-8px_rgba(15,29,20,0.35)] ring-1 ring-outline-variant/60 starting:-translate-y-1 starting:opacity-0 transition duration-150"
          role="group"
          aria-label="Radio de búsqueda"
        >
          <p className="text-label-sm uppercase tracking-[0.08em] text-on-surface-variant">
            Buscar a esta distancia
          </p>
          <div className="mt-space-sm grid grid-cols-4 gap-1.5">
            {RADIOS_KM.map((opcion) => {
              const activo = opcion === radioKm
              return (
                <button
                  key={opcion}
                  className={`flex min-h-12 cursor-pointer flex-col items-center justify-center rounded-2xl font-display text-title-md font-bold transition active:scale-95 ${
                    activo
                      ? 'bg-primary text-on-primary'
                      : 'bg-surface-container-low text-on-surface hover:bg-surface-container'
                  }`}
                  type="button"
                  aria-pressed={activo}
                  onClick={() => {
                    elegirRadio(opcion)
                    cerrarRadio()
                  }}
                >
                  <span className="flex items-center gap-0.5">
                    {activo && <Check aria-hidden="true" size={14} />}
                    {opcion}
                  </span>
                  <span className="text-label-sm font-normal opacity-80">km</span>
                </button>
              )
            })}
          </div>
        </div>
      )}
    </div>
  )
}
