import { Clock, Send, ShieldCheck } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import type { FormEvent, ReactNode, Ref } from 'react'
import { PlantillaPaso } from '../captura'
import type { NavegacionPasos, ResultadoCaptura } from '../captura'
import { ErrorApi } from '../sesion/api'
import { iconoCategoria } from '../ui/categorias'
import { SimboloRadar } from '../ui/Marca'
import { obtenerCategorias, publicarOferta } from './api'
import type { Categoria } from './api'
import type { Borrador } from './borrador'
import MiniMapa from './MiniMapa'
import { hayErrores, LARGO_MAXIMO, largoDescripcion, validarOferta } from './validar'
import type { ErroresOferta } from './validar'
import { BOTON_ACENTO, BOTON_SECUNDARIO, CONTROL, ERROR } from '../ui/estilos'

const ROTULO = 'text-title-md text-on-surface'

// Chip de categoría: una etiqueta con su radio adentro, oculto a la vista pero
// no al teclado.
const CHIP =
  'relative inline-flex min-h-12 cursor-pointer items-center gap-2 rounded-full bg-surface-container-lowest px-4 text-label-lg text-on-surface ring-1 ring-outline-variant transition active:scale-[0.97] has-checked:bg-primary has-checked:text-primary-container has-checked:ring-primary has-focus-visible:outline-3 has-focus-visible:outline-offset-2 has-focus-visible:outline-primary'

// Miniatura del resumen (foto o pin), con su acceso para cambiarla.
const MINIATURA =
  'flex min-w-0 flex-col overflow-hidden rounded-2xl bg-surface-container-lowest ring-1 ring-outline-variant/60'

// Formulario de publicar (RF-3, historias 1 y 2). La foto y el pin ya vienen
// del borrador; aquí se eligen la categoría y la descripción, y se envía.

interface Props {
  borrador: Borrador & { captura: ResultadoCaptura }
  onCambiar: (cambios: Pick<Partial<Borrador>, 'descripcion' | 'categoriaId'>) => void
  onCambiarFoto: () => void
  onMoverPin: () => void
  onPublicada: () => void
  /** Sale de publicar; el borrador se conserva. */
  onSalir?: () => void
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

function Miniatura({
  titulo,
  detalle,
  accion,
  onCambiar,
  botonRef,
  children,
}: {
  titulo: string
  detalle: string
  /** Nombre accesible del botón "Cambiar". */
  accion: string
  onCambiar: () => void
  botonRef?: Ref<HTMLButtonElement>
  children: ReactNode
}) {
  return (
    <div className={MINIATURA}>
      <div className="relative aspect-[4/3] overflow-hidden bg-surface-container">
        {children}
        <button
          ref={botonRef}
          className="absolute right-1.5 bottom-1.5 z-[1000] inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center rounded-full bg-surface-container-lowest/95 px-3.5 text-label-lg text-on-surface shadow-[0_2px_10px_rgba(15,29,20,0.25)] transition active:scale-95"
          type="button"
          aria-label={accion}
          onClick={onCambiar}
        >
          Cambiar
        </button>
      </div>
      <div className="px-3 py-2">
        <p className="truncate text-label-lg text-on-surface">{titulo}</p>
        <p className="truncate text-body-sm text-on-surface-variant tabular-nums">{detalle}</p>
      </div>
    </div>
  )
}

export function FormularioOferta({
  borrador,
  onCambiar,
  onCambiarFoto,
  onMoverPin,
  onPublicada,
  onSalir,
  onSuspendida,
}: Props) {
  const { captura, descripcion, categoriaId } = borrador
  const { ubicacion } = captura
  const miniatura = useMiniatura(captura.foto.archivo)
  const ids = useId()
  const idFormulario = `${ids}-formulario`

  const pinRef = useRef<HTMLButtonElement>(null)
  const categoriasRef = useRef<HTMLFieldSetElement>(null)
  const descripcionRef = useRef<HTMLTextAreaElement>(null)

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

  const navegacion: NavegacionPasos = {
    actual: 'detalles',
    completos: ['foto', 'ubicacion'],
    onIr: (paso) => (paso === 'foto' ? onCambiarFoto() : paso === 'ubicacion' ? onMoverPin() : undefined),
    onSalir,
  }

  /** Lleva el foco al primer campo con error: el botón Publicar queda abajo, lejos. */
  function enfocarPrimerError(encontrados: ErroresOferta) {
    if (encontrados.ubicacion) {
      pinRef.current?.focus()
    } else if (encontrados.categoria) {
      categoriasRef.current?.querySelector<HTMLInputElement>('input')?.focus()
    } else if (encontrados.descripcion) {
      descripcionRef.current?.focus()
    }
  }

  async function enviar(evento: FormEvent) {
    evento.preventDefault()
    if (enviando) return

    const encontrados = validarOferta({ descripcion, categoriaId, ubicacion })
    setErrores(encontrados)
    setErrorApi(null)
    if (hayErrores(encontrados) || categoriaId === null) {
      enfocarPrimerError(encontrados)
      return
    }

    setEnviando(true)
    try {
      await publicarOferta({
        id: borrador.id,
        foto: captura.foto,
        descripcion,
        categoriaId,
        ubicacion,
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
    <PlantillaPaso
      navegacion={navegacion}
      titulo="Detalles de la oferta"
      bajada="Elige la categoría y escribe el precio."
      acciones={
        <button className={BOTON_ACENTO} type="submit" form={idFormulario} disabled={enviando}>
          {enviando ? (
            <>
              <SimboloRadar tamano={22} animada />
              Publicando…
            </>
          ) : (
            <>
              <Send aria-hidden="true" size={20} />
              Publicar
            </>
          )}
        </button>
      }
    >
      <form id={idFormulario} className="flex flex-col gap-space-lg" onSubmit={enviar} noValidate>
        <section aria-label="Resumen" className="flex flex-col gap-space-sm">
          <div className="grid grid-cols-2 gap-space-sm">
            <Miniatura titulo="Foto" detalle="Sin datos de GPS" accion="Cambiar la foto" onCambiar={onCambiarFoto}>
              {miniatura ? (
                <img className="h-full w-full object-cover" src={miniatura} alt="Foto de la rebaja" />
              ) : null}
            </Miniatura>
            <Miniatura
              titulo="Ubicación marcada"
              detalle={`${ubicacion.lat.toFixed(4)}, ${ubicacion.lon.toFixed(4)}`}
              accion="Mover el pin"
              botonRef={pinRef}
              onCambiar={onMoverPin}
            >
              <MiniMapa ubicacion={ubicacion} />
            </Miniatura>
          </div>
          <p className="text-right text-body-sm text-on-surface-variant">Mapa © OpenStreetMap</p>
          {errores.ubicacion ? (
            <p className={ERROR} role="alert">
              {errores.ubicacion}
            </p>
          ) : null}
        </section>

        <fieldset
          ref={categoriasRef}
          className="flex flex-col gap-space-sm"
          aria-describedby={errores.categoria ? `${ids}-categoria-error` : undefined}
        >
          <legend className={`${ROTULO} float-left mb-space-sm w-full`}>Categoría</legend>
          {categorias ? (
            <div className="flex flex-wrap gap-space-sm">
              {categorias.map((c) => {
                const Icono = iconoCategoria(c.icono_slug)
                return (
                  <label key={c.id} className={CHIP}>
                    <input
                      className="sr-only"
                      type="radio"
                      name={`${ids}-categoria`}
                      value={c.id}
                      checked={categoriaId === c.id}
                      onChange={() => onCambiar({ categoriaId: c.id })}
                    />
                    <Icono aria-hidden="true" className="shrink-0" size={20} />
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
            <div className="flex flex-wrap gap-space-sm" role="status">
              <span className="sr-only">Cargando categorías…</span>
              {[28, 36, 24, 32].map((ancho) => (
                <span
                  key={ancho}
                  aria-hidden="true"
                  className="h-12 animate-pulse rounded-full bg-surface-container"
                  style={{ width: `${ancho * 0.25}rem` }}
                />
              ))}
            </div>
          )}
          {errores.categoria ? (
            <p className={ERROR} id={`${ids}-categoria-error`} role="alert">
              {errores.categoria}
            </p>
          ) : null}
        </fieldset>

        <div className="flex flex-col gap-space-sm">
          <div className="flex items-baseline justify-between gap-space-sm">
            <label className={ROTULO} htmlFor={`${ids}-descripcion`}>
              Descripción o precio
            </label>
            <small
              id={`${ids}-contador`}
              className={`text-body-sm tabular-nums ${largo > LARGO_MAXIMO ? 'font-semibold text-error' : 'text-on-surface-variant'}`}
            >
              {largo}/{LARGO_MAXIMO}
              <span className="sr-only"> caracteres</span>
            </small>
          </div>
          <textarea
            ref={descripcionRef}
            id={`${ids}-descripcion`}
            className={`${CONTROL} resize-none`}
            rows={3}
            placeholder="Ej.: Protector solar 2x1"
            value={descripcion}
            aria-invalid={Boolean(errores.descripcion)}
            aria-describedby={
              errores.descripcion ? `${ids}-contador ${ids}-descripcion-error` : `${ids}-contador`
            }
            onChange={(e) => onCambiar({ descripcion: e.target.value })}
          />
          {errores.descripcion ? (
            <p className={ERROR} id={`${ids}-descripcion-error`} role="alert">
              {errores.descripcion}
            </p>
          ) : null}
        </div>

        <ul className="flex flex-col gap-space-sm rounded-2xl bg-surface-container-low p-space-md text-body-md text-on-surface-variant">
          <li className="flex items-start gap-2">
            <ShieldCheck aria-hidden="true" className="mt-0.5 shrink-0 text-secondary" size={18} />
            Un moderador revisa tu oferta antes de que aparezca en el mapa.
          </li>
          <li className="flex items-start gap-2">
            <Clock aria-hidden="true" className="mt-0.5 shrink-0 text-tertiary" size={18} />
            Dura 24 horas desde que la publicas.
          </li>
        </ul>

        {errorApi ? (
          <p className={ERROR} role="alert">
            {errorApi}
          </p>
        ) : null}
      </form>
    </PlantillaPaso>
  )
}
