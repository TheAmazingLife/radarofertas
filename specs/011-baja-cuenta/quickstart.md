# Quickstart: validar la 011

Requisitos y comandos generales en `AGENTS.md`. Contrato en [contracts/cuenta.openapi.yaml](contracts/cuenta.openapi.yaml); efectos por tabla en [data-model.md](data-model.md).

## Automático

```bash
docker compose up db        # PostGIS con 0001..0004
cd apps/api && .venv/bin/python -m pytest tests/test_baja_cuenta.py
cd apps/web && npm test && npm run lint && npm run typecheck && npm run build
```

| Escenario (spec) | Prueba |
|---|---|
| H1-1 a H1-4, FR-003, SC-001, SC-002 | `test_baja_cuenta.py`: la baja borra cuenta, ofertas en todo estado, fotos, reportes, confirmaciones y eventos, y conserva lo ajeno |
| H1-5, FR-006, SC-004 | Token anterior → 401 en `/auth/yo`, `POST /ofertas` y una segunda baja |
| H1-6, H1-7, FR-009 | Inicio de sesión con el correo eliminado → 401; registro con el mismo correo → 201 y cuenta nueva |
| H2-1 a H2-4, FR-002, SC-003 | Contraseña errada → 403 sin borrar nada y la sesión sigue; sin sesión → 401; sin contraseña → 422 |
| H3-1 a H3-3, FR-005, FR-007, FR-008 | Cuenta suspendida (a mano y por evento) y moderadora → 204; la oferta revisada queda con `revisado_por` nulo |
| Casos borde, FR-004 | Almacén que falla → 204 y la cuenta se borra; almacén sin configurar → 503 sin borrar; oferta publicada durante la baja (unitaria de `baja.py`) |
| FR-010, SC-005 | El log de la baja no contiene correo, id, contraseña ni token |
| FR-013 (cliente) | `apps/web/src/cuenta/api.test.ts`: 204 resuelve; 403 entrega el mensaje y no cierra la sesión; 401 sí la cierra |

## Manual (navegador)

Requiere la pantalla de cuenta del rediseño visual (ADR-010), que usa `eliminarCuenta`.

1. Con sesión abierta, abrir la pantalla de cuenta: se ve el correo y la sección "Eliminar mi cuenta".
2. Escribir una contraseña errada y confirmar: aparece "La contraseña no es correcta." y la sesión sigue abierta.
3. Publicar una oferta, volver a la pantalla de cuenta, escribir la contraseña correcta y confirmar: la app vuelve al mapa con el aviso "Tu cuenta se eliminó…", la barra muestra "Ingresar" y la oferta ya no aparece en la cola del moderador.
4. Intentar ingresar con el mismo correo y contraseña: "El correo o la contraseña no son correctos."

Estado de la validación manual: **Por confirmar** (no se ha recorrido en un navegador; necesita la API y la base locales).
