// Cabecera de las pantallas de ingreso y registro: el título y, si la persona
// llegó desde otra pantalla, por qué se le pide la cuenta. La marca ya está en
// el encabezado.

import { LockKeyhole } from 'lucide-react'
import type { ReactNode } from 'react'

interface Props {
  titulo: string
  contexto: string | null
  children?: ReactNode
}

export default function Bienvenida({ titulo, contexto, children }: Props) {
  return (
    <header className="flex flex-col gap-space-md pt-space-sm pb-space-sm">
      {contexto && (
        <p className="flex items-center gap-2.5 rounded-2xl bg-primary px-4 py-3 text-title-md text-on-primary">
          <LockKeyhole aria-hidden="true" size={18} className="shrink-0 text-primary-container" />
          {contexto}
        </p>
      )}
      <div className="flex flex-col gap-1">
        <h2 className="font-display text-headline-lg-mobile">{titulo}</h2>
        {children}
      </div>
    </header>
  )
}
