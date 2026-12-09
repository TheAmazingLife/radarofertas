import { Check, X } from 'lucide-react'
import { useEffect, useRef } from 'react'
import type { ReactNode } from 'react'
import { SOBRETITULO } from '../ui/estilos'

// Esqueleto común de los pasos de publicar (RF-1, RF-2 y RF-3): indicador de
// pasos y título arriba, contenido al medio y barra de acción fija abajo, al
// alcance del pulgar. La usan la captura (002) y el formulario (003).

export type PasoPublicar = 'foto' | 'ubicacion' | 'detalles'

const ORDEN: readonly PasoPublicar[] = ['foto', 'ubicacion', 'detalles']

const NOMBRES: Record<PasoPublicar, string> = {
  foto: 'Foto',
  ubicacion: 'Ubicación',
  detalles: 'Detalles',
}

export interface NavegacionPasos {
  actual: PasoPublicar
  /** Pasos que ya tienen datos: se marcan como hechos y se puede volver a ellos. */
  completos: readonly PasoPublicar[]
  onIr: (paso: PasoPublicar) => void
  /** Si se entrega, el encabezado muestra un botón para salir. */
  onSalir?: () => void
}

interface Props {
  navegacion: NavegacionPasos
  titulo: string
  /** Una línea bajo el título. */
  bajada?: ReactNode
  /** Botones de la barra fija de abajo. */
  acciones: ReactNode
  /** El contenido ocupa todo el alto y no se desplaza (el mapa). */
  lleno?: boolean
  children: ReactNode
}

const ITEM =
  'flex min-h-12 w-full flex-col justify-center gap-1.5 rounded-xl px-1.5 text-left text-label-md'

const SALIR =
  'flex size-12 shrink-0 cursor-pointer items-center justify-center rounded-full text-on-surface-variant transition hover:bg-surface-container active:scale-90'

function Indicador({ navegacion }: { navegacion: NavegacionPasos }) {
  const { actual, completos, onIr } = navegacion
  const indiceActual = ORDEN.indexOf(actual)

  return (
    <nav aria-label="Pasos para publicar" className="min-w-0 flex-1">
      <ol className="grid grid-cols-3 gap-1.5">
        {ORDEN.map((paso, i) => {
          const esActual = paso === actual
          const hecho = !esActual && completos.includes(paso)
          const barra = esActual ? 'bg-primary' : hecho ? 'bg-primary-container' : 'bg-outline-variant/70'
          const texto = esActual || hecho ? 'text-on-surface' : 'text-on-surface-variant'
          const contenido = (
            <>
              <span aria-hidden="true" className={`h-1.5 w-full rounded-full ${barra}`} />
              <span className={`flex items-center gap-1 ${texto}`}>
                {hecho ? (
                  <Check aria-hidden="true" size={14} strokeWidth={3} className="shrink-0" />
                ) : (
                  <span aria-hidden="true" className="font-display font-extrabold">
                    {i + 1}
                  </span>
                )}
                <span className="truncate">{NOMBRES[paso]}</span>
                {hecho ? <span className="sr-only">(hecho)</span> : null}
              </span>
            </>
          )
          return (
            <li key={paso} className="min-w-0">
              {hecho ? (
                <button
                  className={`${ITEM} cursor-pointer transition hover:bg-surface-container-low active:scale-[0.97]`}
                  type="button"
                  onClick={() => onIr(paso)}
                >
                  {contenido}
                </button>
              ) : (
                <div className={ITEM} aria-current={esActual ? 'step' : undefined}>
                  {contenido}
                </div>
              )}
            </li>
          )
        })}
      </ol>
      <p className="sr-only">
        Paso {indiceActual + 1} de {ORDEN.length}
      </p>
    </nav>
  )
}

export function PlantillaPaso({ navegacion, titulo, bajada, acciones, lleno = false, children }: Props) {
  const tituloRef = useRef<HTMLHeadingElement>(null)
  const indiceActual = ORDEN.indexOf(navegacion.actual)

  // Al llegar a un paso, el lector de pantalla parte por su título.
  useEffect(() => {
    tituloRef.current?.focus({ preventScroll: true })
  }, [navegacion.actual])

  return (
    <div className="flex h-full min-h-0 flex-col bg-surface">
      <header className="shrink-0 border-b border-outline-variant/50 bg-surface-bright px-gutter-sm pb-space-sm">
        <div className="mx-auto flex w-full max-w-2xl flex-col">
          <div className="flex items-center gap-space-xs pt-1">
            <Indicador navegacion={navegacion} />
            {navegacion.onSalir ? (
              <button
                className={SALIR}
                type="button"
                aria-label="Salir de publicar"
                onClick={navegacion.onSalir}
              >
                <X aria-hidden="true" size={22} />
              </button>
            ) : null}
          </div>
          <div className="px-1.5 pt-1">
            <p className={SOBRETITULO} aria-hidden="true">
              Paso {indiceActual + 1} de {ORDEN.length}
            </p>
            <h2
              ref={tituloRef}
              tabIndex={-1}
              className="font-display text-headline-sm text-on-surface focus:outline-none"
            >
              {titulo}
            </h2>
            {bajada ? <p className="text-body-md text-on-surface-variant">{bajada}</p> : null}
          </div>
        </div>
      </header>

      {lleno ? (
        <div className="relative flex min-h-0 flex-1 flex-col">{children}</div>
      ) : (
        <div className="relative min-h-0 flex-1 overflow-y-auto">
          <div className="mx-auto flex w-full max-w-2xl flex-col gap-space-md px-gutter py-space-md">
            {children}
          </div>
        </div>
      )}

      <div className="shrink-0 border-t border-outline-variant/50 bg-surface-bright px-gutter pt-space-sm pb-[calc(0.5rem_+_env(safe-area-inset-bottom))] shadow-[0_-8px_24px_-16px_rgba(15,29,20,0.35)]">
        <div className="mx-auto flex w-full max-w-2xl gap-space-sm [&>*]:flex-1">{acciones}</div>
      </div>
    </div>
  )
}
