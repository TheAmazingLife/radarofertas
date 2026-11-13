# Research: Captura de foto y ubicación

**Fecha**: 2026-11-13 | **Plan**: [plan.md](plan.md)

Decisiones técnicas del plan y sus alternativas. Donde una decisión depende de una medición que todavía no se hace, queda escrito "Por confirmar": no se asumen cifras de la PoC más allá de las que cita el PRD §9.5, porque su código y sus resultados no están en el repositorio (P-20).

## D1. Cómo se obtiene la foto

**Decisión**: dos controles de archivo del navegador. "Tomar foto" usa `<input type="file" accept="image/*" capture="environment">`, que abre la cámara trasera del teléfono; "Elegir de la galería" usa el mismo control sin `capture`. Los dos botones están siempre a la vista.

**Razón**: la cámara la maneja el sistema del teléfono, no la PWA. No hay permiso de cámara que pedir, no hay flujo de video que mantener y funciona igual en Safari iOS y Chrome Android. La mitigación de R-7 ("selector de galería si falla la captura") queda resuelta por construcción: si la cámara no abre, el botón de galería ya está ahí (FR-006). La historia 3, que el plan de desarrollo (§10) lista como primer recorte, sale casi sin costo.

**Alternativas consideradas**:

- *`getUserMedia` con visor propio*: permite encuadrar dentro de la aplicación, pero exige permiso de cámara, manejo de errores por navegador y un contexto seguro; es justo la superficie de falla que describe R-7. Descartada para el MVP.

## D2. Cómo se procesa la foto

**Decisión**: todo en el navegador, con las API estándar y sin dependencias nuevas.

1. Decodificar el archivo con `createImageBitmap`; si el navegador no lo ofrece o falla, con un elemento `<img>`. Si ninguno puede leerlo, es el caso EX-1 (archivo corrupto o formato que el teléfono no decodifica, por ejemplo HEIC en Android).
2. Calcular el tamaño de destino: el lado mayor queda en 1280 px como máximo y se conserva la proporción (aclaración del 13-11-2026). Nunca se agranda una foto chica.
3. Dibujar en un `<canvas>` de ese tamaño y recodificar con `canvas.toBlob`.
4. Si el resultado pesa más de 500 KB, repetir con menor calidad; si se llega al piso de calidad, reducir el lado mayor y volver a intentar. El ciclo está acotado: si se agotan los intentos, se avisa y se pide otra foto. Nunca se entrega una foto por sobre el límite.

**Razón**: recodificar desde un canvas produce un archivo nuevo que solo contiene los píxeles, así que los metadatos del original (GPS incluido) no pasan al resultado. Es el mecanismo que la PoC validó según el PRD §9.5 ("0 fotos con GPS"). `toBlob` es asíncrono y no congela la pantalla mientras codifica; se muestra un indicador de "Procesando…".

**Parámetros de partida**: calidad inicial 0,8, pasos de 0,1, piso 0,5, y después reducción del lado mayor en 15 % por intento. Son valores iniciales, no medidos. **Por confirmar** con la medición en teléfonos reales (ver D7); el ajuste con fotos pesadas en iOS es el pendiente que dejó la PoC (E2 L7).

**Orientación**: los navegadores actuales aplican la orientación EXIF al decodificar, así que la foto vertical se dibuja vertical. **Por confirmar** en un Android y un iPhone reales (quickstart, validación 2).

**Alternativas consideradas**:

- *Biblioteca de compresión (por ejemplo `browser-image-compression`)*: hace lo mismo sobre canvas y agrega una dependencia, que por regla del equipo va en un pull request aparte. No aporta nada que el MVP necesite.
- *Borrar el bloque EXIF del archivo original sin recodificar*: conserva el peso original (4,5 MB en el caso de RF-1) y no cumple RNF-R-2.
- *Procesar en un Web Worker con `OffscreenCanvas`*: saca todo el trabajo del hilo principal, pero el soporte no es parejo entre navegadores móviles. Se reconsidera solo si la medición muestra que la pantalla se traba en gama baja.

## D3. Formato: WebP o JPEG

**Decisión**: se decide por capacidad del navegador, no por plataforma. Se pide WebP a `toBlob` y se mira el tipo del resultado: si es `image/webp`, se usa; si el navegador devolvió otra cosa, se recodifica en JPEG.

**Razón**: la regla del PRD ("WebP en Android o JPEG en iPhone", C-7) nace de que el navegador del iPhone no genera WebP. Detectar la capacidad da ese mismo resultado en los dos casos de la PoC y además cubre lo que la regla no nombra (Firefox en Android, un computador), sin leer el `User-Agent`. La API de la 003 solo acepta WebP o JPEG (003, FR-006), y eso se garantiza: el resultado nunca tiene otro tipo.

**Alternativas consideradas**:

- *Detectar iPhone por `User-Agent`*: frágil y no cubre los demás navegadores.

## D4. Cómo se prueba que no queda GPS (TC-01, RNF-S-4)

**Decisión**: tres capas.

1. **Función pura `tieneGpsExif(bytes)`**: lee la estructura de un JPEG (segmento APP1 con EXIF) o de un WebP (bloque `EXIF` del contenedor RIFF) y dice si hay un directorio de GPS. No necesita DOM ni canvas, así que se prueba con Vitest tal como está hoy (`environment: 'node'`), con bytes armados en la propia prueba: uno con GPS, uno con EXIF sin GPS, uno sin EXIF, uno truncado.
2. **Verificación en ejecución**: después de codificar, el procesamiento pasa el resultado por `tieneGpsExif`. Si diera positivo, la foto se descarta y se pide otra. Así SC-001 no depende solo de cómo se comporte el canvas de cada navegador.
3. **Validación manual en teléfonos reales** con una foto que sí trae GPS (quickstart, validación 1).

**Razón**: Vitest corre en Node, sin canvas, y por eso la recodificación misma no se puede ejecutar en la prueba automática. Lo que sí se puede automatizar es el detector, y al usarlo también en ejecución queda cubierto el camino real. La lógica de tamaño y de calidad se separa en funciones puras con el codificador inyectado, para probarlas igual.

**Límite que hay que decir en E3**: la prueba automática cubre el detector y la lógica; que el canvas de cada navegador efectivamente no copie metadatos se comprueba a mano en dispositivos. La automatización en navegadores reales (Playwright, que el PRD nombra en RNF-C-1) queda para después de E3.

**Alternativas consideradas**:

- *jsdom con el paquete `canvas`*: dependencia nativa que complica el CI y no representa a Safari ni a Chrome móviles.
- *Playwright ahora*: es la herramienta correcta para RNF-C-1, pero agrega dependencias y minutos de CI a cuatro días de E3.
- *Biblioteca lectora de EXIF (`exifr`)*: evitaría escribir el detector, pero es una dependencia para una función de pocas decenas de líneas.

## D5. Ubicación

**Decisión**:

- Al abrir el paso sin una ubicación previa, se pide la posición con `navigator.geolocation.getCurrentPosition`, con alta precisión y un plazo de 5 s (FR-007). Hay un botón "Volver a detectar".
- Con posición: pin en ese punto, círculo con el radio de precisión, y el pin se puede arrastrar; tocar el mapa también lo mueve.
- Con precisión peor que 50 m: aviso, y el botón de confirmar pasa a decir que el pin está bien donde quedó (FR-008, aclaración del 13-11-2026).
- Con permiso denegado, sin señal o vencido el plazo: mapa centrado en la Plaza de la Independencia, sin pin, y confirmar deshabilitado hasta que la persona lo ponga tocando el mapa (FR-009). En los dos últimos casos se ofrece reintentar.
- La lógica (qué se muestra y si se puede confirmar en cada caso) va en una función de estado pura, probada con Vitest. El mapa usa `react-leaflet`, ya instalado, en un componente propio dentro de `captura/`; no se toca `components/Mapa.tsx`, que es de la 005.

**Detección automática al abrir**: la spec dice que la persona "pide detectar su ubicación". Se toma la entrada al paso de ubicación como ese pedido, para ahorrar un toque: la publicación completa tiene una meta de 30 s de mediana (RNF-U-2). El aviso de permiso del navegador aparece en una pantalla titulada con la ubicación del local, así que queda en contexto.

**Privacidad (constitución II, FR-011)**: la posición del dispositivo vive solo en el estado del componente. No se guarda en el almacenamiento del navegador, no se envía a la API y no se escribe en la consola. Hacia afuera sale únicamente la coordenada del pin confirmado, que es la del local.

**Observación para la política de privacidad**: el mapa pide sus teselas a los servidores de OpenStreetMap, que ven qué zona se está mirando. Ya ocurre con el mapa base de `main` y no lo introduce esta especificación; se deja anotado para quien redacte la política (PRD §14.3, por asignar).

**Centro predefinido**: se usa `CENTRO_PREDEFINIDO` de `lib/config.ts`, cuyo comentario pide verificar las coordenadas al implementar RF-2. Queda como tarea.

**Alternativas consideradas**:

- *Botón "Detectar mi ubicación" obligatorio antes de pedir el permiso*: un toque más en cada publicación.
- *`watchPosition` para ir afinando el pin*: mueve el pin mientras la persona intenta arrastrarlo. Descartada.

## D6. Contrato con la 003 y dónde vive el estado

**Decisión**: la 002 exporta un componente, `CapturaOferta`, que al terminar llama a `onListo` con la foto procesada y la coordenada del pin. El estado después de eso es de la 003, dueña de la ruta `/publicar`. El componente acepta valores iniciales y un paso inicial, para que la 003 pueda volver a mostrarlo sin perder nada (por ejemplo, para mover un pin rechazado por estar fuera del área, 003 historia 2). El detalle está en [contracts/captura.md](contracts/captura.md).

**Razón**: la 003 exige no perder la foto ni el pin al reintentar ni al iniciar sesión (003, FR-013 e historia 3). Eso solo lo puede garantizar quien controla la ruta y el envío. La 002 no guarda nada en el almacenamiento del navegador.

**Estado**: propuesta. **Por confirmar con A. Bustos**; el plan de desarrollo (§6) pide cerrarlo el viernes 13.

## D7. Pruebas en teléfonos reales

**Decisión**:

- Mientras la 003 no monte el componente, se agrega una página de prueba, `/captura`, disponible solo en desarrollo (`import.meta.env.DEV`). Muestra el resultado: tipo, peso, dimensiones, tiempo de procesamiento y coordenadas. No se publica en producción y se quita cuando la 003 integre `/publicar`.
- **Android**: reenvío de puertos por USB desde Chrome (`chrome://inspect`). El teléfono abre `localhost:5173`, que cuenta como contexto seguro, sin cambiar ninguna configuración.
- **iPhone**: hace falta HTTPS, porque la geolocalización no funciona por HTTP desde otro dispositivo. Opciones, en orden: la dirección de vista previa del despliegue (006) cuando exista, o un túnel HTTPS gratuito hacia el servidor local. **Por confirmar** cuál se usa; si el túnel exige una línea en `vite.config.ts`, se avisa al equipo antes.

**Qué se mide**: tiempo de procesamiento (SC-003), peso (SC-002) y ausencia de GPS (SC-001) con fotos reales, y el ajuste de calidad en iPhone con fotos pesadas. Los resultados se anotan en este archivo, con modelo de teléfono, navegador y fecha. Hasta entonces: **Por confirmar**.

**Comprobación del 13-11-2026 en un computador** (no reemplaza la medición en teléfonos): `procesarFoto` se ejecutó en Microsoft Edge 157 de escritorio, sin ventana, sobre Windows 11, con imágenes sintéticas generadas en un canvas a las que se les insertó un bloque EXIF con la etiqueta de GPS.

| Entrada | Salida | Peso | GPS en la salida | Tiempo |
|---|---|---|---|---|
| JPEG 4000 × 3000, degradado con texto, con GPS | WebP 1280 × 960 | 14.558 bytes | No | 155 ms |
| JPEG 3000 × 4000, degradado con texto, con GPS | WebP 960 × 1280 | 16.920 bytes | No | 119 ms |
| JPEG 4000 × 3000 de ruido aleatorio (12,2 MB), con GPS | WebP 1280 × 960 | 473.648 bytes | No | 672 ms |
| JPEG 800 × 600, con GPS | WebP 800 × 600 | 8.288 bytes | No | 28 ms |
| Texto con extensión de imagen | Error `ilegible` | — | — | — |

Una ejecución por caso. El caso de ruido es el peor para un compresor y obliga a recorrer el ciclo de calidad. Son imágenes sintéticas en un computador: no dicen nada del tiempo en un teléfono ni de si un cartel real se lee, y no cubren Safari ni JPEG. SC-001 a SC-004 siguen **por confirmar** con las validaciones 12 a 18 del quickstart.

## D8. Pruebas de componentes

**Decisión**: las pruebas automáticas cubren los módulos puros (tamaño, ciclo de calidad, detector de EXIF, estado de la ubicación). Los componentes se validan a mano con el quickstart.

**Razón**: probar componentes pide un DOM de pruebas (jsdom y Testing Library), que son dependencias nuevas. La meta de cobertura de la constitución (75 %) apunta a la lógica y a los cálculos, que quedan en los módulos puros.
