// Textos del aviso a quien publica (especificación 008, P-33; research D9).
// Funciones puras para poder probarlas sin navegador.

import type { Cuenta } from '../sesion/api'

/** Con este número de advertencias en 24 h se avisa (RB-7). */
export const ADVERTENCIAS_PARA_AVISAR = 2

/** Fecha y hora de término de la suspensión, en la hora de Chile. */
export function formatearHasta(iso: string): string {
  return new Intl.DateTimeFormat('es-CL', {
    day: 'numeric',
    month: 'long',
    hour: '2-digit',
    minute: '2-digit',
    timeZone: 'America/Santiago',
  }).format(new Date(iso))
}

/** Texto del aviso por advertencias, o null si no corresponde mostrarlo. */
export function avisoAdvertencias(cuenta: Pick<Cuenta, 'estado' | 'advertencias'>): string | null {
  const n = cuenta.advertencias ?? 0
  if (cuenta.estado === 'suspendido' || n < ADVERTENCIAS_PARA_AVISAR) return null
  return (
    `Tienes ${n} advertencias en las últimas 24 horas porque la comunidad reportó ofertas tuyas. ` +
    'Con una más, no podrás publicar durante 7 días.'
  )
}

/** Texto de la suspensión: con fecha de término si es por advertencias. */
export function textoSuspension(cuenta: Pick<Cuenta, 'suspendida_hasta'>): string {
  if (cuenta.suspendida_hasta) {
    return `Tu cuenta no puede publicar ofertas hasta el ${formatearHasta(cuenta.suspendida_hasta)}.`
  }
  return 'Tu cuenta está suspendida y no puede publicar ofertas.'
}
