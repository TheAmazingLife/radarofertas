// Vigencia de la ficha en el reloj del dispositivo (007, research D7).
//
// Es solo un resguardo: la API ya no entrega ofertas vencidas (FR-002). Sirve
// para no dejar datos viejos en pantalla si el reloj pasa `expiresAt` con la
// ficha abierta.

/** Verdadero cuando `ahora` ya alcanzó `expiresAt`, o si la fecha no se lee. */
export function haVencido(expiresAt: string, ahora: Date = new Date()): boolean {
  const vence = new Date(expiresAt).getTime()
  if (Number.isNaN(vence)) return true
  return ahora.getTime() >= vence
}
