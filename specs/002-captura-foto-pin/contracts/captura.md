# Contrato 002 → 003: captura de foto y ubicación

**Estado**: propuesta del 13-11-2026. **Por confirmar con A. Bustos** (plan de desarrollo §5 y §6).

Lo que la especificación 002 le entrega a la 003. Todo se importa desde `apps/web/src/captura` (su `index.ts`); lo que no esté exportado ahí es interno y puede cambiar.

## Tipos

```ts
import type { Coordenadas } from '../lib/config'

export interface FotoProcesada {
  /** La imagen lista para subir: 500 KB o menos y sin GPS en sus metadatos. */
  archivo: Blob
  /** Igual a archivo.type. Nunca otro valor. */
  tipo: 'image/webp' | 'image/jpeg'
  /** En píxeles. El mayor de los dos es 1280 o menos. */
  ancho: number
  alto: number
}

export interface ResultadoCaptura {
  foto: FotoProcesada
  /** Coordenadas del pin confirmado: la ubicación del local. */
  ubicacion: Coordenadas
}
```

## Componente

```ts
export interface CapturaOfertaProps {
  /** Se llama una vez, cuando la persona confirma la ubicación. */
  onListo: (resultado: ResultadoCaptura) => void
  /** Lo ya capturado, para volver a mostrar el componente sin perderlo. */
  inicial?: Partial<ResultadoCaptura>
  /** En qué paso abrir. Por defecto 'foto'. */
  pasoInicial?: 'foto' | 'ubicacion'
  /** Si se entrega, ambos pasos muestran "Salir" en el indicador de pasos (ADR-010). */
  onCancelar?: () => void
}

export function CapturaOferta(props: CapturaOfertaProps): JSX.Element
```

Uso esperado dentro de `/publicar`:

```tsx
<CapturaOferta onListo={(r) => guardarCaptura(r)} />
```

Para que la persona mueva un pin que la API rechazó por estar fuera del área (RF-3 EX-2), sin repetir la foto:

```tsx
<CapturaOferta inicial={captura} pasoInicial="ubicacion" onListo={guardarCaptura} />
```

## Qué garantiza la 002

- `foto.archivo` pesa 500 KB o menos y es WebP o JPEG. No contiene etiquetas EXIF de GPS: se comprueba en el navegador antes de entregar.
- `ubicacion` es la del pin que la persona confirmó, no la posición de su teléfono.
- `onListo` no se llama con datos a medias: o vienen la foto y la ubicación, o no se llama.
- Los errores de captura (archivo ilegible, GPS denegado o sin señal) se resuelven dentro del componente; la 003 no los recibe.
- El componente no llama a la API, no escribe en el almacenamiento del navegador y no registra coordenadas en la consola.
- Con `inicial.foto`, el paso de foto abre en la vista previa. Con `inicial.ubicacion`, el pin parte ahí y no se pide el GPS.

## Qué queda del lado de la 003

- **Guardar el resultado.** Después de `onListo`, la 002 no conserva nada. Para no perder la foto ni el pin al reintentar o al pasar por el inicio de sesión (003, FR-013 e historia 3), el resultado tiene que vivir en memoria por encima de la pantalla que se desmonta. Un `Blob` no se puede guardar en `localStorage`.
- **El nombre del archivo y el envío.** La 002 entrega un `Blob` con su tipo; el nombre y el formato del envío los decide la 003.
- **Validar otra vez en el servidor** el peso y el formato (003, FR-006) y el área de servicio (003, FR-008). La 002 no valida el área.
- **La ruta y la sesión.** La 002 no agrega ruta en `App.tsx` ni revisa la sesión.

## Mientras no esté integrado

La 003 usa una foto fija y las coordenadas de la Plaza de la Independencia (plan de desarrollo §5). El primer pull request de la 002 integra estos tipos y el componente, para que la 003 pueda compilar contra ellos aunque las pantallas no estén terminadas.

## Estilos

El componente trae su propio `captura.css` y ocupa el alto que le dé su contenedor. La 003 lo monta dentro de un contenedor con alto definido; el mapa lo necesita para dibujarse.
