import { Ban, TriangleAlert } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { CapturaOferta } from '../captura'
import type { ResultadoCaptura } from '../captura'
import { useSesion } from '../sesion/SesionContext'
import { borradorNuevo, descartarBorrador, guardarBorrador, leerBorrador } from './borrador'
import type { Borrador } from './borrador'
import { BOTON_PRIMARIO, PAGINA, TARJETA, TITULO } from '../ui/estilos'
import { avisoAdvertencias, textoSuspension } from './aviso'
import Enviada from './Enviada'
import { FormularioOferta } from './FormularioOferta'

// Pantalla /publicar (especificación 003, RF-3): un asistente de tres pasos,
// Foto · Ubicación (captura, 002) · Detalles (formulario), y al final "Tu
// oferta está en revisión". Se monta dentro de <RequiereSesion>.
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
      <section className={`${PAGINA} justify-center`}>
        <div className={`${TARJETA} flex flex-col items-center gap-space-md p-space-lg text-center`}>
          <span className="flex size-16 items-center justify-center rounded-full bg-error-container text-on-error-container">
            <Ban aria-hidden="true" size={30} />
          </span>
          <h2 className={TITULO}>No puedes publicar por ahora</h2>
          <p className="text-body-lg text-on-surface-variant" role="alert">
            {textoSuspension(cuenta)}
          </p>
          <Link className={`${BOTON_PRIMARIO} w-full`} to="/">
            Volver al mapa
          </Link>
        </div>
      </section>
    )
  }
  // La key reinicia la pantalla si cambia la cuenta.
  return (
    <div className="flex h-full min-h-0 flex-col">
      <AvisoAdvertencias texto={avisoAdvertencias(cuenta)} />
      <div className="min-h-0 flex-1">
        <PublicarConCuenta key={cuenta.id} cuentaId={cuenta.id} refrescarCuenta={refrescar} />
      </div>
    </div>
  )
}

function AvisoAdvertencias({ texto }: { texto: string | null }) {
  if (texto === null) return null
  return (
    <p
      className="flex shrink-0 items-start gap-2 border-b border-tertiary-fixed-dim bg-tertiary-fixed px-gutter py-2.5 text-body-md text-on-tertiary-fixed"
      role="status"
    >
      <TriangleAlert aria-hidden="true" className="mt-0.5 shrink-0 text-tertiary" size={18} />
      <span className="mx-auto w-full max-w-2xl">{texto}</span>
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
    return <Enviada onPublicarOtra={() => setPaso({ tipo: 'captura', pasoInicial: 'foto' })} />
  }

  const { captura } = borrador
  // Salir lleva al mapa. El borrador queda en memoria: si ya tenía foto y pin,
  // al volver a /publicar se retoma en Detalles.
  const salir = () => navegar('/')

  if (paso.tipo === 'captura' || captura === null) {
    const inicial = paso.tipo === 'captura' ? paso.inicial : undefined
    return (
      // La captura (002) ocupa el alto de su contenedor; el mapa lo necesita
      // para dibujarse.
      <CapturaOferta
        inicial={inicial}
        pasoInicial={paso.tipo === 'captura' ? paso.pasoInicial : 'foto'}
        onListo={(resultado) => {
          setBorrador((anterior) => ({ ...anterior, captura: resultado }))
          setPaso({ tipo: 'formulario' })
        }}
        onCancelar={salir}
      />
    )
  }

  return (
    <FormularioOferta
      borrador={{ ...borrador, captura }}
      onCambiar={(cambios) => setBorrador((anterior) => ({ ...anterior, ...cambios }))}
      // Abre la foto actual con "Repetir"; otra foto vuelve aquí con el mismo pin.
      onCambiarFoto={() => setPaso({ tipo: 'captura', pasoInicial: 'foto', inicial: captura })}
      // Misma foto, otro pin (RF-3 EX-2; contrato 002 → 003).
      onMoverPin={() => setPaso({ tipo: 'captura', pasoInicial: 'ubicacion', inicial: captura })}
      // Un 403 al publicar es una suspensión: al releer la cuenta, Publicar
      // muestra hasta cuándo rige (P-33).
      onSuspendida={() => void refrescarCuenta()}
      onSalir={salir}
      onPublicada={() => {
        void refrescarCuenta()
        descartarBorrador()
        setBorrador(borradorNuevo(cuentaId))
        setPaso({ tipo: 'enviada' })
      }}
    />
  )
}
