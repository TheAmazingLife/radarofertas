import { useEffect, useState } from 'react'
import type { ChangeEvent } from 'react'
import { ErrorFoto, procesarFoto } from './procesarFoto'
import type { MotivoErrorFoto } from './procesarFoto'
import type { FotoProcesada } from './tipos'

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
      <section className="captura__paso">
        <h2 className="captura__titulo">¿Se lee bien la rebaja?</h2>
        <div className="captura__vista">
          {vistaPrevia && <img src={vistaPrevia} alt="Vista previa de la foto de la rebaja" />}
        </div>
        <div className="captura__acciones">
          <button
            className="boton captura__secundario"
            type="button"
            onClick={() => setEstado({ fase: 'sin_foto' })}
          >
            Repetir
          </button>
          <button className="boton" type="button" onClick={() => onConfirmar(foto)}>
            Usar esta foto
          </button>
        </div>
      </section>
    )
  }

  const procesando = estado.fase === 'procesando'

  return (
    <section className="captura__paso">
      <h2 className="captura__titulo">Foto de la rebaja</h2>
      <p className="aviso captura__aviso">
        Fotografía el cartel o el producto. No fotografíes rostros ni patentes.
      </p>

      {estado.fase === 'error' && (
        <p className="error" role="alert">
          {MENSAJES[estado.motivo]}
        </p>
      )}

      <div className="captura__relleno" aria-live="polite">
        {procesando && <p>Procesando…</p>}
      </div>

      <div className="captura__acciones captura__acciones--columna">
        {/* La cámara la abre el sistema del teléfono; si falla, la galería
            queda siempre a la vista (R-7; research.md D1). */}
        <label className="boton captura__archivo" aria-disabled={procesando}>
          Tomar foto
          <input
            type="file"
            accept="image/*"
            capture="environment"
            onChange={elegir}
            disabled={procesando}
          />
        </label>
        <label className="boton captura__secundario captura__archivo" aria-disabled={procesando}>
          Elegir de la galería
          <input type="file" accept="image/*" onChange={elegir} disabled={procesando} />
        </label>
        {onCancelar && (
          <button className="captura__enlace" type="button" onClick={onCancelar}>
            Cancelar
          </button>
        )}
      </div>
    </section>
  )
}
