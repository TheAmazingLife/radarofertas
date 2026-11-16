import { Camera, Images } from 'lucide-react'
import { useEffect, useState } from 'react'
import type { ChangeEvent } from 'react'
import { ErrorFoto, procesarFoto } from './procesarFoto'
import type { MotivoErrorFoto } from './procesarFoto'
import type { FotoProcesada } from './tipos'
import {
  BOTON_PRIMARIO,
  BOTON_SECUNDARIO,
  BOTON_TEXTO,
  ERROR,
  SECCION,
  TITULO,
} from '../ui/estilos'

const PASO = 'flex min-h-0 flex-1 flex-col gap-space-md p-gutter'

// Botón que abre la cámara o la galería: una etiqueta con su control de
// archivo adentro, oculto a la vista pero no al teclado.
const ARCHIVO =
  'focus-within:outline-3 focus-within:outline-offset-2 focus-within:outline-on-surface aria-disabled:cursor-default aria-disabled:opacity-60'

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

interface Props {
  inicial?: FotoProcesada
  onConfirmar: (foto: FotoProcesada) => void
  onCancelar?: () => void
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

export function PasoFoto({ inicial, onConfirmar, onCancelar }: Props) {
  const [estado, setEstado] = useState<Estado>(
    inicial ? { fase: 'vista_previa', foto: inicial } : { fase: 'sin_foto' },
  )
  const foto = estado.fase === 'vista_previa' ? estado.foto : null
  const vistaPrevia = useVistaPrevia(foto)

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
      <section className={PASO}>
        <h2 className={TITULO}>¿Se lee bien la rebaja?</h2>
        <div className="flex min-h-0 flex-1 items-center justify-center overflow-hidden rounded-2xl bg-surface-container">
          {vistaPrevia && (
            <img
              className="max-h-full max-w-full object-contain"
              src={vistaPrevia}
              alt="Vista previa de la foto de la rebaja"
            />
          )}
        </div>
        <div className="grid grid-cols-2 gap-space-sm">
          <button
            className={BOTON_SECUNDARIO}
            type="button"
            onClick={() => setEstado({ fase: 'sin_foto' })}
          >
            Repetir
          </button>
          <button className={BOTON_PRIMARIO} type="button" onClick={() => onConfirmar(foto)}>
            Usar esta foto
          </button>
        </div>
      </section>
    )
  }

  const procesando = estado.fase === 'procesando'

  return (
    <section className={PASO}>
      <div className="flex flex-col gap-1">
        <h2 className={TITULO}>Foto de la rebaja</h2>
        <p className="text-body-md text-on-surface-variant">
          Tu oferta dura 24 horas desde que la publicas.
        </p>
      </div>

      {estado.fase === 'error' && (
        <p className={ERROR} role="alert">
          {MENSAJES[estado.motivo]}
        </p>
      )}

      <div className={SECCION}>
        <div className="flex flex-col items-center gap-space-sm rounded-xl bg-surface-container-lowest p-space-md text-center shadow-sm">
          <span className="flex size-14 items-center justify-center rounded-full bg-primary-fixed text-primary">
            <Camera aria-hidden="true" size={30} />
          </span>
          <p className="text-body-md text-on-surface-variant">
            Fotografía el cartel o el producto. No fotografíes rostros ni patentes.
          </p>
          <p className="min-h-5 text-label-lg text-on-surface-variant" aria-live="polite">
            {procesando && 'Procesando…'}
          </p>
          <div className="grid w-full grid-cols-2 gap-space-sm">
            {/* La cámara la abre el sistema del teléfono; si falla, la galería
                queda siempre a la vista (R-7; research.md D1). */}
            <label className={`${BOTON_PRIMARIO} ${ARCHIVO}`} aria-disabled={procesando}>
              <Camera aria-hidden="true" size={20} />
              Tomar foto
              <input
                className="sr-only"
                type="file"
                accept="image/*"
                capture="environment"
                onChange={elegir}
                disabled={procesando}
              />
            </label>
            <label className={`${BOTON_SECUNDARIO} ${ARCHIVO}`} aria-disabled={procesando}>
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
          </div>
        </div>
      </div>

      {onCancelar && (
        <button className={`${BOTON_TEXTO} self-center`} type="button" onClick={onCancelar}>
          Cancelar
        </button>
      )}
    </section>
  )
}
