// Foto de una oferta en revisión (cola y ocultas por reporte). Se ve entera,
// sin recortar, y se abre completa en otra pestaña: el moderador busca rostros
// y patentes (FR-009).

import { Maximize2 } from 'lucide-react'

interface Props {
  url: string
  descripcion: string
}

export default function FotoRevision({ url, descripcion }: Props) {
  return (
    <a
      className="group relative block bg-primary"
      href={url}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={`Abrir la foto completa en otra pestaña: ${descripcion}`}
    >
      <img
        className="mx-auto max-h-[55vh] min-h-40 w-full object-contain"
        src={url}
        alt={`Foto de la oferta: ${descripcion}`}
      />
      <span
        aria-hidden="true"
        className="absolute right-space-sm bottom-space-sm inline-flex min-h-9 items-center gap-1.5 rounded-full bg-surface-container-lowest/95 px-3 text-label-md text-on-surface shadow-sm transition group-hover:bg-primary-container"
      >
        <Maximize2 size={14} />
        Ver completa
      </span>
    </a>
  )
}
