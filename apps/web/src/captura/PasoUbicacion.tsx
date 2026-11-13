import { CENTRO_PREDEFINIDO } from '../lib/config'
import type { Coordenadas } from '../lib/config'

// Versión mínima del paso de ubicación, para integrar el contrato con la 003.
// Entrega la ubicación inicial o la Plaza de la Independencia, solo en
// desarrollo. La reemplaza la historia 2 (tasks.md, fase 4).

interface Props {
  inicial?: Coordenadas
  onConfirmar: (ubicacion: Coordenadas) => void
  onVolver?: () => void
}

export function PasoUbicacion({ inicial, onConfirmar, onVolver }: Props) {
  return (
    <section className="captura__paso">
      <h2 className="captura__titulo">Ubicación del local</h2>
      <p className="aviso captura__aviso">En construcción.</p>
      <div className="captura__relleno" />
      <div className="captura__acciones captura__acciones--columna">
        {import.meta.env.DEV && (
          <button
            className="boton"
            type="button"
            onClick={() => onConfirmar(inicial ?? CENTRO_PREDEFINIDO)}
          >
            Usar la Plaza de la Independencia
          </button>
        )}
        {onVolver && (
          <button className="captura__enlace" type="button" onClick={onVolver}>
            Cambiar la foto
          </button>
        )}
      </div>
    </section>
  )
}
