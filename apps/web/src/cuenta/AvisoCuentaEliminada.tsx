// Aviso flotante tras la baja de la cuenta (especificación 011, FR-012).
//
// Se monta una vez en App. Aparece solo si la navegación trae el estado que
// deja MiCuenta; al cerrarlo se limpia ese estado (ver aviso.ts).

import { CircleCheck, X } from 'lucide-react'
import { useLocation, useNavigate } from 'react-router-dom'
import { TEXTO_CUENTA_ELIMINADA, vieneDeUnaBaja } from './aviso'

export default function AvisoCuentaEliminada() {
  const ubicacion = useLocation()
  const navegar = useNavigate()

  if (!vieneDeUnaBaja(ubicacion.state)) {
    return null
  }

  function cerrar() {
    navegar(ubicacion.pathname, { replace: true, state: null })
  }

  return (
    <div className="pointer-events-none fixed inset-x-0 top-[calc(env(safe-area-inset-top)+4rem)] z-[1100] flex justify-center px-gutter">
      <div
        className="pointer-events-auto flex w-full max-w-md items-start gap-space-sm rounded-xl bg-inverse-surface py-2 pl-3 pr-1 text-body-md text-inverse-on-surface shadow-md"
        role="status"
      >
        <CircleCheck aria-hidden="true" className="mt-2.5 shrink-0" size={20} />
        <p className="flex-1 py-2">{TEXTO_CUENTA_ELIMINADA}</p>
        <button
          className="inline-flex min-h-12 min-w-12 shrink-0 cursor-pointer items-center justify-center rounded-full"
          type="button"
          onClick={cerrar}
          aria-label="Cerrar aviso"
        >
          <X aria-hidden="true" size={20} />
        </button>
      </div>
    </div>
  )
}
