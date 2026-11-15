import { useMemo } from 'react'
import { Link } from 'react-router-dom'
import { formatearDistancia, formatearTiempoRestante } from '../mapa/formato'
import { distanciaM } from '../mapa/haversine'
import { useOfertasCercanas } from '../mapa/useOfertasCercanas'
import './lista.css'

// Lista de ofertas ordenada por cercanía (RF-5). Se ve sin cuenta (ADR-003).
// La distancia que se muestra y el orden salen de Haversine en el cliente
// (P-40), medidos desde la persona o, sin su ubicación, desde el centro
// predefinido (RF-5 FA-1).
export default function Lista() {
  const { origen, esCentroPorDefecto, ofertas, cargando, error, recargar } = useOfertasCercanas()

  const ordenadas = useMemo(() => {
    if (!origen) return []
    return ofertas
      .map((oferta) => ({ oferta, distancia: distanciaM(origen, oferta) }))
      .sort((a, b) => a.distancia - b.distancia)
  }, [ofertas, origen])

  const ahora = new Date()

  return (
    <div className="lista">
      <div className="lista__barra">
        <Link className="boton lista__enlace" to="/">
          Ver mapa
        </Link>
        <button className="boton" type="button" onClick={recargar} disabled={cargando}>
          {cargando ? 'Cargando…' : 'Recargar'}
        </button>
      </div>

      {esCentroPorDefecto && (
        <p className="aviso lista__aviso">
          No tenemos tu ubicación: las distancias se miden desde la Plaza de la Independencia.
        </p>
      )}

      {error && (
        <p className="error" role="alert">
          {error}
        </p>
      )}

      {!cargando && !error && ordenadas.length === 0 && (
        <p className="aviso lista__aviso">
          No hay ofertas cerca. <Link to="/publicar">Publica una</Link>.
        </p>
      )}

      <ul className="lista__ofertas">
        {ordenadas.map(({ oferta, distancia }) => (
          <li key={oferta.id} className="lista__tarjeta">
            <img
              className="lista__foto"
              src={oferta.fotoUrl}
              alt={oferta.descripcion}
              loading="lazy"
              width={88}
              height={88}
            />
            <div className="lista__datos">
              <p className="lista__categoria">{oferta.categoria.nombre}</p>
              <p className="lista__descripcion">{oferta.descripcion}</p>
              <p className="lista__detalle">
                <span className="lista__distancia">{formatearDistancia(distancia)}</span>
                {' · '}
                {formatearTiempoRestante(oferta.expiresAt, ahora)}
              </p>
            </div>
          </li>
        ))}
      </ul>
    </div>
  )
}
