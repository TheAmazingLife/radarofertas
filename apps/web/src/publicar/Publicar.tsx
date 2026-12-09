import { Hourglass, TriangleAlert } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { CapturaOferta } from '../captura'
import type { ResultadoCaptura } from '../captura'
import { useSesion } from '../sesion/SesionContext'
import { borradorNuevo, descartarBorrador, guardarBorrador, leerBorrador } from './borrador'
import type { Borrador } from './borrador'
import { BOTON_PRIMARIO, ENLACE, ERROR, PAGINA, TITULO } from '../ui/estilos'
import { avisoAdvertencias, textoSuspension } from './aviso'
import { FormularioOferta } from './FormularioOferta'

// Pantalla /publicar (especificación 003, RF-3): captura (002) → formulario →
// "Tu oferta está en revisión". Se monta dentro de <RequiereSesion>.
//
// Aviso a quien publica (especificación 008, P-33): al entrar y después de
// publicar se vuelve a leer la cuenta, para mostrar las advertencias o hasta
// cuándo rige una suspensión.

type Paso =
  | { tipo: 'captura'; pasoInicial: 'foto' | 'ubicacion'; inicial?: Partial<ResultadoCaptura> }
  | { tipo: 'formulario' }
  | { tipo: 'enviada' }

export default function Publicar() {
  const { cuenta, refrescar } = useSesion()

  // Al entrar: el estado de la cuenta puede haber cambiado desde que se abrió
  // la sesión (advertencias o suspensión).
  useEffect(() => {
    void refrescar()
  }, [refrescar])

  if (cuenta === null) {
    return null // RequiereSesion ya redirige a /ingresar.
  }
  if (cuenta.estado === 'suspendido') {
    // Se avisa antes de capturar; la API igual lo rechazaría con 403 (historia 3).
    return (
      <section className={PAGINA}>
        <h2 className={TITULO}>Publicar una oferta</h2>
        <p className={ERROR} role="alert">
          {textoSuspension(cuenta)}
        </p>
        <Link className={ENLACE} to="/">
          Volver al mapa
        </Link>
      </section>
    )
  }
  // La key reinicia la pantalla si cambia la cuenta.
  return (
    <>
      <AvisoAdvertencias texto={avisoAdvertencias(cuenta)} />
      <PublicarConCuenta key={cuenta.id} cuentaId={cuenta.id} refrescarCuenta={refrescar} />
    </>
  )
}

function AvisoAdvertencias({ texto }: { texto: string | null }) {
  if (texto === null) return null
  return (
    <p
      className="mx-gutter mt-space-sm flex items-start gap-2 rounded-xl bg-tertiary-fixed px-3 py-3 text-body-md text-on-tertiary-fixed"
      role="status"
    >
      <TriangleAlert aria-hidden="true" className="mt-0.5 shrink-0" size={18} />
      {texto}
    </p>
  )
}

function PublicarConCuenta({
  cuentaId,
  refrescarCuenta,
}: {
  cuentaId: string
  refrescarCuenta: () => Promise<void>
}) {
  const navegar = useNavigate()
  const [borrador, setBorrador] = useState<Borrador>(() => leerBorrador(cuentaId))
  const [paso, setPaso] = useState<Paso>(() =>
    borrador.captura ? { tipo: 'formulario' } : { tipo: 'captura', pasoInicial: 'foto' },
  )

  // Todo cambio queda en el borrador del módulo, que sobrevive al paso por
  // /ingresar (research.md D10).
  useEffect(() => {
    guardarBorrador(borrador)
  }, [borrador])

  if (paso.tipo === 'enviada') {
    return (
      <section className={`${PAGINA} items-center text-center`}>
        <span className="flex size-16 items-center justify-center rounded-full bg-tertiary-fixed text-on-tertiary-fixed">
          <Hourglass aria-hidden="true" size={32} />
        </span>
        <h2 className={TITULO}>Tu oferta está en revisión</h2>
        <p className="text-body-lg text-on-surface-variant">
          Un moderador la revisará antes de que aparezca en el mapa.
        </p>
        <button
          className={`${BOTON_PRIMARIO} w-full`}
          type="button"
          onClick={() => setPaso({ tipo: 'captura', pasoInicial: 'foto' })}
        >
          Publicar otra
        </button>
        <Link className={ENLACE} to="/">
          Volver al mapa
        </Link>
      </section>
    )
  }

  const { captura } = borrador

  if (paso.tipo === 'captura' || captura === null) {
    const inicial = paso.tipo === 'captura' ? paso.inicial : undefined
    return (
      // El componente de captura (002) ocupa el alto de su contenedor; el mapa
      // lo necesita para dibujarse.
      <div className="flex h-full flex-col">
        <CapturaOferta
          inicial={inicial}
          pasoInicial={paso.tipo === 'captura' ? paso.pasoInicial : 'foto'}
          onListo={(resultado) => {
            setBorrador((anterior) => ({ ...anterior, captura: resultado }))
            setPaso({ tipo: 'formulario' })
          }}
          // Sin captura previa, salir lleva al mapa; con ella, vuelve al
          // formulario sin perder nada.
          onCancelar={captura ? () => setPaso({ tipo: 'formulario' }) : () => navegar('/')}
        />
      </div>
    )
  }

  return (
    <FormularioOferta
      borrador={{ ...borrador, captura }}
      onCambiar={(cambios) => setBorrador((anterior) => ({ ...anterior, ...cambios }))}
      // Otra foto, el mismo pin.
      onCambiarFoto={() =>
        setPaso({ tipo: 'captura', pasoInicial: 'foto', inicial: { ubicacion: captura.ubicacion } })
      }
      // Misma foto, otro pin (RF-3 EX-2; contrato 002 → 003).
      onMoverPin={() => setPaso({ tipo: 'captura', pasoInicial: 'ubicacion', inicial: captura })}
      // Un 403 al publicar es una suspensión: al releer la cuenta, Publicar
      // muestra hasta cuándo rige (P-33).
      onSuspendida={() => void refrescarCuenta()}
      onPublicada={() => {
        void refrescarCuenta()
        descartarBorrador()
        setBorrador(borradorNuevo(cuentaId))
        setPaso({ tipo: 'enviada' })
      }}
    />
  )
}
