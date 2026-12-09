import {
  Apple,
  Beef,
  Camera,
  Croissant,
  House,
  MapPin,
  Package,
  Pill,
  Send,
  ShieldCheck,
  ShoppingBasket,
} from 'lucide-react'
import type { LucideIcon } from 'lucide-react'
import { useEffect, useId, useState } from 'react'
import type { FormEvent } from 'react'
import type { ResultadoCaptura } from '../captura'
import { ErrorApi } from '../sesion/api'
import { obtenerCategorias, publicarOferta } from './api'
import type { Categoria } from './api'
import type { Borrador } from './borrador'
import { hayErrores, LARGO_MAXIMO, largoDescripcion, validarOferta } from './validar'
import type { ErroresOferta } from './validar'
import {
  AVISO,
  BOTON_SECUNDARIO,
  CONTROL,
  ERROR,
  FORMULARIO,
  PAGINA,
  SECCION,
  TITULO,
} from '../ui/estilos'

// Icono de cada categoría según su `icono_slug` (migración 0003; catálogo
// provisional, P-25). Un slug que no esté aquí usa el de "Otros".
const ICONOS: Record<string, LucideIcon> = {
  abarrotes: ShoppingBasket,
  'frutas-verduras': Apple,
  'carnes-lacteos': Beef,
  panaderia: Croissant,
  farmacia: Pill,
  hogar: House,
  otros: Package,
}

const ROTULO = 'text-title-md text-on-surface'

// Formulario de publicar (RF-3, historias 1 y 2). La foto y el pin ya vienen
// del borrador; aquí se eligen la categoría y la descripción, y se envía.

interface Props {
  borrador: Borrador & { captura: ResultadoCaptura }
  onCambiar: (cambios: Pick<Partial<Borrador>, 'descripcion' | 'categoriaId'>) => void
  onCambiarFoto: () => void
  onMoverPin: () => void
  onPublicada: () => void
  /** La API rechazó con 403 (cuenta suspendida): Publicar relee la cuenta (008, P-33). */
  onSuspendida?: () => void
}

const ERROR_GENERICO = 'Ocurrió un error. Inténtalo de nuevo.'

/** Dirección temporal para la miniatura; se libera al cambiar la foto o al salir. */
function useMiniatura(archivo: Blob): string | null {
  const [url, setUrl] = useState<string | null>(null)
  useEffect(() => {
    const nueva = URL.createObjectURL(archivo)
    setUrl(nueva)
    return () => URL.revokeObjectURL(nueva)
  }, [archivo])
  return url
}

export function FormularioOferta({
  borrador,
  onCambiar,
  onCambiarFoto,
  onMoverPin,
  onPublicada,
  onSuspendida,
}: Props) {
  const { captura, descripcion, categoriaId } = borrador
  const miniatura = useMiniatura(captura.foto.archivo)
  const ids = useId()

  const [categorias, setCategorias] = useState<Categoria[] | null>(null)
  const [errorCategorias, setErrorCategorias] = useState<string | null>(null)
  const [intentoCategorias, setIntentoCategorias] = useState(0)
  const [errores, setErrores] = useState<ErroresOferta>({})
  const [errorApi, setErrorApi] = useState<string | null>(null)
  const [enviando, setEnviando] = useState(false)

  useEffect(() => {
    let vigente = true
    obtenerCategorias()
      .then((recibidas) => {
        if (vigente) setCategorias(recibidas)
      })
      .catch((causa: unknown) => {
        if (vigente) setErrorCategorias(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
      })
    return () => {
      vigente = false
    }
  }, [intentoCategorias])

  const largo = largoDescripcion(descripcion)

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    if (enviando) return

    const encontrados = validarOferta({ descripcion, categoriaId, ubicacion: captura.ubicacion })
    setErrores(encontrados)
    setErrorApi(null)
    if (hayErrores(encontrados) || categoriaId === null) return

    setEnviando(true)
    try {
      await publicarOferta({
        id: borrador.id,
        foto: captura.foto,
        descripcion,
        categoriaId,
        ubicacion: captura.ubicacion,
      })
      onPublicada()
    } catch (causa) {
      // Un 401 ya cerró la sesión: RequiereSesion lleva a /ingresar y el
      // borrador queda en memoria para el regreso (historia 3).
      setErrorApi(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
      if (causa instanceof ErrorApi && causa.codigo === 403) onSuspendida?.()
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className={PAGINA}>
      <h2 className={TITULO}>Publicar la rebaja</h2>

      <form className={FORMULARIO} onSubmit={enviar} noValidate>
        <div className={SECCION}>
          {miniatura && (
            <img
              className="mx-auto max-h-60 max-w-full rounded-xl object-contain"
              src={miniatura}
              alt="Foto de la rebaja"
            />
          )}
          <div className="grid grid-cols-2 gap-space-sm">
            <button className={BOTON_SECUNDARIO} type="button" onClick={onCambiarFoto}>
              <Camera aria-hidden="true" size={20} />
              Cambiar foto
            </button>
            <button className={BOTON_SECUNDARIO} type="button" onClick={onMoverPin}>
              <MapPin aria-hidden="true" size={20} />
              Mover el pin
            </button>
          </div>
          {errores.ubicacion && (
            <p className={ERROR} role="alert">
              {errores.ubicacion}
            </p>
          )}
        </div>

        <fieldset
          className={SECCION}
          aria-describedby={errores.categoria ? `${ids}-categoria-error` : undefined}
        >
          <legend className={`${ROTULO} float-left w-full`}>Categoría</legend>
          {categorias ? (
            <div className="grid grid-cols-2 gap-space-sm">
              {categorias.map((c) => {
                const Icono = ICONOS[c.icono_slug] ?? Package
                return (
                  <label
                    key={c.id}
                    className="flex min-h-14 cursor-pointer items-center gap-2 rounded-xl bg-surface-container-lowest p-2.5 text-label-md text-on-surface shadow-sm transition has-checked:bg-on-surface has-checked:text-surface has-focus-visible:outline-3 has-focus-visible:outline-offset-2 has-focus-visible:outline-primary"
                  >
                    <input
                      className="sr-only"
                      type="radio"
                      name={`${ids}-categoria`}
                      value={c.id}
                      checked={categoriaId === c.id}
                      onChange={() => onCambiar({ categoriaId: c.id })}
                    />
                    <Icono aria-hidden="true" className="shrink-0" size={22} />
                    {c.nombre}
                  </label>
                )
              })}
            </div>
          ) : errorCategorias ? (
            <div className={`${ERROR} flex flex-col items-start gap-space-sm`} role="alert">
              <p>{errorCategorias}</p>
              <button
                className={BOTON_SECUNDARIO}
                type="button"
                onClick={() => {
                  setErrorCategorias(null)
                  setIntentoCategorias((n) => n + 1)
                }}
              >
                Reintentar
              </button>
            </div>
          ) : (
            <p className={AVISO}>Cargando categorías…</p>
          )}
          {errores.categoria && (
            <p className={ERROR} id={`${ids}-categoria-error`} role="alert">
              {errores.categoria}
            </p>
          )}
        </fieldset>

        <div className={SECCION}>
          <label className={ROTULO} htmlFor={`${ids}-descripcion`}>
            Descripción o precio
          </label>
          <textarea
            id={`${ids}-descripcion`}
            className={`${CONTROL} resize-y`}
            rows={3}
            placeholder="Ej.: Protector solar 2x1"
            value={descripcion}
            aria-invalid={Boolean(errores.descripcion)}
            aria-describedby={`${ids}-contador`}
            onChange={(e) => onCambiar({ descripcion: e.target.value })}
          />
          <small
            id={`${ids}-contador`}
            className={`text-body-sm ${largo > LARGO_MAXIMO ? 'font-semibold text-error' : 'text-on-surface-variant'}`}
          >
            {largo} de {LARGO_MAXIMO} caracteres
          </small>
          {errores.descripcion && (
            <p className={ERROR} role="alert">
              {errores.descripcion}
            </p>
          )}
        </div>

        {errorApi && (
          <p className={ERROR} role="alert">
            {errorApi}
          </p>
        )}

        <button
          className="flex min-h-14 cursor-pointer items-center justify-center gap-2 rounded-xl bg-primary-container text-title-md text-on-primary-container shadow-md transition active:scale-[0.99] disabled:cursor-default disabled:opacity-60"
          type="submit"
          disabled={enviando}
        >
          <Send aria-hidden="true" size={22} />
          {enviando ? 'Publicando…' : 'Publicar'}
        </button>
        <p className="flex items-start gap-2 text-body-sm text-on-surface-variant">
          <ShieldCheck aria-hidden="true" className="mt-0.5 shrink-0 text-secondary" size={18} />
          Un moderador revisará tu oferta antes de que aparezca en el mapa.
        </p>
      </form>
    </section>
  )
}
