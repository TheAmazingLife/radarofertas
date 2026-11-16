/** Las pantallas con navegación inferior: el mapa y la lista. */
export function esPestana(ruta: string): boolean {
  return ruta === '/' || ruta === '/lista'
}
