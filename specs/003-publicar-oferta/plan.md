# Implementation Plan: Publicar una oferta

**Branch**: `003-publicar-oferta` | **Date**: 2026-11-15 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/003-publicar-oferta/spec.md`

## Summary

Con la sesión abierta (001), quien publica captura la foto y el pin con el componente de la 002, elige una categoría, escribe la descripción o el precio y publica. La oferta nace `pendiente`, con vencimiento a 24 h desde su creación, y espera la aprobación de un moderador (004).

Enfoque: `POST /ofertas` recibe todo en un formulario multipart (PRD §9.3). La API valida de nuevo cada campo, el área de servicio y el tipo real de la foto; guarda la foto en el almacenamiento de objetos (disco local en desarrollo y CI, R2 en producción); y en una transacción crea la oferta y su evento de publicación, borrando la foto si la transacción falla. En la PWA, la pantalla `/publicar` monta la captura de la 002 y un formulario, y conserva un borrador en memoria para que un error, un reintento o el paso por `/ingresar` no obliguen a repetir la foto. Las decisiones y sus alternativas están en [research.md](research.md).

## Technical Context

**Language/Version**: Python 3.12 (API; la versión del CI) y TypeScript 5 con `strict` (PWA)

**Primary Dependencies**: FastAPI, psycopg 3, `python-multipart` (nuevo, para recibir la foto) y `boto3` (nuevo, solo para R2; research D3). En la PWA, React 18 y React Router, ya instalados; ninguna dependencia nueva

**Storage**: PostgreSQL + PostGIS (`oferta`, `evento_emisor`, `categoria`; sin cambios de esquema). Fotos en disco local o en Cloudflare R2, según `FOTOS_BACKEND` (research D2; [contracts/fotos.md](contracts/fotos.md))

**Testing**: Pytest con la base PostGIS real para el endpoint (fixtures `client`, `bd` y `crear_cuenta` de `conftest.py`) y con un almacenamiento en un directorio temporal; `AlmacenR2` con un cliente falso. Vitest en entorno `node` para los módulos puros de la PWA (validación, área, borrador, cliente de la API). La pantalla se valida a mano ([quickstart.md](quickstart.md))

**Target Platform**: API serverless en Vercel; PWA en los navegadores móviles de RNF-C-1

**Project Type**: aplicación web con API y cliente separados (`apps/api`, `apps/web`)

**Performance Goals**: publicar en 30 s o menos de mediana, desde abrir la cámara (SC-001, RNF-U-2). Se mide en la validación de uso; **por confirmar**

**Constraints**: costo US$ 0 y fotos fuera de la base (constitución I); sin descripción, coordenadas ni id de cuenta en los logs (constitución II); foto de 500 KB o menos, WebP o JPEG; solo se editan los archivos de la 003 (plan de desarrollo §4) y, en los compartidos, una ruta en `App.tsx` y variables al final de `config.py` y `.env.example`

**Scale/Scope**: tres rutas en la API (`POST /ofertas`, `GET /ofertas/categorias`, `GET /ofertas/fotos/{clave}`), un módulo de fotos y una pantalla con dos pasos

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principio | Evaluación | Estado |
|---|---|---|
| I. Costo US$ 0 | Las fotos van a R2 en producción y a disco en local; nunca a la base. `python-multipart` y `boto3` son libres y no exigen cuenta. Sin servicios nuevos | Cumple |
| II. Minimización de datos | La oferta guarda la ubicación del local, no la de quien publica (la del pin de la 002). El evento de publicación no guarda contenido. Nada de descripción, coordenadas ni id de cuenta en los logs, con una prueba que lo verifica (research D13) | Cumple |
| III. Fotos limpias desde el cliente | La API no procesa la foto: solo comprueba peso y tipo y la guarda tal como llega (research D6) | Cumple |
| IV. Caducidad y purga | `expires_at = created_at + 24 h` exacto (P-2). La clave de la foto queda en `imagen_key` para que la purga la borre; el caso de foto huérfana se documenta (research D4) | Cumple |
| V. El PRD manda | P-24 y P-25 se resuelven con valores **provisionales** marcados como tales en el código y en la documentación (research D7 y D8). El backend R2 queda por confirmar hasta que exista el bucket. Ninguna cifra medida se inventa | Cumple |
| VI. Alcance acotado | Fuera: el límite de 3 publicaciones en 10 min (RF-11), el borrador sin conexión (EX-3) y el precio numérico. El orden de recorte está en tasks.md | Cumple |

Revisión posterior al diseño (Fase 1): sin cambios. El contrato de fotos agrega una guardia para no perder fotos en Vercel (research D2).

## Project Structure

### Documentation (this feature)

```text
specs/003-publicar-oferta/
├── plan.md              # Este archivo
├── research.md          # Decisiones y alternativas
├── data-model.md        # Filas que se crean y reglas de validación
├── quickstart.md        # Cómo validar la funcionalidad
├── contracts/
│   ├── publicar.openapi.yaml   # POST /ofertas, GET /ofertas/categorias, GET /ofertas/fotos/{clave}
│   └── fotos.md                # Para 004, 005 y la purga: imagen_key, url_publica, borrar, variables
└── tasks.md             # Lista de tareas
```

### Source Code (repository root)

```text
db/migrations/
└── 0003_categorias_provisionales.sql   # NUEVO, en su propio PR: 7 categorías provisionales

apps/api/
├── requirements.txt          # + python-multipart, boto3 (PR aparte)
├── .env.example              # + variables de fotos, al final
├── app/
│   ├── config.py             # + variables de fotos, al final
│   ├── fotos.py              # NUEVO: tipo_de, nueva_clave, url_publica, AlmacenLocal, AlmacenR2, almacen()
│   └── routers/ofertas.py    # POST /ofertas, GET /ofertas/categorias, GET /ofertas/fotos/{clave}
└── tests/
    ├── test_fotos.py         # NUEVO
    └── test_ofertas.py       # NUEVO

apps/web/src/
├── publicar/                 # NUEVO: todo lo de la PWA de esta especificación
│   ├── Publicar.tsx          # Página: captura → formulario → enviada
│   ├── FormularioOferta.tsx  # Miniatura, categoría, descripción, acciones
│   ├── api.ts                # obtenerCategorias, publicarOferta
│   ├── validar.ts            # Puro: mensajes por campo
│   ├── areaServicio.ts       # Puro: AREA_SERVICIO y dentroDelArea
│   ├── borrador.ts           # Borrador en memoria (research D10)
│   ├── publicar.css          # Estilos propios (index.css no se toca)
│   └── *.test.ts             # validar, areaServicio, borrador, api
└── App.tsx                   # + la ruta /publicar y sus imports
```

**Structure Decision**: la API queda en `routers/ofertas.py` y el "módulo de almacenamiento de fotos" `app/fotos.py`, los dos archivos que el plan de desarrollo (§4) asigna a la 003; `main.py` no se toca porque el router ya está registrado. La PWA queda en `publicar/`. No se edita `conftest.py`: el reemplazo del almacenamiento vive en `test_ofertas.py`.

**Lo que otras ramas comparten y debe llegar a `main` primero**:

- **La migración `0003`** (rama `003-categorias-provisionales`, su propio PR): destraba 004 y 005, y A. Ibacache debe usar los ids 1 a 7 en sus datos de prueba. M. Figueroa la aplica en Supabase.
- **Las dependencias** (rama `003-dependencias-api`, PR aparte, plan de desarrollo §4).
- **El contrato de fotos** ([contracts/fotos.md](contracts/fotos.md)): `url_publica()` para la 004 y la 005; `almacen().borrar()` para la purga.
- **Variables de entorno nuevas** al final de `config.py` y `.env.example`: cada uno las tiene con su valor por defecto; en Vercel hay que poner `FOTOS_BACKEND=r2` y las de R2.
- **Orden de las rutas**: `ofertas.py` se registra antes que `consultas.py` en `main.py`, así que `/ofertas/categorias` y `/ofertas/fotos/{clave}` tienen prioridad sobre un `/ofertas/{id}` de la 005.
- **`App.tsx`**: la ruta reservada `/publicar`. La ruta de desarrollo `/captura` de la 002 se deja (la usa para sus mediciones pendientes). Un enlace "Publicar" en la cabecera sería otra línea en un archivo compartido: se propone al equipo, no se agrega aquí.

**Orden de entrega**:

1. Migración `0003` y dependencias, cada una en su PR.
2. Contratos y artefactos de Spec Kit.
3. API: `fotos.py`, endpoint y pruebas.
4. PWA: `/publicar`.

## Complexity Tracking

Sin violaciones de la constitución que justificar.
