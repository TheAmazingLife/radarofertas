# Implementation Plan: Captura de foto y ubicación

**Branch**: `002-captura-foto-pin` | **Date**: 2026-11-13 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/002-captura-foto-pin/spec.md`

## Summary

Quien publica toma o elige una foto, que se reduce, se comprime y queda sin metadatos en su teléfono (RF-1), y fija la ubicación del local con el GPS y un pin ajustable (RF-2). El resultado se entrega a la publicación (003).

Enfoque: todo ocurre en el navegador, con sus API estándar y sin dependencias nuevas. La foto se obtiene con los controles de archivo del sistema (cámara o galería), se recodifica desde un canvas a 1280 px de lado mayor y 500 KB o menos, en WebP si el navegador lo genera y en JPEG si no, y se comprueba que no conserve GPS antes de entregarla. La ubicación usa la geolocalización del navegador con un plazo de 5 s y un mapa de `react-leaflet` con pin arrastrable. La lógica se separa en funciones puras para probarla con Vitest tal como está. Las decisiones y sus alternativas están en [research.md](research.md).

## Technical Context

**Language/Version**: TypeScript 5 con `strict` (PWA). Esta especificación no toca la API

**Primary Dependencies**: React 18, `leaflet` y `react-leaflet`, ya instalados. No se agrega ninguna dependencia

**Storage**: ninguno. La foto y las coordenadas viven en la memoria del navegador hasta entregarlas a la 003; no se usa el almacenamiento del navegador

**Testing**: Vitest en entorno `node` para los módulos puros (tamaño, ciclo de calidad, detector de GPS en EXIF, estado de la ubicación). Los componentes y el comportamiento del canvas se validan a mano en el computador y en teléfonos reales ([quickstart.md](quickstart.md))

**Target Platform**: navegadores móviles: Chrome Android y Safari iOS en sus 2 últimas versiones mayores, Firefox Android en la última (RNF-C-1)

**Project Type**: aplicación web con API y cliente separados; aquí solo el cliente (`apps/web`)

**Performance Goals**: procesamiento de la foto en menos de 2 s (p95), el umbral de la PoC (SC-003; PRD §9.5); pin en 5 s o menos con GPS activo (SC-004). Los valores reales están **por confirmar** con la medición en teléfonos (research D7)

**Constraints**: foto de 500 KB o menos y sin EXIF de GPS antes de cualquier envío (constitución III); la posición del dispositivo no se guarda ni se envía (constitución II); controles de 48 × 48 px o más y textos en español de Chile (RNF-U-3); solo se editan archivos de `apps/web/src/captura/` y una línea de `App.tsx`

**Scale/Scope**: un componente público con dos pasos (foto y ubicación), cuatro módulos puros con sus pruebas y una página de prueba para desarrollo

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Sin dependencias ni servicios nuevos. Las teselas del mapa son las de OpenStreetMap que ya usa `main` | Cumple |
| II. Minimización de datos | La posición del dispositivo y su precisión viven solo en el estado del componente: no van al almacenamiento, a la API ni a la consola. Sale únicamente la coordenada del pin, que es la del local (FR-011) | Cumple |
| III. Fotos limpias desde el cliente | Es el objeto de esta especificación. La recodificación desde canvas descarta los metadatos y, además, el resultado se revisa con un detector de GPS antes de entregarlo. El formato se decide por capacidad del navegador, que da WebP en Android y JPEG en iPhone como pide el principio (research D3). Nada se procesa en el servidor | Cumple |
| IV. Caducidad y purga | No aplica: no se guarda nada | — |
| V. El PRD manda | Las cuatro precisiones del 13-11-2026 las decidió D. Soto y están en el PRD §13.3. No se usan cifras de la PoC fuera de las del PRD §9.5; los parámetros de calidad y los tiempos quedan "Por confirmar" hasta medirlos | Cumple |
| VI. Alcance acotado | Solo RF-1 y RF-2. Sin visor de cámara propio, sin borrador sin conexión, sin validar el área de servicio. La historia 3 (galería), primer recorte del plan de desarrollo §10, no cuesta trabajo adicional con el enfoque elegido (research D1) | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios. El contrato no expone la posición del dispositivo ni la precisión, y ningún artefacto agrega almacenamiento.

## Project Structure

### Documentation (this feature)

```text
specs/002-captura-foto-pin/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas; resultados de las mediciones
├── data-model.md        # Valores que se entregan y estados de cada paso
├── quickstart.md        # Cómo validar la funcionalidad
├── contracts/
│   └── captura.md       # Contrato con la 003: tipos y componente
└── tasks.md             # Lo genera /speckit-tasks
```

### Source Code (repository root)

```text
apps/web/src/
├── captura/                     # NUEVO: todo lo de esta especificación
│   ├── index.ts                 # Lo único que importa la 003: CapturaOferta y sus tipos
│   ├── tipos.ts                 # FotoProcesada, ResultadoCaptura, props
│   ├── CapturaOferta.tsx        # Orquesta los dos pasos y llama a onListo
│   ├── PasoFoto.tsx             # Aviso, cámara o galería, procesamiento, vista previa
│   ├── PasoUbicacion.tsx        # Mapa, pin arrastrable, círculo de precisión, avisos
│   ├── captura.css              # Estilos propios (index.css no se toca)
│   ├── dimensiones.ts           # Puro: tamaño de destino con lado mayor de 1280
│   ├── comprimir.ts             # Puro: ciclo de calidad y tamaño, con el codificador inyectado
│   ├── exif.ts                  # Puro: tieneGpsExif(bytes) para JPEG y WebP
│   ├── procesarFoto.ts          # Navegador: decodificar, canvas, toBlob, elegir formato
│   ├── estadoUbicacion.ts       # Puro: estados y transiciones del paso de ubicación
│   ├── geolocalizar.ts          # Navegador: pedir la posición con plazo de 5 s
│   ├── PaginaPrueba.tsx         # Solo en desarrollo; se quita al integrar /publicar
│   └── *.test.ts                # dimensiones, comprimir, exif, estadoUbicacion
└── App.tsx                      # + una línea: la ruta /captura, solo en desarrollo
```

**Structure Decision**: todo queda bajo `apps/web/src/captura/`, la carpeta que el plan de desarrollo (§4) asigna a la 002. Los módulos puros se separan de los que tocan el navegador porque Vitest corre sin DOM ni canvas: lo que se puede probar automáticamente queda aislado de lo que solo se puede validar en un dispositivo. No se edita `components/Mapa.tsx` (005) ni `index.css`.

**Lo que otras ramas comparten y debe llegar a `main` primero**:

- **El contrato con la 003** ([contracts/captura.md](contracts/captura.md)): `index.ts`, `tipos.ts` y un `CapturaOferta` que ya entregue un resultado válido, aunque las pantallas no estén terminadas. Va en el primer pull request, para el sábado 14. Es una propuesta **por confirmar con A. Bustos**.
- **Una línea en `App.tsx`**: la ruta `/captura`, montada solo en desarrollo. No es una de las rutas reservadas del plan de desarrollo (§4), así que se avisa al equipo antes de integrarla y se quita cuando la 003 monte el componente en `/publicar`.
- **`lib/config.ts`** solo se lee (`CENTRO_PREDEFINIDO`, `Coordenadas`). Si al verificar las coordenadas de la Plaza de la Independencia hay que corregirlas, se avisa: la 005 usa la misma constante.
- **`vite.config.ts`** no se toca, salvo que el túnel para probar en iPhone lo exija (research D7); en ese caso se avisa antes.

**Orden de entrega**:

1. Contrato y esqueleto del componente (sábado 14).
2. Historia 1, foto, con los módulos puros y sus pruebas.
3. Historia 2, ubicación.
4. Historia 3, galería y manejo de errores, que en su mayor parte sale con la historia 1.
5. Medición en teléfonos reales y ajuste de los parámetros de calidad; resultados en `research.md`.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
