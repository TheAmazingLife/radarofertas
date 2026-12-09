// Clases compartidas por todas las pantallas (ADR-008). Los tokens están en
// `tema.css`. Todo control mide al menos 48 × 48 px (RNF-U-3).

const BOTON =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-2 rounded-full px-5 text-center text-title-md transition duration-150 active:scale-[0.97] disabled:cursor-default disabled:opacity-50 disabled:active:scale-100'

/** Acción principal de la pantalla. */
export const BOTON_PRIMARIO = `${BOTON} bg-primary text-on-primary shadow-[0_6px_16px_-6px_rgba(15,29,20,0.55)] hover:bg-[#1c2e22]`

/** Acción destacada de la marca (publicar): lima sobre tinta. */
export const BOTON_ACENTO = `${BOTON} bg-primary-container text-on-primary-container font-bold shadow-[0_6px_18px_-6px_rgba(120,160,0,0.7)] hover:brightness-95`

/** Acción secundaria, junto a una principal. */
export const BOTON_SECUNDARIO = `${BOTON} bg-surface-container-lowest text-on-surface ring-1 ring-outline-variant hover:bg-surface-container-low`

/** Aprobar o confirmar algo de la comunidad. */
export const BOTON_POSITIVO = `${BOTON} bg-secondary text-on-secondary shadow-sm`

/** Rechazar o descartar. */
export const BOTON_PELIGRO = `${BOTON} bg-error text-on-error shadow-sm`

/** Acción de poco peso, con aspecto de enlace. */
export const BOTON_TEXTO =
  'inline-flex min-h-12 min-w-12 cursor-pointer items-center justify-center gap-1.5 rounded-full px-3 text-label-lg text-on-surface underline decoration-2 underline-offset-4 decoration-primary-container disabled:cursor-default disabled:opacity-60'

/** Botón redondo que flota sobre el mapa. */
export const BOTON_FLOTANTE =
  'flex size-12 cursor-pointer items-center justify-center rounded-full bg-surface-container-lowest text-primary shadow-[0_4px_14px_rgba(15,29,20,0.18)] transition active:scale-90 disabled:cursor-default disabled:opacity-60'

/** Enlace dentro de un texto. */
export const ENLACE =
  'font-semibold text-on-surface underline decoration-2 underline-offset-4 decoration-primary-container'

/** Página de formulario o de texto, centrada y angosta. */
export const PAGINA = 'mx-auto flex w-full max-w-md flex-col gap-space-md px-gutter py-space-lg'

export const TITULO = 'font-display text-headline-md'

export const FORMULARIO = 'flex flex-col gap-space-md'

/** Bloque que agrupa una parte de la pantalla. */
export const TARJETA =
  'rounded-3xl bg-surface-container-lowest shadow-[0_1px_2px_rgba(15,29,20,0.06),0_8px_24px_-12px_rgba(15,29,20,0.18)]'

/** Zona de un formulario, sobre el fondo de la página. */
export const SECCION =
  'flex flex-col gap-space-sm rounded-2xl bg-surface-container-lowest p-space-md ring-1 ring-outline-variant/60'

/** Etiqueta con su control adentro. */
export const CAMPO = 'flex flex-col gap-1.5 text-label-lg text-on-surface-variant'

/** Campo de texto. Letra de 16 px: con menos, Safari iOS acerca la página. */
export const CONTROL =
  'min-h-12 w-full rounded-2xl border border-outline-variant bg-surface-container-lowest px-4 py-3 text-body-lg text-on-surface placeholder:text-on-surface-variant/70 focus:border-primary focus:outline-3 focus:outline-primary-container aria-invalid:border-error'

export const AVISO =
  'rounded-2xl bg-surface-container-low px-4 py-3 text-body-md text-on-surface-variant'

export const ERROR =
  'rounded-2xl bg-error-container px-4 py-3 text-body-md font-medium text-on-error-container'

/** Dato corto sobre una foto o en una tarjeta: categoría, distancia, vigencia. */
export const PASTILLA = 'inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-label-md shadow-sm'

/** Etiqueta pequeña en mayúsculas sobre un título: "PASO 1 DE 3", "CATEGORÍA". */
export const SOBRETITULO = 'text-label-sm uppercase tracking-[0.08em] text-on-surface-variant'

/** Precio o rebaja destacada. */
export const PRECIO = 'font-display text-display-price text-oferta'
