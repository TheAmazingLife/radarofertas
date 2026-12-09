import { Camera, Clock, EyeOff, Images, RotateCcw, ScanText } from 'lucide-react'
import { useEffect, useId, useState } from 'react'
import type { ChangeEvent } from 'react'
import { ErrorFoto, procesarFoto } from './procesarFoto'
import type { MotivoErrorFoto } from './procesarFoto'
import { PlantillaPaso } from './PlantillaPaso'
import type { NavegacionPasos } from './PlantillaPaso'
import type { FotoProcesada } from './tipos'
import { SimboloRadar } from '../ui/Marca'
import { BOTON_ACENTO, BOTON_PRIMARIO, BOTON_SECUNDARIO, ERROR } from '../ui/estilos'

// Botón que abre la cámara o la galería: una etiqueta con su control de
// archivo adentro, oculto a la vista pero no al teclado.
const ARCHIVO =
  'relative focus-within:outline-3 focus-within:outline-offset-2 focus-within:outline-primary aria-disabled:pointer-events-none aria-disabled:opacity-50'

// Zona grande de captura: tocarla en cualquier parte abre la cámara.
const ZONA =
  'flex min-h-64 flex-1 cursor-pointer flex-col items-center justify-center gap-space-md rounded-3xl border-2 border-dashed border-outline-variant bg-surface-container-lowest p-space-lg text-center transition hover:border-primary active:scale-[0.99]'

// Paso de foto (RF-1). Estados en data-model.md.

type Estado =
  | { fase: 'sin_foto' }
  | { fase: 'procesando' }
  | { fase: 'vista_previa'; foto: FotoProcesada }
  | { fase: 'error'; motivo: MotivoErrorFoto }

const MENSAJES: Record<MotivoErrorFoto, string> = {
  ilegible: 'No pudimos leer esa foto. Prueba con otra.',
  demasiado_pesada: 'No pudimos preparar esa foto. Prueba con otra.',
  conserva_gps: 'No pudimos preparar esa foto. Prueba con otra.',
}

const CONSEJOS = [
  { Icono: ScanText, texto: 'Que el cartel o el precio se lean bien.' },
  { Icono: EyeOff, texto: 'Sin rostros ni patentes de autos.' },
  { Icono: Clock, texto: 'Tu oferta dura 24 horas desde que la publicas.' },
] as const

interface Props {
  inicial?: FotoProcesada
  navegacion: NavegacionPasos
  onConfirmar: (foto: FotoProcesada) => void
}

/** Dirección temporal para mostrar la foto; se libera al cambiarla o al salir. */
function useVistaPrevia(foto: FotoProcesada | null): string | null {
  const [url, setUrl] = useState<string | null>(null)

  useEffect(() => {
    if (!foto) {
      setUrl(null)
      return
    }
    const nueva = URL.createObjectURL(foto.archivo)
    setUrl(nueva)
    return () => URL.revokeObjectURL(nueva)
  }, [foto])

  return url
}

export function PasoFoto({ inicial, navegacion, onConfirmar }: Props) {
  const [estado, setEstado] = useState<Estado>(
    inicial ? { fase: 'vista_previa', foto: inicial } : { fase: 'sin_foto' },
  )
  const foto = estado.fase === 'vista_previa' ? estado.foto : null
  const vistaPrevia = useVistaPrevia(foto)
  const idCamara = useId()

  async function elegir(evento: ChangeEvent<HTMLInputElement>) {
    const archivo = evento.target.files?.[0]
    // Se limpia el control para poder elegir de nuevo el mismo archivo.
    evento.target.value = ''
    if (!archivo) return

    setEstado({ fase: 'procesando' })
    try {
      setEstado({ fase: 'vista_previa', foto: await procesarFoto(archivo) })
    } catch (causa) {
      setEstado({ fase: 'error', motivo: causa instanceof ErrorFoto ? causa.motivo : 'ilegible' })
    }
  }

  if (foto) {
    return (
      <PlantillaPaso
        navegacion={navegacion}
        titulo="¿Se lee bien la rebaja?"
        bajada="Revisa que el precio o el cartel se distingan."
        lleno
        acciones={
          <>
            <button
              className={BOTON_SECUNDARIO}
              type="button"
              onClick={() => setEstado({ fase: 'sin_foto' })}
            >
              <RotateCcw aria-hidden="true" size={20} />
              Repetir
            </button>
            <button className={BOTON_PRIMARIO} type="button" onClick={() => onConfirmar(foto)}>
              Usar esta foto
            </button>
          </>
        }
      >
        <div className="flex min-h-0 flex-1 items-center justify-center bg-primary p-space-sm">
          {vistaPrevia ? (
            <img
              className="max-h-full max-w-full rounded-xl object-contain"
              src={vistaPrevia}
              alt="Vista previa de la foto de la rebaja"
            />
          ) : null}
        </div>
      </PlantillaPaso>
    )
  }

  const procesando = estado.fase === 'procesando'

  return (
    <PlantillaPaso
      navegacion={navegacion}
      titulo="Fotografía la rebaja"
      acciones={
        <>
          <label className={`${BOTON_SECUNDARIO} ${ARCHIVO} grow-0! basis-auto!`} aria-disabled={procesando}>
            <Images aria-hidden="true" size={20} />
            Galería
            <input
              className="sr-only"
              type="file"
              accept="image/*"
              onChange={elegir}
              disabled={procesando}
            />
          </label>
          {/* La cámara la abre el sistema del teléfono; si falla, la galería
              queda siempre a la vista (R-7; research.md D1). */}
          <label className={`${BOTON_ACENTO} ${ARCHIVO}`} aria-disabled={procesando}>
            <Camera aria-hidden="true" size={22} />
            Tomar foto
            <input
              id={idCamara}
              className="sr-only"
              type="file"
              accept="image/*"
              capture="environment"
              onChange={elegir}
              disabled={procesando}
            />
          </label>
        </>
      }
    >
      {estado.fase === 'error' ? (
        <p className={ERROR} role="alert">
          {MENSAJES[estado.motivo]}
        </p>
      ) : null}

      {procesando ? (
        <div className={`${ZONA} cursor-default border-solid border-primary-container`}>
          <SimboloRadar tamano={72} animada />
          <p className="font-display text-title-lg text-on-surface">Preparando la foto…</p>
          <p className="text-body-md text-on-surface-variant">
            La achicamos y le quitamos los datos ocultos, como el GPS.
          </p>
        </div>
      ) : (
        // Mismo control que el botón "Tomar foto": la zona es solo un blanco
        // más grande para el pulgar.
        <label className={ZONA} htmlFor={idCamara}>
          <span className="flex size-20 items-center justify-center rounded-full bg-primary-container text-on-primary-container">
            <Camera aria-hidden="true" size={38} />
          </span>
          <span className="font-display text-title-lg text-on-surface">
            Toca para abrir la cámara
          </span>
          <span className="max-w-xs text-body-md text-on-surface-variant">
            Fotografía el cartel o el producto con su precio.
          </span>
        </label>
      )}
      <p className="sr-only" aria-live="polite">
        {procesando ? 'Procesando la foto…' : ''}
      </p>

      <ul className="flex flex-col gap-space-sm" aria-label="Consejos para la foto">
        {CONSEJOS.map(({ Icono, texto }) => (
          <li key={texto} className="flex items-center gap-space-sm text-body-md text-on-surface-variant">
            <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-surface-container text-on-surface">
              <Icono aria-hidden="true" size={16} />
            </span>
            {texto}
          </li>
        ))}
      </ul>
    </PlantillaPaso>
  )
}
