// Campo de contraseña con botón para mostrarla u ocultarla (ingreso y registro).

import { Eye, EyeOff } from 'lucide-react'
import { useId, useState } from 'react'
import type { ReactNode } from 'react'
import { CAMPO, CONTROL } from '../ui/estilos'

interface Props {
  valor: string
  onCambio: (valor: string) => void
  autoComplete: 'current-password' | 'new-password'
  minLength?: number
  /** Texto de ayuda bajo el campo. */
  ayuda?: ReactNode
}

export default function CampoContrasena({ valor, onCambio, autoComplete, minLength, ayuda }: Props) {
  const id = useId()
  const [visible, setVisible] = useState(false)

  return (
    <div className={CAMPO}>
      <label htmlFor={id}>Contraseña</label>
      <div className="relative">
        <input
          id={id}
          className={`${CONTROL} pr-14`}
          type={visible ? 'text' : 'password'}
          autoComplete={autoComplete}
          autoCapitalize="none"
          autoCorrect="off"
          spellCheck={false}
          value={valor}
          onChange={(e) => onCambio(e.target.value)}
          minLength={minLength}
          aria-describedby={ayuda ? `${id}-ayuda` : undefined}
          required
        />
        <button
          className="absolute inset-y-0 right-0 flex w-12 cursor-pointer items-center justify-center rounded-r-2xl text-on-surface-variant hover:text-on-surface"
          type="button"
          aria-label={visible ? 'Ocultar contraseña' : 'Mostrar contraseña'}
          onClick={() => setVisible((v) => !v)}
        >
          {visible ? <EyeOff aria-hidden="true" size={20} /> : <Eye aria-hidden="true" size={20} />}
        </button>
      </div>
      {ayuda && (
        <small className="text-body-sm" id={`${id}-ayuda`}>
          {ayuda}
        </small>
      )}
    </div>
  )
}
