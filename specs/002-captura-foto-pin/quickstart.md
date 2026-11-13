# Quickstart: validar la captura de foto y ubicación

**Fecha**: 2026-11-13 | **Plan**: [plan.md](plan.md)

Cómo comprobar de punta a punta que la especificación 002 funciona. No necesita la API ni la base de datos.

## Preparación

```bash
cd apps/web
npm install
npm run dev        # http://localhost:5173
```

Abrir `http://localhost:5173/captura`. Es una página de prueba que solo existe en desarrollo: monta el componente y, al terminar, muestra el tipo, el peso, las dimensiones, el tiempo de procesamiento y las coordenadas entregadas.

Para las validaciones hacen falta dos fotos propias: una pesada (4 MB o más) tomada con la ubicación de la cámara activada, y un archivo que no sea una imagen, renombrado a `.jpg`.

## Pruebas automáticas

```bash
npm run lint
npm run typecheck
npm test
```

Resultado esperado: todo en verde. Las pruebas cubren el cálculo de tamaño, el ciclo de calidad, el detector de GPS en EXIF (TC-01) y el estado del paso de ubicación.

## Validaciones manuales en el computador

En Chrome, con las herramientas de desarrollo abiertas en modo teléfono. La ubicación se simula en el panel "Sensors".

| # | Pasos | Resultado esperado | Requisito |
|---|---|---|---|
| 1 | Elegir la foto pesada con GPS | Vista previa; la página informa 500 KB o menos, lado mayor de 1280 px o menos y tipo WebP. Descargar el resultado y revisarlo con un lector de EXIF: sin GPS | FR-002, FR-003, SC-001, SC-002 |
| 2 | Elegir una foto vertical | La vista previa se ve vertical y su alto es 1280 px o menos | FR-002 |
| 3 | Elegir el archivo que no es imagen | Aviso de que no se pudo leer y se piden los dos botones de nuevo | FR-006 |
| 4 | En la vista previa, tocar "Repetir" | Vuelve a los botones de foto | FR-004 |
| 5 | Abrir el paso de foto | Se ve el aviso de no fotografiar rostros ni patentes | FR-005 |
| 6 | Ubicación simulada, permiso concedido | El pin aparece en esa posición, con el círculo de precisión | FR-007 |
| 7 | Ubicación simulada con precisión peor que 50 m | Aparece el aviso de baja precisión; se puede confirmar sin mover el pin | FR-008 |
| 8 | Bloquear el permiso de ubicación del sitio y recargar | Mapa en la Plaza de la Independencia, sin pin; confirmar deshabilitado hasta tocar el mapa | FR-009, SC-005 |
| 9 | Ubicación "no disponible" en Sensors | Igual que el 8, más el botón para reintentar | FR-009 |
| 10 | Arrastrar el pin y confirmar | Las coordenadas que muestra la página son las del pin, no las simuladas | FR-010 |
| 11 | Completar una captura y revisar la pestaña de red y el almacenamiento del sitio | Ninguna solicitud lleva coordenadas, salvo las teselas del mapa; nada nuevo en el almacenamiento | FR-011 |

## Validaciones en teléfonos reales

Hacen falta un Android y un iPhone (RNF-C-1). Cómo llegar al servidor local desde el teléfono está en [research.md](research.md), D7.

| # | Pasos | Resultado esperado | Requisito |
|---|---|---|---|
| 12 | "Tomar foto" | Se abre la cámara trasera; al volver, vista previa | FR-001 |
| 13 | "Elegir de la galería" | Se abre el selector; al volver, vista previa | FR-001 |
| 14 | Repetir el 1 con una foto tomada con la ubicación de la cámara activada | Android: WebP. iPhone: JPEG. En ambos, 500 KB o menos y sin GPS | FR-002, FR-003 |
| 15 | Anotar el tiempo de procesamiento de al menos 10 fotos por teléfono | Menos de 2 s (p95) | SC-003 |
| 16 | En el iPhone, con las fotos más pesadas que entregue su cámara | 500 KB o menos y el cartel se lee. Si no, ajustar los parámetros de calidad | Pendiente de la PoC (E2 L7) |
| 17 | Con el GPS encendido, al aire libre | El pin aparece en 5 s o menos | SC-004 |
| 18 | Controles | Se pueden tocar sin error; miden al menos 48 × 48 px | RNF-U-3 |

Los resultados de las validaciones 14 a 17 se anotan en `research.md` (D7), con el modelo del teléfono, el navegador y la fecha. No se escribe ninguna cifra que no se haya medido.
