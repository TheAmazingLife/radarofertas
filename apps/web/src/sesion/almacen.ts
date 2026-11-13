// Dónde vive el token de sesión en el navegador (research.md, D3).
// Si localStorage no está disponible (modo privado, navegador restringido),
// la sesión dura lo que dure la pestaña.

const CLAVE = 'radarofertas.sesion'

let enMemoria: string | null = null

export function guardarToken(token: string): void {
  enMemoria = token
  try {
    localStorage.setItem(CLAVE, token)
  } catch {
    // Sin almacenamiento persistente: queda solo en memoria.
  }
}

export function leerToken(): string | null {
  try {
    return localStorage.getItem(CLAVE) ?? enMemoria
  } catch {
    return enMemoria
  }
}

export function borrarToken(): void {
  enMemoria = null
  try {
    localStorage.removeItem(CLAVE)
  } catch {
    // Nada que borrar.
  }
}
