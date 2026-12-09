import type { ManifestOptions, VitePWAOptions } from 'vite-plugin-pwa'

/*
 * Configuración de la PWA instalable (vite-plugin-pwa). La usa vite.config.ts
 * y la revisa opciones.test.ts.
 *
 * Colores de src/tema.css: el fondo toma `surface` y la barra del sistema,
 * `primary`, el mismo color del encabezado. Los íconos salen de scripts/generar-iconos.sh.
 */
export const MANIFIESTO: Partial<ManifestOptions> = {
  name: 'RadarOfertas',
  short_name: 'RadarOfertas',
  description: 'Rebajas presenciales de corta duración en el Gran Concepción',
  lang: 'es-CL',
  id: '/',
  start_url: '/',
  scope: '/',
  display: 'standalone',
  background_color: '#f4f5ef', // --color-surface
  theme_color: '#0f1d14', // --color-primary (encabezado)
  icons: [
    { src: '/iconos/icono-192.png', sizes: '192x192', type: 'image/png', purpose: 'any' },
    { src: '/iconos/icono-512.png', sizes: '512x512', type: 'image/png', purpose: 'any' },
    {
      src: '/iconos/icono-maskable-512.png',
      sizes: '512x512',
      type: 'image/png',
      purpose: 'maskable',
    },
  ],
}

export const OPCIONES_PWA: Partial<VitePWAOptions> = {
  // El service worker nuevo se activa apenas se instala y borra los precachés
  // viejos. src/pwa/registrar.ts lo registra y decide cuándo recargar la
  // página para que tome la versión nueva.
  registerType: 'autoUpdate',
  injectRegister: false,
  manifest: MANIFIESTO,
  manifestFilename: 'manifest.webmanifest',
  // Los íconos ya entran al precaché por globPatterns; así no van repetidos.
  includeManifestIcons: false,
  workbox: {
    // Solo el shell de la aplicación: HTML, JS, CSS, íconos y las fuentes
    // (Inter para el texto y Bricolage Grotesque para los títulos, subconjuntos
    // latin y latin-ext, que cubren el español).
    globPatterns: [
      '**/*.{html,js,css}',
      'assets/inter-latin-*.woff2',
      'assets/bricolage-grotesque-latin-*.woff2',
      'favicon.svg',
      'iconos/*.png',
    ],
    // Las rutas de la SPA (/lista, /oferta/:id, ...) se responden con el
    // index.html precacheado.
    navigateFallback: 'index.html',
    // `autoUpdate` solo los activa por su cuenta cuando el plugin inyecta el
    // registro; aquí lo hace registrar.ts, así que van explícitos.
    skipWaiting: true,
    clientsClaim: true,
    cleanupOutdatedCaches: true,
    // Sin `runtimeCaching`, a propósito: el service worker no intercepta nada
    // fuera del precaché, así que la API (VITE_API_URL), las fotos de R2 y
    // las teselas del mapa van siempre a la red. ADR-006 exige que el mapa
    // muestre en ≤ 5 s lo aprobado y oculte de inmediato lo reportado. Así
    // tampoco quedan datos personales ni la posición en el caché (Ley 21.719).
  },
}
