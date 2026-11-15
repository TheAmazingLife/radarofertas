# Quickstart: validar la publicación de una oferta

**Fecha**: 2026-11-15 | **Plan**: [plan.md](plan.md)

Cómo comprobar de punta a punta que la especificación 003 funciona en local, sin cuentas en la nube (RNF-P-1). El contrato está en [contracts/publicar.openapi.yaml](contracts/publicar.openapi.yaml) y las reglas en [data-model.md](data-model.md).

## Preparación

Base de datos con las migraciones `0001` a `0003` (`docker compose up --build`, o un contenedor de PostGIS con las migraciones aplicadas con `psql`, igual que el CI). Luego:

```bash
cd apps/api
cp .env.example .env            # y completar JWT_SECRET; FOTOS_BACKEND=local por defecto
python -m uvicorn app.main:app --reload

cd apps/web
cp .env.example .env.local
npm run dev                     # http://localhost:5173
```

## Pruebas automáticas

```bash
cd apps/api && python -m flake8 && CI=1 python -m pytest -rs --cov=app
cd apps/web && npm run lint && npm run typecheck && npm test && npm run build
```

Con `CI=1`, una base que no responde hace fallar las pruebas en vez de omitirlas: no debe quedar ninguna "skipped".

## Validaciones manuales

En Chrome con las herramientas de desarrollo en modo teléfono. La ubicación se simula en el panel "Sensors".

| # | Pasos | Resultado esperado | Requisito |
|---|---|---|---|
| 1 | Sin sesión, abrir `/publicar` | Lleva a `/ingresar`; al ingresar, vuelve a `/publicar` | FR-001 |
| 2 | Capturar foto y pin en Concepción, elegir categoría, escribir "Protector solar 2x1" y publicar | "Tu oferta está en revisión" | FR-002, FR-004 |
| 3 | Revisar con `psql`: `select estado, expires_at - created_at from oferta;` y `select tipo from evento_emisor;` | `pendiente`, `1 day` (24 h exactas), `publicacion` | FR-003, FR-010, FR-011 |
| 4 | Abrir `http://localhost:8000/ofertas/fotos/<imagen_key>` | Se ve la foto | FR-005 |
| 5 | Abrir el mapa en otra ventana | La oferta no aparece | FR-003, RB-9 |
| 6 | Publicar con la descripción vacía o sin categoría | Mensaje en el campo; no sale ninguna solicitud | FR-002, historia 2 |
| 7 | Escribir 141 caracteres | El contador lo marca y no deja publicar | FR-002 |
| 8 | Mover el pin fuera del rectángulo (por ejemplo, Chillán) y publicar | Mensaje de fuera del área; "Mover el pin" conserva la foto | FR-008 |
| 9 | Con la API detenida, publicar | Aviso de conexión; al levantar la API, "Publicar" de nuevo funciona sin repetir la foto, y queda una sola oferta | FR-013 |
| 10 | En otra pestaña cerrar sesión; volver y publicar | Lleva a `/ingresar`; al volver, la foto, el pin y el texto siguen ahí | Historia 3 |
| 11 | `update usuario set estado = 'suspendido' ...` y abrir `/publicar` | Aviso de cuenta suspendida; si se publica igual, la API responde 403 | FR-001, historia 3 |
| 12 | Descripción `<script>alert(1)</script>` | Se guarda tal cual en la base | RNF-S-5 |
| 13 | Revisar la salida de uvicorn tras publicar | Solo líneas JSON con ruta, código y latencia; ni la descripción ni las coordenadas | Constitución II |

## Pendiente fuera del entorno local

- Comprobar los cuatro límites del rectángulo sobre OpenStreetMap antes de integrar (research D7).
- Backend R2: subir, leer por la dirección pública y borrar una foto contra el bucket real, cuando exista (research D3, 006). **Por confirmar.**
- Tiempo de publicación (SC-001): se mide en la validación de uso.
