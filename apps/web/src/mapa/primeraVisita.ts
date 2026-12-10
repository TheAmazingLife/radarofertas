// Aviso de la primera visita al mapa: RadarOfertas está empezando y puede
// haber pocas ofertas. Solo se guarda una marca de "ya visto", sin datos
// personales.
//
// - Cerrado con «No volver a mostrar»: localStorage, no vuelve a salir.
// - Cerrado sin marcarla: sessionStorage, vuelve en la próxima visita.
// Si el almacenamiento no está disponible (modo privado, navegador
// restringido), la marca dura lo que dure la pestaña.

export const CLAVE_AVISO = 'radarofertas.aviso-inicial'

let cerradoEnMemoria = false

function leer(almacen: () => Storage): boolean {
  try {
    return almacen().getItem(CLAVE_AVISO) !== null
  } catch {
    return false
  }
}

export function debeMostrarAviso(): boolean {
  if (cerradoEnMemoria) return false
  return !leer(() => localStorage) && !leer(() => sessionStorage)
}

export function cerrarAviso(noVolverAMostrar: boolean): void {
  cerradoEnMemoria = true
  try {
    const almacen = noVolverAMostrar ? localStorage : sessionStorage
    almacen.setItem(CLAVE_AVISO, '1')
  } catch {
    // Sin almacenamiento: queda cerrado solo en memoria.
  }
}

/** Solo para las pruebas: olvida el cierre en memoria. */
export function reiniciarAvisoEnMemoria(): void {
  cerradoEnMemoria = false
}
