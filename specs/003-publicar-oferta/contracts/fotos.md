# Contrato 003 → 004, 005 y purga: fotos de las ofertas

**Estado**: propuesta del 15-11-2026, de la especificación 003. El backend R2 está **por confirmar**: no se ha probado contra un bucket real (no existe todavía; lo crea la 006).

Lo que la especificación 003 entrega a quien muestra o borra las fotos. Todo vive en `apps/api/app/fotos.py`; lo que no esté en esta página es interno y puede cambiar.

## Qué queda en la base de datos

`oferta.imagen_key` guarda solo la **clave** del objeto, no una dirección (PRD §8.1, RB-4):

```text
<22 caracteres aleatorios de token_urlsafe>.webp   o   .jpg
p. ej.  Xq3v9bT0kL2mN8pR4sW1yA.webp
```

- No se deriva del id de la oferta ni de la cuenta: no se puede adivinar (P-9, provisional para E3).
- La extensión corresponde al contenido real (`image/webp` o `image/jpeg`), que la API comprueba por sus bytes al publicar.

## Funciones

```python
from app.fotos import almacen, url_publica

url_publica(clave: str) -> str
```

Arma la dirección pública de la foto: `FOTOS_URL_BASE` + `/` + clave. La usan la cola de aprobación (004) y el mapa y la lista (005) para mostrarla. No consulta la red.

```python
almacen() -> Almacen          # dependencia de FastAPI
almacen().borrar(clave: str) -> None
almacen().guardar(clave: str, datos: bytes, tipo: str) -> None   # solo la usa la 003
```

`almacen()` elige el backend según `FOTOS_BACKEND`. En un router se usa como dependencia (`Depends(almacen)`), y así las pruebas lo reemplazan con `app.dependency_overrides`. `borrar` no falla si la foto ya no existe: la purga (RF-10) puede llamarla dos veces.

## Variables de entorno

| Variable | Valor por defecto | Para qué |
|---|---|---|
| `FOTOS_BACKEND` | `local` | `local`: disco (desarrollo y CI, sin cuentas en la nube, RNF-P-1). `r2`: Cloudflare R2 (producción) |
| `FOTOS_DIR` | carpeta `radarofertas-fotos` en el directorio temporal del sistema | Solo con `local` |
| `FOTOS_URL_BASE` | `http://localhost:8000/ofertas/fotos` | Prefijo de `url_publica`. En producción, la dirección pública del bucket R2 |
| `R2_ENDPOINT_URL` | vacío | `https://<cuenta>.r2.cloudflarestorage.com`. Solo con `r2` |
| `R2_BUCKET` | vacío | Nombre del bucket. Solo con `r2` |
| `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | vacío | Token de R2 con lectura y escritura sobre ese bucket. Secretos: nunca en el repositorio |

**En Vercel hay que poner `FOTOS_BACKEND=r2`.** Si la API detecta que corre en Vercel (variable de sistema `VERCEL`) con el backend `local`, la publicación responde 503 en vez de guardar la foto en un directorio temporal que se pierde. Vercel solo entrega `VERCEL` si el proyecto tiene marcada "Enable access to System Environment Variables": conviene marcarla.

`FOTOS_BACKEND` debe ser exactamente `local` o `r2`: cualquier otro valor impide que la API arranque.

## Con el backend local

Las fotos se sirven en `GET /ofertas/fotos/{clave}` (ver `publicar.openapi.yaml`). Esa ruta responde 404 con el backend `r2`.

## Qué queda del lado de cada uno

| Quién | Qué hace |
|---|---|
| 004 · cola | Muestra la foto con `url_publica(oferta.imagen_key)`. No borra fotos al rechazar: lo hace la purga |
| 005 · mapa y lista | Igual que la 004. Devuelve la dirección ya armada, no la clave sola |
| Purga (RF-10) | Después de borrar la oferta, llama `almacen().borrar(imagen_key)`. Si la base falló al publicar y además falló el borrado compensatorio, puede quedar una foto sin oferta (research.md D4): la purga debería barrer también las claves del bucket que no estén en `oferta` |
| 006 · despliegue | Crear el bucket con dirección pública y el token; poner las variables en Vercel; aplicar la migración `0003` en Supabase |
