// Enlace de navegación de la ficha (007, research D6).
//
// La URL universal de Google Maps abre la aplicación si está instalada y el
// navegador si no, sin clave de API ni cuota (constitución I). Un solo enlace
// sirve en Android, iPhone y computador (RF-7, RF-7 EX-2).

/** Destino con las coordenadas del local, en el orden que espera Google Maps. */
export function enlaceNavegacion(lat: number, lon: number): string {
  return `https://www.google.com/maps/dir/?api=1&destination=${lat},${lon}`
}
