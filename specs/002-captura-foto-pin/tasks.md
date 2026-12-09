---
description: "Lista de tareas de la especificación 002 · Captura de foto y ubicación"
---

# Tasks: Captura de foto y ubicación

> **Cierre al 07-12-2026**: las tareas sin marcar no se completaron antes de la entrega del 10-12-2026. No se marcan como hechas sin evidencia (constitución V). El detalle de lo que queda está en el [README de specs](../README.md).

**Input**: Design documents from `/specs/002-captura-foto-pin/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: se incluyen para los módulos puros. La constitución exige pruebas en verde en CI antes de integrar y apunta a 75 % de cobertura en la lógica y los cálculos (RNF-M-1). Los componentes y el canvas se validan a mano con `quickstart.md` (research.md D4 y D8).

**Organization**: las tareas se agrupan por historia de usuario. La Fase 2 es el contrato que la especificación 003 necesita de esta; se integra a `main` en un primer pull request, el sábado 14-11.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: se puede hacer en paralelo (archivos distintos, sin depender de una tarea incompleta)
- **[Story]**: historia de usuario de spec.md a la que pertenece (US1, US2, US3)

## Path Conventions

Todo va en `apps/web/src/captura/`, salvo una línea en `apps/web/src/App.tsx`. Las pruebas van al lado del archivo que prueban. Comandos en `AGENTS.md`. No se agregan dependencias, no se edita `apps/web/src/index.css` ni `apps/web/src/components/Mapa.tsx`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: acordar el contrato y dejar la carpeta lista.

- [ ] T001 Confirmar con A. Bustos el contrato de `specs/002-captura-foto-pin/contracts/captura.md` (tipos, props de `CapturaOferta` y que el estado posterior a `onListo` lo guarda la 003); aplicar los cambios que pida y quitar del archivo la marca "Por confirmar". Si pide un cambio de fondo, ajustar T003 a T005 antes de seguir
- [X] T002 [P] Crear la carpeta `apps/web/src/captura/` con `captura.css` vacío salvo las clases base del contenedor: el componente ocupa el alto de su contenedor y los controles miden al menos 48 × 48 px (RNF-U-3)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: el contrato 002 → 003 en código, con un componente que ya entrega un resultado válido aunque las pantallas no estén terminadas.

**⚠️ CRITICAL**: la 003 compila contra esto. Integrarlo a `main` apenas termine, antes de empezar las historias.

- [X] T003 Crear `apps/web/src/captura/tipos.ts` con `FotoProcesada` (`archivo: Blob`; `tipo: 'image/webp' | 'image/jpeg'`; `ancho` y `alto` en píxeles), `ResultadoCaptura` (`foto`, `ubicacion: Coordenadas` importado de `apps/web/src/lib/config.ts`) y `CapturaOfertaProps` (`onListo`, `inicial?: Partial<ResultadoCaptura>`, `pasoInicial?: 'foto' | 'ubicacion'`, `onCancelar?`), tal como están en `contracts/captura.md`
- [X] T004 Crear `apps/web/src/captura/CapturaOferta.tsx`: guarda en su estado la foto y el paso actual; muestra `PasoFoto` y después `PasoUbicacion`; parte en `pasoInicial` (por defecto `'foto'`) y con los valores de `inicial`; llama a `onListo` una sola vez, con foto y ubicación completas, al confirmar la ubicación; si recibe `onCancelar`, el primer paso muestra cómo salir. En esta tarea `PasoFoto` y `PasoUbicacion` son versiones mínimas en `apps/web/src/captura/PasoFoto.tsx` y `apps/web/src/captura/PasoUbicacion.tsx`: la primera entrega una imagen fija generada en un canvas (nunca un archivo de la persona, que podría traer GPS; constitución III) y la segunda entrega `CENTRO_PREDEFINIDO`. Fuera de desarrollo (`import.meta.env.DEV` falso) las versiones mínimas muestran "En construcción" y no llaman a `onListo`. Ambas se reemplazan en las fases 3 y 4
- [X] T005 Crear `apps/web/src/captura/index.ts` que exporte solo `CapturaOferta` y los tipos de `tipos.ts`
- [X] T006 Crear `apps/web/src/captura/PaginaPrueba.tsx`: monta `CapturaOferta` en un contenedor con alto definido y, al recibir `onListo`, muestra el tipo, el peso en KB, el ancho y el alto, el tiempo de procesamiento, las coordenadas y un enlace para descargar la foto resultante; agregar en `apps/web/src/App.tsx` **una línea** con la ruta `/captura`, montada solo si `import.meta.env.DEV`. Avisar al equipo antes de integrarla: no es una ruta reservada (plan de desarrollo §4)

**Checkpoint**: abrir el pull request hacia `main` con las fases 1 y 2. `npm run lint`, `npm run typecheck`, `npm test` y `npm run build` en verde.

---

## Phase 3: User Story 1 - Tomar la foto de la rebaja (Priority: P1) 🎯 MVP

**Goal**: quien publica toma una foto y ve una vista previa de la foto ya reducida, comprimida y sin metadatos.

**Independent Test**: en `/captura`, cargar una foto de 4,5 MB con GPS y comprobar que el resultado pesa 500 KB o menos, su lado mayor mide 1280 px o menos y no tiene etiquetas de GPS (quickstart.md, validaciones 1, 2, 4 y 5).

### Tests for User Story 1

- [X] T007 [P] [US1] Escribir `apps/web/src/captura/dimensiones.test.ts`: 4000 × 3000 → 1280 × 960; 3000 × 4000 → 960 × 1280; 1280 × 720 queda igual; 800 × 600 queda igual (no se agranda); 5000 × 100 → 1280 × 26 (redondeo, mínimo 1 px); el resultado son enteros y conserva la proporción
- [X] T008 [P] [US1] Escribir `apps/web/src/captura/exif.test.ts` con bytes armados en la propia prueba: JPEG con APP1 EXIF y directorio de GPS (etiqueta `0x8825`) → `true`, en orden de bytes `II` y `MM`; JPEG con EXIF sin GPS → `false`; JPEG sin APP1 → `false`; WebP con bloque `EXIF` que trae GPS → `true`; WebP sin bloque `EXIF` → `false`; archivo truncado o que no es JPEG ni WebP → `false` sin lanzar error (TC-01, RNF-S-4)
- [X] T009 [P] [US1] Escribir `apps/web/src/captura/comprimir.test.ts` con un codificador falso inyectado: si el primer intento pesa 500 KB o menos, se usa y no hay más intentos; si pesa más, baja la calidad de 0,8 en pasos de 0,1 hasta 0,5; si en 0,5 sigue sobre el límite, reduce el lado mayor en 15 % y vuelve a 0,8; si se agotan los intentos, falla con el error "no se logró bajar de 500 KB" y nunca devuelve un resultado sobre el límite; un resultado de exactamente `500 * 1024` bytes se acepta

### Implementation for User Story 1

- [X] T010 [P] [US1] Implementar `apps/web/src/captura/dimensiones.ts`: `dimensionesDestino(ancho, alto, ladoMayor = 1280)` devuelve el tamaño con "el lado mayor en 1280 px como máximo", conservando la proporción y sin agrandar (research.md D2)
- [X] T011 [P] [US1] Implementar `apps/web/src/captura/exif.ts`: `tieneGpsExif(bytes: Uint8Array): boolean`, que recorre los segmentos de un JPEG hasta el APP1 `Exif` o los bloques RIFF de un WebP hasta `EXIF`, lee el encabezado TIFF y busca la etiqueta `0x8825` en el primer directorio. Sin dependencias; ante datos inválidos devuelve `false` (research.md D4)
- [X] T012 [P] [US1] Implementar `apps/web/src/captura/comprimir.ts`: `comprimir(codificar, ancho, alto)`, donde `codificar(ancho, alto, calidad)` devuelve un `Blob`; aplica el ciclo de research.md D2 con las constantes exportadas `PESO_MAXIMO = 500 * 1024`, calidad inicial 0,8, paso 0,1, piso 0,5 y reducción de 15 %, y un tope de intentos. Las constantes llevan un comentario: valores de partida, por confirmar con la medición (T025)
- [X] T013 [US1] Implementar `apps/web/src/captura/procesarFoto.ts`: `procesarFoto(archivo: File): Promise<FotoProcesada>`. Decodifica con `createImageBitmap` y, si no existe o falla, con un `<img>`; dibuja en un `<canvas>` del tamaño de `dimensionesDestino`; pide `image/webp` a `toBlob` y, si el tipo del resultado no es `image/webp`, usa `image/jpeg` (research.md D3); comprime con `comprimir`; pasa el resultado por `tieneGpsExif` y, si da `true`, falla. Errores con tipo propio: `ilegible`, `demasiado_pesada`, `conserva_gps`. Libera el `ImageBitmap` y las direcciones de objeto que cree. No escribe nada en la consola
- [X] T014 [US1] Implementar `apps/web/src/captura/PasoFoto.tsx` con los estados de data-model.md (`sin_foto`, `procesando`, `vista_previa`, `error`): aviso "No fotografíes rostros ni patentes" visible al abrir (FR-005); botón "Tomar foto" con `<input type="file" accept="image/*" capture="environment">` (research.md D1); indicador "Procesando…"; vista previa con "Usar esta foto" y "Repetir" (FR-004); con `inicial.foto` abre en la vista previa. Quita la versión mínima de T004. Estilos en `apps/web/src/captura/captura.css`; textos en español de Chile
- [X] T015 [US1] Medir el tiempo de `procesarFoto` con `performance.now()` en `apps/web/src/captura/PaginaPrueba.tsx` y mostrarlo junto al resultado (SC-003). El tiempo solo se muestra: no se envía ni se guarda

**Checkpoint**: la historia 1 funciona sola en `/captura`. Pull request hacia `main`.

---

## Phase 4: User Story 2 - Fijar la ubicación del local (Priority: P1)

**Goal**: quien publica ve el pin en su posición con el radio de precisión, lo ajusta si hace falta y confirma.

**Independent Test**: en `/captura`, con ubicación simulada concedida, denegada, sin respuesta y de baja precisión, comprobar dónde queda el pin y qué se pide (quickstart.md, validaciones 6 a 11).

### Tests for User Story 2

- [X] T016 [P] [US2] Escribir `apps/web/src/captura/estadoUbicacion.test.ts` con las transiciones de data-model.md: parte en `detectando` sin pin y sin poder confirmar; posición con precisión de 50 m → `precisa`; de 50,1 m → `imprecisa`, y se puede confirmar sin mover; permiso denegado → `manual` con motivo `denegado`, sin opción de reintentar; sin señal o plazo vencido → `manual` con motivo `sin_posicion`, con opción de reintentar; en `manual` no se puede confirmar hasta poner el pin; mover el pin desde cualquier estado → `ajustada` con las coordenadas del pin y sin precisión; reintentar → `detectando`; con ubicación inicial parte en `ajustada`; las coordenadas confirmadas son siempre las del pin

### Implementation for User Story 2

- [X] T017 [P] [US2] Implementar `apps/web/src/captura/estadoUbicacion.ts`: tipo de estado, acciones y función reductora pura según data-model.md, con la constante `PRECISION_MINIMA_M = 50` (FR-008) y un selector `puedeConfirmar(estado)`
- [X] T018 [P] [US2] Implementar `apps/web/src/captura/geolocalizar.ts`: `pedirPosicion(): Promise<{ lat, lon, precisionM }>` sobre `navigator.geolocation.getCurrentPosition` con `enableHighAccuracy: true`, `timeout: 5000` y `maximumAge: 0` (FR-007); rechaza con `denegado` o `sin_posicion` según el código de error, y con `sin_posicion` si el navegador no tiene geolocalización. No guarda ni registra la posición (FR-011)
- [X] T019 [US2] Implementar `apps/web/src/captura/PasoUbicacion.tsx` con `react-leaflet`: mapa centrado en `CENTRO_PREDEFINIDO` mientras no hay posición; al abrir sin ubicación inicial llama a `pedirPosicion` (research.md D5); pin arrastrable con un `divIcon` propio (sin las imágenes por defecto de Leaflet); círculo con el radio de precisión, que solo se muestra; tocar el mapa mueve el pin; botón "Volver a detectar"; el botón de confirmar entrega las coordenadas del pin y está deshabilitado cuando `puedeConfirmar` es falso. Quita la versión mínima de T004
- [X] T020 [US2] Agregar a `apps/web/src/captura/PasoUbicacion.tsx` los avisos por estado: en `imprecisa`, aviso de baja precisión y el botón pasa a "El pin está bien, confirmar" (FR-008); en `manual` por `denegado`, "Toca el mapa para marcar el local"; en `manual` por `sin_posicion`, lo mismo más "Reintentar" (FR-009); en `detectando`, "Buscando tu ubicación…". Estilos en `apps/web/src/captura/captura.css`
- [X] T021 [US2] Verificar en el mapa las coordenadas de `CENTRO_PREDEFINIDO` en `apps/web/src/lib/config.ts` (su comentario lo pide al implementar RF-2). Si hay que corregirlas, avisar a C. Figueroa antes: la 005 usa la misma constante; el cambio va en un pull request aparte

**Checkpoint**: foto y ubicación funcionan de punta a punta en `/captura` y `onListo` entrega un `ResultadoCaptura` real. Pull request hacia `main`; avisar a A. Bustos.

---

## Phase 5: User Story 3 - Elegir una foto de la galería (Priority: P2)

**Goal**: la persona elige una foto de su galería y recibe el mismo tratamiento; un archivo ilegible no bloquea la publicación.

**Independent Test**: elegir una imagen de la galería y un archivo que no es imagen, y comprobar el resultado y el mensaje (quickstart.md, validaciones 3 y 13).

- [X] T022 [US3] Agregar a `apps/web/src/captura/PasoFoto.tsx` el botón "Elegir de la galería", con el mismo control de archivo sin `capture`, siempre visible junto a "Tomar foto" (FR-001, FR-006; R-7); usa el mismo `procesarFoto`
- [X] T023 [US3] Mostrar en `apps/web/src/captura/PasoFoto.tsx` un mensaje por cada error de `procesarFoto` y volver a ofrecer los dos botones: `ilegible` → "No pudimos leer esa foto. Prueba con otra" (RF-1 EX-1); `demasiado_pesada` y `conserva_gps` → un mensaje que pida otra foto, sin detalles técnicos. Permitir elegir de nuevo el mismo archivo (limpiar el valor del control)

**Checkpoint**: las tres historias funcionan. Es el primer recorte del plan de desarrollo (§10) si el tiempo no alcanza.

---

## Phase 6: Polish & Cross-Cutting Concerns

- [ ] T024 [P] Ejecutar las validaciones 1 a 11 de `specs/002-captura-foto-pin/quickstart.md` en el computador y corregir lo que falle. Revisar en la pestaña de red y en el almacenamiento del sitio que la posición del dispositivo no sale ni se guarda (FR-011; constitución II)
- [ ] T025 Ejecutar las validaciones 12 a 18 en un Android y un iPhone reales (research.md D7) y anotar en `specs/002-captura-foto-pin/research.md`, D7, el modelo, el navegador, la fecha, el formato, el peso y el tiempo de cada medición. Ajustar las constantes de `apps/web/src/captura/comprimir.ts` si el cartel no se lee o el peso no cumple. No escribir ninguna cifra que no se haya medido
- [ ] T026 [P] Revisar la cobertura de `dimensiones.ts`, `comprimir.ts`, `exif.ts` y `estadoUbicacion.ts` y completar los casos que falten para llegar a 75 % (RNF-M-1)
- [X] T027 [P] Enviar a D. Soto, para el PRD §13.3, las decisiones de research.md que precisan el PRD: formato por capacidad del navegador (D3), detección automática al abrir el paso (D5) y el alcance de la prueba automática de TC-01 (D4)
- [ ] T028 Cuando la 003 monte `CapturaOferta` en `/publicar`, quitar la ruta `/captura` de `apps/web/src/App.tsx` y borrar `apps/web/src/captura/PaginaPrueba.tsx`, o acordar con el equipo dejarla para las mediciones

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Fase 1)**: sin dependencias. T001 depende de A. Bustos; si no responde el viernes, se sigue con la propuesta y se avisa.
- **Foundational (Fase 2)**: depende de la Fase 1. Bloquea las tres historias y destraba a la 003.
- **US1 y US2 (Fases 3 y 4)**: dependen de la Fase 2 y son independientes entre sí.
- **US3 (Fase 5)**: depende de US1, porque amplía `PasoFoto.tsx` y usa `procesarFoto`.
- **Polish (Fase 6)**: T025 necesita un iPhone con acceso por HTTPS (despliegue de la 006 o un túnel); T028 depende de la 003.

### Within Each User Story

- Las pruebas se escriben primero y deben fallar antes de implementar.
- Módulos puros antes que los del navegador, y estos antes que el componente.
- T014, T022 y T023 tocan `PasoFoto.tsx`; T019 y T020 tocan `PasoUbicacion.tsx`; T006 y T015 tocan `PaginaPrueba.tsx`: van en secuencia.

### Parallel Opportunities

- En la Fase 3, T007 a T009 en paralelo, y después T010 a T012 en paralelo.
- En la Fase 4, T016, T017 y T018 en paralelo.
- Con dos personas: una toma la foto (Fases 3 y 5) y otra la ubicación (Fase 4); solo comparten `captura.css`.

---

## Parallel Example: User Story 1

```text
# Al mismo tiempo, en archivos distintos:
T007  dimensiones.test.ts
T008  exif.test.ts
T009  comprimir.test.ts

# Después, también en paralelo:
T010  dimensiones.ts     (hace pasar T007)
T011  exif.ts            (hace pasar T008)
T012  comprimir.ts       (hace pasar T009)

# En secuencia:
T013  procesarFoto.ts    (usa T010, T011 y T012)
T014  PasoFoto.tsx       (usa T013)
T015  Tiempo en PaginaPrueba.tsx
```

---

## Implementation Strategy

### Primero el contrato (Fases 1 y 2) — sábado 14-11

1. Completar las fases 1 y 2.
2. Pull request pequeño hacia `main`. Desde ahí, la 003 importa `CapturaOferta` y deja de usar la foto fija.

### MVP (US1 y US2) — domingo 15-11

3. Fase 3 y pull request. Fase 4 y pull request. Las dos historias son P1: sin foto o sin pin no hay oferta (RB-3, RB-4).

### Entrega incremental

4. US3: galería y mensajes de error.
5. Fase 6. La medición en teléfonos (T025) es lo que respalda SC-001 a SC-004 en E3.

### Si el tiempo no alcanza

Se recorta en este orden (plan de desarrollo §10): T022 y T023 (galería); después T020 se reduce a un solo aviso genérico. No se recortan T011, T013 ni la verificación de GPS: la constitución (III) no lo permite.

---

## Notes

- **Estado al 13-11-2026**: T002 a T023 y T027 hechas. T004 se implementó directo con los pasos definitivos, sin la versión mínima intermedia. En T021 las coordenadas de `CENTRO_PREDEFINIDO` se comprobaron sobre el mapa de OpenStreetMap: el pin cae en la Plaza de la Independencia y no hubo que cambiarlas. Quedan abiertas T001 (falta la respuesta de A. Bustos), T024 y T025 (validación manual y en teléfonos; lo ya comprobado está en research.md D7), T026 (medir la cobertura pide `@vitest/coverage-v8`, una dependencia nueva que va en un pull request aparte) y T028 (depende de la 003).
- Cada tarea cita el requisito o la decisión que la origina; ante una diferencia con el PRD, manda el PRD.
- Ninguna tarea agrega dependencias. Si alguna resulta necesaria, va en un pull request aparte (plan de desarrollo §4).
- No se hace commit ni push sin que se pida.
