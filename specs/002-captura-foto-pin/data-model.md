# Data Model: Captura de foto y ubicación

**Fecha**: 2026-11-13 | **Plan**: [plan.md](plan.md)

Esta especificación no tiene base de datos ni API. Sus "entidades" son valores en la memoria del navegador, que existen mientras dura la captura y se entregan a la publicación (003). Nada de esto se guarda en el almacenamiento del navegador.

## Foto procesada

Lo que sale del procesamiento y recibe la 003.

| Campo | Tipo | Regla |
|---|---|---|
| `archivo` | `Blob` | 500 KB o menos (FR-002). Sin directorio de GPS en sus metadatos (FR-003) |
| `tipo` | `'image/webp'` o `'image/jpeg'` | Igual a `archivo.type`. Ningún otro valor es posible (research D3) |
| `ancho`, `alto` | enteros, en píxeles | El mayor de los dos es 1280 o menos; se conserva la proporción del original |

Invariantes, que el procesamiento comprueba antes de entregar:

- `archivo.size <= 500 * 1024`.
- `tieneGpsExif(bytes de archivo) === false`.
- Si alguna no se cumple, no hay foto procesada: se informa el error y se pide otra foto.

## Ubicación confirmada

| Campo | Tipo | Regla |
|---|---|---|
| `lat` | número | Latitud del pin confirmado |
| `lon` | número | Longitud del pin confirmado |

Es el tipo `Coordenadas` que ya existe en `apps/web/src/lib/config.ts`. Corresponde al local, no a la persona (FR-010, FR-011). El radio de precisión no forma parte: solo se muestra.

Que el pin esté dentro del área de servicio no se valida aquí; lo hace la publicación (003, RF-3 EX-2).

## Resultado de la captura

| Campo | Tipo |
|---|---|
| `foto` | Foto procesada |
| `ubicacion` | Ubicación confirmada |

Es lo que entrega `onListo`. Ver [contracts/captura.md](contracts/captura.md).

## Estado del paso de foto

| Estado | Qué ve la persona | Sale con |
|---|---|---|
| `sin_foto` | Aviso de no fotografiar rostros ni patentes (FR-005); botones "Tomar foto" y "Elegir de la galería" | Elegir un archivo → `procesando` |
| `procesando` | Indicador de avance | Éxito → `vista_previa`. Falla → `error` |
| `vista_previa` | La foto procesada; "Usar esta foto" y "Repetir" (FR-004) | Usar → paso de ubicación. Repetir → `sin_foto` |
| `error` | Mensaje y los mismos dos botones (FR-006) | Elegir un archivo → `procesando` |

Errores posibles: archivo ilegible o de un formato que el teléfono no decodifica (RF-1 EX-1); no se logró bajar de 500 KB; el resultado conserva GPS.

## Estado del paso de ubicación

| Estado | Mapa | ¿Se puede confirmar? | Sale con |
|---|---|---|---|
| `detectando` | Centrado en la Plaza de la Independencia, sin pin | No | Posición → `precisa` o `imprecisa`. Permiso denegado → `manual` (motivo `denegado`). Sin señal o 5 s sin respuesta → `manual` (motivo `sin_posicion`) |
| `precisa` (precisión de 50 m o mejor) | Pin en la posición, con el círculo de precisión | Sí | Confirmar → `onListo` |
| `imprecisa` (peor que 50 m) | Igual, más el aviso de baja precisión | Sí; el botón dice que el pin está bien donde quedó (FR-008) | Confirmar → `onListo`. Mover el pin → `ajustada` |
| `manual` | Centrado en la plaza, sin pin; con motivo `sin_posicion` se ofrece reintentar (FR-009) | No, hasta poner el pin | Tocar el mapa → `ajustada`. Reintentar → `detectando` |
| `ajustada` | Pin donde lo dejó la persona; sin círculo de precisión | Sí | Confirmar → `onListo`. "Volver a detectar" → `detectando` |

Desde `precisa` e `imprecisa`, arrastrar el pin o tocar el mapa lleva a `ajustada`. Si el componente recibe una ubicación inicial, parte en `ajustada` y no pide la posición.

La posición del dispositivo y su precisión existen solo dentro de este estado y se descartan al salir del paso.
