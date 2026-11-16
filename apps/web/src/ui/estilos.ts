// Clases compartidas por todas las pantallas (ADR-008). Los tokens están en
// `tema.css`. Todo control mide al menos 48 × 48 px (RNF-U-3).

const BOTON =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-2 rounded-xl px-4 text-center text-title-md transition active:scale-[0.98] disabled:cursor-default disabled:opacity-60 disabled:active:scale-100'

/** Acción principal de la pantalla. */
export const BOTON_PRIMARIO = `${BOTON} bg-primary text-on-primary shadow-sm`

/** Acción secundaria, junto a una principal. */
export const BOTON_SECUNDARIO = `${BOTON} bg-surface-container text-on-surface`

/** Aprobar o confirmar algo de la comunidad. */
export const BOTON_POSITIVO = `${BOTON} bg-secondary text-on-secondary shadow-sm`

/** Rechazar o descartar. */
export const BOTON_PELIGRO = `${BOTON} bg-error text-on-error shadow-sm`

/** Acción de poco peso, con aspecto de enlace. */
export const BOTON_TEXTO =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-1.5 rounded-xl px-2 text-label-lg text-primary underline disabled:cursor-default disabled:opacity-60'

/** Botón redondo que flota sobre el mapa. */
export const BOTON_FLOTANTE =
  'flex size-12 cursor-pointer items-center justify-center rounded-full bg-surface-container-lowest text-primary shadow-md transition active:scale-90 disabled:cursor-default disabled:opacity-60'

/** Enlace dentro de un texto. */
export const ENLACE = 'font-semibold text-primary underline'

/** Página de formulario o de texto, centrada y angosta. */
export const PAGINA = 'mx-auto flex w-full max-w-md flex-col gap-space-md px-gutter py-space-lg'

export const TITULO = 'text-headline-md'

export const FORMULARIO = 'flex flex-col gap-space-md'

/** Bloque que agrupa una parte de la pantalla. */
export const TARJETA = 'rounded-2xl bg-surface-container-lowest shadow-sm'

/** Zona de un formulario, sobre el fondo de la página. */
export const SECCION = 'flex flex-col gap-space-sm rounded-xl bg-surface-container-low p-space-md'

/** Etiqueta con su control adentro. */
export const CAMPO = 'flex flex-col gap-1.5 text-label-lg text-on-surface-variant'

/** Campo de texto. Letra de 16 px: con menos, Safari iOS acerca la página. */
export const CONTROL =
  'min-h-12 w-full rounded-xl border border-outline-variant bg-surface-container-lowest px-3 py-3 text-body-lg text-on-surface placeholder:text-on-surface-variant/70 focus:border-primary focus:outline-2 focus:outline-primary aria-invalid:border-error'

export const AVISO = 'rounded-xl bg-surface-container px-3 py-3 text-body-md text-on-surface-variant'

export const ERROR =
  'rounded-xl bg-error-container px-3 py-3 text-body-md font-medium text-on-error-container'

/** Dato corto sobre una foto o en una tarjeta: categoría, distancia, vigencia. */
export const PASTILLA = 'inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-label-md shadow-sm'
