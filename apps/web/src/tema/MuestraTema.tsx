// Página de muestra del tema de Tailwind (ADR-008, propuesta). Solo existe en
// desarrollo (ver App.tsx). Sirve para comprobar que las utilidades y los
// tokens de `tema.css` se generan; se quita cuando la primera pantalla quede
// migrada. Los textos son de ejemplo, no datos reales.

const COLORES = [
  ['primary', 'bg-primary text-on-primary'],
  ['primary-container', 'bg-primary-container text-on-primary-container'],
  ['primary-fixed', 'bg-primary-fixed text-on-primary-fixed'],
  ['secondary', 'bg-secondary text-on-secondary'],
  ['secondary-container', 'bg-secondary-container text-on-secondary-container'],
  ['tertiary-container', 'bg-tertiary-container text-on-tertiary-container'],
  ['tertiary-fixed', 'bg-tertiary-fixed text-on-tertiary-fixed'],
  ['error-container', 'bg-error-container text-on-error-container'],
  ['surface-container', 'bg-surface-container text-on-surface'],
  ['inverse-surface', 'bg-inverse-surface text-inverse-on-surface'],
] as const

const TEXTOS = [
  ['headline-lg-mobile', 'text-headline-lg-mobile'],
  ['headline-md', 'text-headline-md'],
  ['headline-sm', 'text-headline-sm'],
  ['title-md', 'text-title-md'],
  ['body-lg', 'text-body-lg'],
  ['body-md', 'text-body-md'],
  ['body-sm', 'text-body-sm'],
  ['label-lg', 'text-label-lg'],
  ['label-md', 'text-label-md'],
  ['label-sm', 'text-label-sm'],
] as const

export default function MuestraTema() {
  return (
    <div className="mx-auto flex max-w-md flex-col gap-space-lg bg-surface p-gutter text-on-surface">
      <h2 className="m-0 text-headline-md">Tema de Tailwind</h2>

      <section className="flex flex-col gap-space-sm">
        <h3 className="m-0 text-title-md">Colores</h3>
        <div className="grid grid-cols-2 gap-space-sm">
          {COLORES.map(([nombre, clases]) => (
            <div key={nombre} className={`rounded-xl p-3 text-label-md ${clases}`}>
              {nombre}
            </div>
          ))}
        </div>
      </section>

      <section className="flex flex-col gap-space-xs">
        <h3 className="m-0 text-title-md">Tipografía</h3>
        {TEXTOS.map(([nombre, clase]) => (
          <p key={nombre} className={`m-0 ${clase}`}>
            {nombre}
          </p>
        ))}
      </section>

      <section className="flex flex-col gap-space-sm">
        <h3 className="m-0 text-title-md">Tarjeta de ejemplo</h3>
        <article className="flex flex-col gap-space-sm rounded-2xl bg-surface-container-lowest p-space-md shadow-sm">
          <div className="flex items-center justify-between gap-space-sm">
            <span className="rounded-full bg-secondary-fixed px-2 py-0.5 text-label-sm text-on-secondary-fixed">
              250 m
            </span>
            <span className="rounded-full bg-tertiary-fixed px-2 py-0.5 text-label-sm text-on-tertiary-fixed">
              Quedan 3 h
            </span>
          </div>
          <p className="m-0 text-headline-sm">Oferta de ejemplo</p>
          <p className="m-0 text-display-price text-primary">$1.990</p>
          <button
            type="button"
            className="h-12 cursor-pointer rounded-xl border-0 bg-primary px-4 text-title-md text-on-primary"
          >
            Botón principal
          </button>
        </article>
      </section>
    </div>
  )
}
