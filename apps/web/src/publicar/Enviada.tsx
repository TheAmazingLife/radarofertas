import { Clock, MapPinned, ShieldCheck } from 'lucide-react'
import { useEffect, useRef } from 'react'
import { Link } from 'react-router-dom'
import { SimboloRadar } from '../ui/Marca'
import { BOTON_PRIMARIO, BOTON_SECUNDARIO, SOBRETITULO } from '../ui/estilos'

// Pantalla final de publicar (RF-3): la oferta nace pendiente y un moderador
// la revisa antes de que aparezca en el mapa (RF-7).

const PASOS = [
  { Icono: ShieldCheck, texto: 'Un moderador la revisa.' },
  { Icono: MapPinned, texto: 'Si la aprueba, aparece en el mapa para todos.' },
  { Icono: Clock, texto: 'Dura 24 horas desde que la publicaste.' },
] as const

export default function Enviada({ onPublicarOtra }: { onPublicarOtra: () => void }) {
  const tituloRef = useRef<HTMLHeadingElement>(null)

  useEffect(() => {
    tituloRef.current?.focus({ preventScroll: true })
  }, [])

  return (
    <div className="flex h-full min-h-0 flex-col bg-surface">
      <div className="relative min-h-0 flex-1 overflow-y-auto">
        <section className="mx-auto flex w-full max-w-md flex-col items-center gap-space-lg px-gutter py-space-xl text-center">
          <div className="relative flex size-28 items-center justify-center">
            <span
              aria-hidden="true"
              className="absolute inset-0 animate-halo rounded-full bg-primary-container/60"
            />
            <SimboloRadar tamano={88} animada className="relative" />
          </div>

          <div className="flex flex-col gap-space-xs">
            <p className={SOBRETITULO}>Oferta enviada</p>
            <h2
              ref={tituloRef}
              tabIndex={-1}
              className="font-display text-headline-md text-on-surface focus:outline-none"
            >
              Tu oferta está en revisión
            </h2>
            <p className="text-body-lg text-on-surface-variant">Gracias por avisarle a tu barrio.</p>
          </div>

          <div className="w-full rounded-3xl bg-surface-container-lowest p-space-md text-left ring-1 ring-outline-variant/60">
            <h3 className="mb-space-sm text-title-md text-on-surface">Qué pasa ahora</h3>
            <ol className="flex flex-col gap-space-sm">
              {PASOS.map(({ Icono, texto }) => (
                <li key={texto} className="flex items-center gap-space-sm text-body-md text-on-surface">
                  <span className="flex size-9 shrink-0 items-center justify-center rounded-full bg-primary text-primary-container">
                    <Icono aria-hidden="true" size={18} />
                  </span>
                  {texto}
                </li>
              ))}
            </ol>
          </div>
        </section>
      </div>

      <div className="shrink-0 border-t border-outline-variant/50 bg-surface-bright px-gutter pt-space-sm pb-[calc(0.5rem_+_env(safe-area-inset-bottom))]">
        <div className="mx-auto flex w-full max-w-md gap-space-sm [&>*]:flex-1">
          <button className={BOTON_SECUNDARIO} type="button" onClick={onPublicarOtra}>
            Publicar otra
          </button>
          <Link className={BOTON_PRIMARIO} to="/">
            Volver al mapa
          </Link>
        </div>
        <Link
          className="mx-auto mt-1 flex min-h-12 items-center justify-center gap-1.5 text-label-lg text-on-surface underline decoration-2 decoration-primary-container underline-offset-4"
          to="/mis-publicaciones"
        >
          Ver mis publicaciones
        </Link>
      </div>
    </div>
  )
}
