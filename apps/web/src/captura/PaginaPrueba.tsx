import { useEffect, useState } from 'react'
import { CapturaOferta } from './CapturaOferta'
import { MEDIDA_PROCESAMIENTO } from './procesarFoto'
import type { ResultadoCaptura } from './tipos'

// Página de prueba de la captura. Solo existe en desarrollo (ver App.tsx) y
// se quita cuando la 003 monte el componente en /publicar (tasks.md T028).
// Lo que muestra no se envía ni se guarda: sirve para las validaciones de
// specs/002-captura-foto-pin/quickstart.md.

type Vista =
  | { tipo: 'capturando'; inicial?: ResultadoCaptura; paso: 'foto' | 'ubicacion' }
  | { tipo: 'listo'; resultado: ResultadoCaptura; tiempoMs: number | null }

function ultimoTiempoMs(): number | null {
  const medidas = performance.getEntriesByName(MEDIDA_PROCESAMIENTO)
  return medidas.length ? medidas[medidas.length - 1].duration : null
}

export default function PaginaPrueba() {
  const [vista, setVista] = useState<Vista>({ tipo: 'capturando', paso: 'foto' })
  const [url, setUrl] = useState<string | null>(null)

  const archivo = vista.tipo === 'listo' ? vista.resultado.foto.archivo : null
  useEffect(() => {
    if (!archivo) {
      setUrl(null)
      return
    }
    const nueva = URL.createObjectURL(archivo)
    setUrl(nueva)
    return () => URL.revokeObjectURL(nueva)
  }, [archivo])

  if (vista.tipo === 'capturando') {
    return (
      <div className="captura-prueba">
        <CapturaOferta
          inicial={vista.inicial}
          pasoInicial={vista.paso}
          onListo={(resultado) =>
            setVista({ tipo: 'listo', resultado, tiempoMs: ultimoTiempoMs() })
          }
        />
      </div>
    )
  }

  const { foto, ubicacion } = vista.resultado
  const extension = foto.tipo === 'image/webp' ? 'webp' : 'jpg'

  return (
    <section className="captura-prueba__resultado">
      <h2>Resultado de la captura</h2>
      <p className="aviso">Página de prueba: solo existe en desarrollo.</p>
      {url && <img src={url} alt="Foto procesada" />}
      <dl>
        <dt>Tipo</dt>
        <dd>{foto.tipo}</dd>
        <dt>Peso</dt>
        <dd>
          {(foto.archivo.size / 1024).toFixed(1)} KB ({foto.archivo.size} bytes)
        </dd>
        <dt>Dimensiones</dt>
        <dd>
          {foto.ancho} × {foto.alto} px
        </dd>
        <dt>Procesamiento</dt>
        <dd>{vista.tiempoMs === null ? 'Sin medida' : `${Math.round(vista.tiempoMs)} ms`}</dd>
        <dt>Latitud</dt>
        <dd>{ubicacion.lat.toFixed(6)}</dd>
        <dt>Longitud</dt>
        <dd>{ubicacion.lon.toFixed(6)}</dd>
      </dl>
      <div className="formulario">
        {url && (
          <a href={url} download={`foto-procesada.${extension}`}>
            Descargar la foto procesada
          </a>
        )}
        <button
          className="boton"
          type="button"
          onClick={() =>
            setVista({ tipo: 'capturando', inicial: vista.resultado, paso: 'ubicacion' })
          }
        >
          Mover el pin (misma foto)
        </button>
        <button
          className="boton"
          type="button"
          onClick={() => setVista({ tipo: 'capturando', paso: 'foto' })}
        >
          Capturar otra
        </button>
      </div>
    </section>
  )
}
