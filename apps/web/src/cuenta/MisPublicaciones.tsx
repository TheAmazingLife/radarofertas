// Pantalla /mis-publicaciones: las ofertas propias que la purga aún no borró,
// en tres pestañas por estado (P-33 reabierta; API en la especificación 012).
// Se monta dentro de <RequiereSesion>.

import { Clock, EyeOff, Hourglass, Plus, RefreshCw, Store, XCircle } from 'lucide-react'
import type { LucideIcon } from 'lucide-react'
import { useCallback, useEffect, useId, useRef, useState } from 'react'
import { Link } from 'react-router-dom'
import { formatearTiempoRestante, formatearTiempoTranscurrido } from '../mapa/formato'
import { ErrorApi } from '../sesion/api'
import { iconoCategoria } from '../ui/categorias'
import { SimboloRadar } from '../ui/Marca'
import { BOTON_ACENTO, BOTON_SECUNDARIO, ERROR, PASTILLA, TARJETA } from '../ui/estilos'
import {
  contarPorPestana,
  explicacionEstado,
  obtenerMisOfertas,
  PESTANAS,
  pestanaDe,
  pestanaInicial,
  type EstadoOferta,
  type MiOferta,
  type Pestana,
} from './publicaciones'

const ERROR_GENERICO = 'No pudimos cargar tus publicaciones. Inténtalo de nuevo.'

const INSIGNIA: Record<EstadoOferta, { texto: string; clases: string; icono: LucideIcon }> = {
  pendiente: {
    texto: 'En revisión',
    clases: 'bg-tertiary-fixed text-on-tertiary-fixed',
    icono: Hourglass,
  },
  aprobada: {
    texto: 'En el mapa',
    clases: 'bg-secondary-fixed text-on-secondary-fixed',
    icono: Store,
  },
  rechazada: {
    texto: 'Rechazada',
    clases: 'bg-error-container text-on-error-container',
    icono: XCircle,
  },
  oculta: {
    texto: 'Oculta',
    clases: 'bg-surface-container-high text-on-surface-variant',
    icono: EyeOff,
  },
}

const VENCIDA = {
  texto: 'Vencida',
  clases: 'bg-surface-container-high text-on-surface-variant',
  icono: Clock,
}

const VACIA: Record<Pestana, string> = {
  revision: 'No tienes ofertas esperando revisión.',
  publicadas: 'No tienes ofertas en el mapa ahora.',
  no_publicadas: 'Ninguna de tus ofertas fue rechazada, ocultada ni venció.',
}

export default function MisPublicaciones() {
  const ids = useId()
  const [ofertas, setOfertas] = useState<MiOferta[] | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [cargando, setCargando] = useState(true)
  const [pestana, setPestana] = useState<Pestana | null>(null)
  // Número de la última carga: si dos responden en desorden, se descarta la vieja.
  const ultimaCarga = useRef(0)

  const cargar = useCallback(async () => {
    const numero = ++ultimaCarga.current
    setCargando(true)
    setError(null)
    try {
      const recibidas = await obtenerMisOfertas()
      if (numero !== ultimaCarga.current) return
      setOfertas(recibidas)
      // La primera vez se abre en la pestaña que tiene algo.
      setPestana((actual) => actual ?? pestanaInicial(recibidas))
    } catch (causa) {
      if (numero !== ultimaCarga.current) return
      setError(causa instanceof ErrorApi ? causa.message : ERROR_GENERICO)
    } finally {
      if (numero === ultimaCarga.current) setCargando(false)
    }
  }, [])

  useEffect(() => {
    void cargar()
  }, [cargar])

  // Al volver a la app puede que un moderador ya haya revisado algo.
  useEffect(() => {
    const alVolver = () => {
      if (document.visibilityState === 'visible') void cargar()
    }
    document.addEventListener('visibilitychange', alVolver)
    return () => document.removeEventListener('visibilitychange', alVolver)
  }, [cargar])

  const activa = pestana ?? 'revision'
  const cuenta = ofertas ? contarPorPestana(ofertas) : null
  const visibles = (ofertas ?? []).filter((o) => pestanaDe(o) === activa)
  const ahora = new Date()

  return (
    <section className="mx-auto flex w-full max-w-2xl flex-col gap-space-md p-gutter">
      <div className="flex items-center justify-between gap-space-sm">
        <div className="flex flex-col">
          <h2 className="font-display text-headline-md">Mis publicaciones</h2>
          <p className="text-body-sm text-on-surface-variant">
            Las ofertas se borran 24 horas después de publicarlas.
          </p>
        </div>
        <button
          className="flex size-12 shrink-0 cursor-pointer items-center justify-center rounded-full bg-surface-container-lowest text-on-surface ring-1 ring-outline-variant disabled:opacity-50"
          type="button"
          onClick={() => void cargar()}
          disabled={cargando}
          aria-label={cargando ? 'Cargando' : 'Recargar'}
        >
          <RefreshCw aria-hidden="true" className={cargando ? 'animate-spin' : ''} size={20} />
        </button>
      </div>

      <div
        className="grid grid-cols-3 gap-1 rounded-full bg-surface-container p-1"
        role="tablist"
        aria-label="Estado de las publicaciones"
      >
        {PESTANAS.map(({ valor, texto }) => {
          const elegida = valor === activa
          return (
            <button
              key={valor}
              id={`${ids}-tab-${valor}`}
              className={`flex min-h-12 cursor-pointer items-center justify-center gap-1 rounded-full px-1.5 text-label-md transition ${
                elegida ? 'bg-primary text-on-primary shadow-sm' : 'text-on-surface-variant'
              }`}
              type="button"
              role="tab"
              aria-selected={elegida}
              aria-controls={`${ids}-panel`}
              onClick={() => setPestana(valor)}
            >
              <span className="truncate">{texto}</span>
              {cuenta && cuenta[valor] > 0 && (
                <span
                  className={`min-w-5 rounded-full px-1.5 text-label-sm ${
                    elegida ? 'bg-primary-container text-on-primary-container' : 'bg-surface-container-highest'
                  }`}
                >
                  {cuenta[valor]}
                </span>
              )}
            </button>
          )
        })}
      </div>

      <div id={`${ids}-panel`} role="tabpanel" aria-labelledby={`${ids}-tab-${activa}`}>
        {error && ofertas !== null && (
          // Falló una recarga: se avisa y se siguen mostrando los datos anteriores.
          <p className={`${ERROR} mb-space-sm`} role="alert">
            {error}
          </p>
        )}
        {error && ofertas === null ? (
          <div className="flex flex-col gap-space-sm">
            <p className={ERROR} role="alert">
              {error}
            </p>
            <button className={BOTON_SECUNDARIO} type="button" onClick={() => void cargar()}>
              <RefreshCw aria-hidden="true" size={18} />
              Reintentar
            </button>
          </div>
        ) : ofertas === null ? (
          <ul className="flex flex-col gap-space-sm" aria-label="Cargando">
            {[0, 1, 2].map((n) => (
              <li key={n} className={`${TARJETA} flex animate-pulse gap-space-sm p-space-sm`}>
                <span className="size-20 rounded-2xl bg-surface-container" />
                <span className="flex flex-1 flex-col gap-2 py-1">
                  <span className="h-3 w-1/3 rounded bg-surface-container" />
                  <span className="h-4 w-4/5 rounded bg-surface-container" />
                  <span className="h-3 w-1/2 rounded bg-surface-container" />
                </span>
              </li>
            ))}
          </ul>
        ) : visibles.length === 0 ? (
          <div className="flex flex-col items-center gap-space-sm rounded-3xl bg-surface-container-low p-space-lg text-center">
            <SimboloRadar tamano={48} />
            <p className="text-body-lg text-on-surface-variant">{VACIA[activa]}</p>
            {activa !== 'no_publicadas' && (
              <Link className={BOTON_ACENTO} to="/publicar">
                <Plus aria-hidden="true" size={20} />
                Publicar una oferta
              </Link>
            )}
          </div>
        ) : (
          <ul className="flex flex-col gap-space-sm">
            {visibles.map((oferta) => (
              <Tarjeta key={oferta.id} oferta={oferta} ahora={ahora} />
            ))}
          </ul>
        )}
      </div>
    </section>
  )
}

function Tarjeta({ oferta, ahora }: { oferta: MiOferta; ahora: Date }) {
  const [fotoFalla, setFotoFalla] = useState(false)
  const insignia = INSIGNIA[oferta.estado]
  const IconoCategoria = iconoCategoria(oferta.categoria.icono_slug)
  // La ficha pública responde 404 a una aprobada vencida: solo se enlaza la vigente.
  const enMapa = oferta.estado === 'aprobada' && oferta.vigente
  const vencida = !oferta.vigente && oferta.estado !== 'rechazada'
  const vista = vencida ? VENCIDA : insignia
  const IconoEstado = vista.icono

  const contenido = (
    <>
      {fotoFalla ? (
        <span className="flex size-20 shrink-0 items-center justify-center rounded-2xl bg-surface-container text-on-surface-variant">
          <IconoCategoria aria-hidden="true" size={28} />
        </span>
      ) : (
        <img
          className="size-20 shrink-0 rounded-2xl bg-surface-container object-cover"
          src={oferta.fotoUrl}
          alt=""
          width={80}
          height={80}
          loading="lazy"
          onError={() => setFotoFalla(true)}
        />
      )}
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <p className="flex items-center gap-1 truncate text-label-md text-on-surface-variant">
          <IconoCategoria aria-hidden="true" size={13} className="shrink-0" />
          {oferta.categoria.nombre}
        </p>
        <p className="line-clamp-2 font-display text-title-md wrap-anywhere">{oferta.descripcion}</p>
        <p className="flex flex-wrap items-center gap-1.5">
          <span className={`${PASTILLA} shadow-none ${vista.clases}`}>
            <IconoEstado aria-hidden="true" size={12} />
            {vista.texto}
          </span>
          <span className="inline-flex items-center gap-1 text-label-md text-on-surface-variant">
            <Clock aria-hidden="true" size={12} />
            {enMapa
              ? formatearTiempoRestante(oferta.expiresAt, ahora)
              : `Publicada ${formatearTiempoTranscurrido(oferta.createdAt, ahora)}`}
          </span>
        </p>
        <p className="text-body-sm text-on-surface-variant">{explicacionEstado(oferta)}</p>
      </div>
    </>
  )

  return (
    <li className={`${TARJETA} overflow-hidden`}>
      {enMapa ? (
        <Link
          className="flex gap-space-sm p-space-sm"
          to={`/oferta/${oferta.id}`}
          aria-label={`Ver tu oferta: ${oferta.descripcion}`}
        >
          {contenido}
        </Link>
      ) : (
        <div className="flex gap-space-sm p-space-sm">{contenido}</div>
      )}
    </li>
  )
}
