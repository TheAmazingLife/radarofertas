import { useEffect, useId, useState } from 'react'
import type { FormEvent } from 'react'
import type { ResultadoCaptura } from '../captura'
import { ErrorApi } from '../sesion/api'
import { obtenerCategorias, publicarOferta } from './api'
import type { Categoria } from './api'
import type { Borrador } from './borrador'
import { hayErrores, LARGO_MAXIMO, largoDescripcion, validarOferta } from './validar'
import type { ErroresOferta } from './validar'

// Formulario de publicar (RF-3, historias 1 y 2). La foto y el pin ya vienen
// del borrador; aquí se eligen la categoría y la descripción, y se envía.

interface Props {
  borrador: Borrador & { captura: ResultadoCaptura }
  onCambiar: (cambios: Pick<Partial<Borrador>, 'descripcion' | 'categoriaId'>) => void
  onCambiarFoto: () => void
  onMoverPin: () => void
  onPublicada: () => void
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
    } finally {
      setEnviando(false)
    }
  }

  return (
    <section className="pagina publicar">
      <h2>Publicar la rebaja</h2>

      <form className="formulario" onSubmit={enviar} noValidate>
        <div className="publicar__foto">
          {miniatura && <img src={miniatura} alt="Foto de la rebaja" />}
          <div className="publicar__acciones">
            <button className="boton publicar__secundario" type="button" onClick={onCambiarFoto}>
              Cambiar foto
            </button>
            <button className="boton publicar__secundario" type="button" onClick={onMoverPin}>
              Mover el pin
            </button>
          </div>
          {errores.ubicacion && (
            <p className="error" role="alert">
              {errores.ubicacion}
            </p>
          )}
        </div>

        <label className="campo" htmlFor={`${ids}-categoria`}>
          Categoría
        </label>
        {categorias ? (
          <select
            id={`${ids}-categoria`}
            className="publicar__control"
            value={categoriaId ?? ''}
            aria-invalid={Boolean(errores.categoria)}
            aria-describedby={errores.categoria ? `${ids}-categoria-error` : undefined}
            onChange={(e) =>
              onCambiar({ categoriaId: e.target.value ? Number(e.target.value) : null })
            }
          >
            <option value="">Elige una categoría</option>
            {categorias.map((c) => (
              <option key={c.id} value={c.id}>
                {c.nombre}
              </option>
            ))}
          </select>
        ) : errorCategorias ? (
          <div className="error" role="alert">
            <p className="publicar__sin-margen">{errorCategorias}</p>
            <button
              className="boton publicar__secundario"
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
          <p className="aviso publicar__sin-margen">Cargando categorías…</p>
        )}
        {errores.categoria && (
          <p className="error" id={`${ids}-categoria-error`} role="alert">
            {errores.categoria}
          </p>
        )}

        <label className="campo" htmlFor={`${ids}-descripcion`}>
          Descripción o precio
        </label>
        <textarea
          id={`${ids}-descripcion`}
          className="publicar__control"
          rows={3}
          placeholder="Ej.: Protector solar 2x1"
          value={descripcion}
          aria-invalid={Boolean(errores.descripcion)}
          aria-describedby={`${ids}-contador`}
          onChange={(e) => onCambiar({ descripcion: e.target.value })}
        />
        <small
          id={`${ids}-contador`}
          className={`publicar__contador${largo > LARGO_MAXIMO ? ' publicar__contador--excedido' : ''}`}
        >
          {largo} de {LARGO_MAXIMO} caracteres
        </small>
        {errores.descripcion && (
          <p className="error" role="alert">
            {errores.descripcion}
          </p>
        )}

        {errorApi && (
          <p className="error" role="alert">
            {errorApi}
          </p>
        )}

        <button className="boton" type="submit" disabled={enviando}>
          {enviando ? 'Publicando…' : 'Publicar'}
        </button>
      </form>
    </section>
  )
}
