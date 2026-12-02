# E4 · Informe final

El informe final, la defensa (E5) y el código final se entregan el **10-12-2026**.

El informe está en `informe/`, escrito en Typst con la plantilla del curso:

| Archivo | Contenido |
|---|---|
| `informe/main.typ` | Portada, ficha, índice y orden de los capítulos |
| `informe/capitulos/` | Un archivo por capítulo (`00-resumen.typ` a `08-conclusiones.typ`, `anexos.typ`). Cada persona edita el suyo |
| `informe/e4.typ` | Utilidades del informe: guías de redacción (`#guia`), tablas numeradas (`#tabla`) y marca de pendiente (`#pend`) |
| `informe/refs.yml` | Bibliografía común; se cita con `@clave` |
| `informe/pinf_template.typ`, `informe/font/` | Plantilla del curso y fuente Carlito (misma métrica que Calibri) |

Compilar:

```bash
cd docs/e4/informe
typst compile --font-path font main.typ
```

## Cómo escribir una sección

1. Lee la guía gris al inicio de la sección. Indica el criterio de la rúbrica R4, lo que exige el enunciado y de qué documentos sale el contenido.
2. Reemplaza cada `#pend()` por el contenido. Si un dato no existe, deja `#pend()`: no se inventan cifras ni resultados (enunciado §9.2).
3. Toda tabla va dentro de `#tabla([Título])[...] <tab-...>` para que quede numerada.
4. Agrega una fila en la declaración de uso de IA (Anexo I) si usaste IA generativa.

Antes de entregar: `mostrar-guias = false` en `e4.typ`, borrar el recuadro inicial de `main.typ` y verificar que no queden pendientes, figuras por reemplazar ni filas de relleno:

```bash
rg -n '#pend|#placeholder|\[\.\.\.\]' informe/main.typ informe/capitulos
```
