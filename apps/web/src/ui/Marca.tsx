// Marca de RadarOfertas (rebranding de diciembre de 2026): una pantalla de
// radar lima con su barrido y un punto coral, la oferta detectada. El mismo
// dibujo genera los íconos de la PWA (scripts/generar-iconos.sh).

interface Props {
  /** Lado en píxeles. */
  tamano?: number
  /** Gira el barrido; se detiene si la persona pidió menos movimiento. */
  animada?: boolean
  className?: string
}

export function SimboloRadar({ tamano = 32, animada = false, className = '' }: Props) {
  return (
    <svg
      aria-hidden="true"
      className={className}
      width={tamano}
      height={tamano}
      viewBox="0 0 48 48"
      fill="none"
    >
      <rect width="48" height="48" rx="14" fill="#c6f135" />
      <circle cx="24" cy="24" r="15" stroke="#0f1d14" strokeWidth="2.5" />
      <circle cx="24" cy="24" r="8.5" stroke="#0f1d14" strokeWidth="2.5" opacity="0.55" />
      <g className={animada ? 'animate-barrido origin-center' : ''} style={{ transformBox: 'view-box' }}>
        <path d="M24 24 L24 9 A15 15 0 0 1 37 16.5 Z" fill="#0f1d14" opacity="0.22" />
        <path d="M24 24 L37 16.5" stroke="#0f1d14" strokeWidth="2.5" strokeLinecap="round" />
      </g>
      <circle cx="24" cy="24" r="2.6" fill="#0f1d14" />
      <circle cx="31.5" cy="29.5" r="3.4" fill="#d6391a" stroke="#c6f135" strokeWidth="1.5" />
    </svg>
  )
}

/** Símbolo y nombre, para el encabezado y las pantallas de bienvenida. */
export default function Marca({
  tamano = 32,
  animada = false,
  tono = 'claro',
}: Props & { tono?: 'claro' | 'oscuro' }) {
  return (
    <span className="flex items-center gap-2.5">
      <SimboloRadar tamano={tamano} animada={animada} className="shrink-0" />
      <span
        className={`font-display text-[1.2rem] leading-none font-extrabold tracking-[-0.03em] ${
          tono === 'claro' ? 'text-on-primary' : 'text-on-surface'
        }`}
      >
        Radar<span className={tono === 'claro' ? 'text-white' : 'text-oferta'}>Ofertas</span>
      </span>
    </span>
  )
}
