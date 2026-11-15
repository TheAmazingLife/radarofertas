import type { ResultadoCaptura } from '../captura'

// Borrador de la publicación en memoria (specs/003-publicar-oferta/research.md D10).
//
// Vive en una variable del módulo, no en el estado de la pantalla: cuando la
// sesión vence, RequiereSesion desmonta /publicar y lleva a /ingresar; al
// volver, la foto, el pin y el texto siguen aquí (historia 3, FR-013). Un Blob
// no cabe en localStorage, así que si se recarga la página el borrador se
// pierde: el borrador sin conexión (RF-3 EX-3) está fuera del MVP.

export interface Borrador {
  /** Cuenta dueña del borrador: si ingresa otra, se descarta. */
  cuentaId: string
  /** Se manda como `id` en cada intento: un reintento no duplica la oferta (D9). */
  id: string
  captura: ResultadoCaptura | null
  descripcion: string
  categoriaId: number | null
}

let actual: Borrador | null = null

/**
 * UUID v4. `crypto.randomUUID` solo existe en contextos seguros (HTTPS o
 * localhost); en un teléfono que entra por la red local con HTTP se arma con
 * `getRandomValues`, que sí está.
 */
export function nuevoId(cripto: Pick<Crypto, 'getRandomValues'> & Partial<Crypto> = crypto): string {
  if (typeof cripto.randomUUID === 'function') {
    return cripto.randomUUID()
  }
  const bytes = cripto.getRandomValues(new Uint8Array(16))
  bytes[6] = (bytes[6] & 0x0f) | 0x40 // versión 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80 // variante RFC 4122
  const hex = Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('')
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`
}

export function borradorNuevo(cuentaId: string): Borrador {
  return { cuentaId, id: nuevoId(), captura: null, descripcion: '', categoriaId: null }
}

/** El borrador de esta cuenta, o uno nuevo si no hay o era de otra cuenta. */
export function leerBorrador(cuentaId: string): Borrador {
  if (actual === null || actual.cuentaId !== cuentaId) {
    actual = borradorNuevo(cuentaId)
  }
  return actual
}

export function guardarBorrador(borrador: Borrador): void {
  actual = borrador
}

/** Se llama al publicar: lo siguiente parte de cero, con otro id. */
export function descartarBorrador(): void {
  actual = null
}
