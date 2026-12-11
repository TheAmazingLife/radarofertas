# Recorrido manual de la 008 y la 010 en local (10-12-2026)

| Dato | Valor |
|---|---|
| Fecha y hora (UTC) | 2026-12-11T00:58:58+00:00 a 2026-12-11T01:00:21+00:00 (10-12-2026, 21:58 a 22:00 en Chile) |
| Código | Commit `c936873` (rama `docs/e4-egress-cuestionario`, que respecto de `main` solo cambia documentos) |
| Base | PostGIS 17-3.5 en podman 6.2.1, recién creada con las migraciones `0001` a `0004` y `db/seeds/demo.sql` |
| API y PWA | `uvicorn` en `localhost:8001` y servidor de desarrollo de Vite en `localhost:5174`, con fotos en disco (`FOTOS_BACKEND=local`) |
| Navegador | Chromium 158.0.8127.107, headless, con Playwright; 390 × 844, táctil, ubicación fija en Concepción centro (−36,8270, −73,0498) |
| Cuentas | `publicador@example.com` y `moderador@example.com` del seed; `reporta1` a `reporta3` y `limite@example.com` (todas de `example.com`), creadas en la pantalla de registro |
| Resultado | 13 de 13 pasos cumplen ([`resultados.json`](resultados.json), [`capturas/`](capturas/)) |

No es un recorrido en producción ni en teléfonos reales: el navegador emula un teléfono. En producción, D-4 y D-15 siguen pendientes.

## Cómo repetirlo

```bash
mkdir -p /tmp/recorrido/mig && cp db/migrations/*.sql /tmp/recorrido/mig/
bash docs/e4/mediciones/recorridos-008-010/reset.sh /tmp/recorrido "$PWD"   # base, seed y API en :8001
(cd apps/web && VITE_API_URL=http://localhost:8001 npx vite --port 5174 --strictPort --host 127.0.0.1) &
uv run --with playwright python -I docs/e4/mediciones/recorridos-008-010/recorrido.py /tmp/recorrido
```

`reset.sh` monta una copia de las migraciones, no la carpeta del repositorio, para poder usar la etiqueta `:Z` de SELinux sin reetiquetar `$HOME`. El script escribe en la base: créala de nuevo antes de cada corrida.

## 010 · «Sigue disponible» (RF-8), `specs/010-should-sprint-3/quickstart.md`

| Paso | Esperado (quickstart) | Observado |
|---|---|---|
| 1 | Sin sesión, la ficha muestra el botón y «Nadie ha confirmado todavía.»; tocarlo pide ingresar y vuelve a la ficha | Cumple. La ficha muestra «¿Sigue disponible?» y «Nadie ha confirmado todavía.», y el botón dice «Ingresa para confirmar». Lleva a `/ingresar` («Ingresa para confirmar o reportar esta oferta.») y, tras ingresar, vuelve a la ficha |
| 2 | Con otra cuenta: «1 persona dice que sigue disponible.» y «Confirmaste que sigue disponible», también al recargar | Cumple (el botón con sesión dice «Sí, la vi disponible») |
| 3 | Con una segunda cuenta: «2 personas dicen que sigue disponible.» | Cumple |
| 4 | La autora: «No puedes confirmar tu propia oferta.» | Cumple |
| 5 | Sigue visible «La disponibilidad no está garantizada.» | Cumple |

Los textos del botón cambiaron después de escribir el quickstart: «Ingresa para confirmar» sin sesión y «Sí, la vi disponible» con sesión.

## 008 · Reportes, límite y suspensión (RF-9, RF-11, RF-13), `specs/008-reportes-control-cuenta/quickstart.md`

| Paso | Esperado (quickstart) | Observado |
|---|---|---|
| 1 | Con tres cuentas, reportar «Spam»: tras el tercero, «Esta oferta ya no está disponible.» y la oferta sale del mapa y de la lista | Cumple. No aparece en la lista ni en la respuesta de `POST /ofertas/cercanas`, que es la consulta del mapa, desde el mismo punto (13 ofertas) |
| 2 | Un reporte «Contenido inapropiado» la oculta de inmediato; el moderador la ve en «Ocultas por contenido inapropiado» | Cumple |
| 3 | La cuarta publicación seguida muestra los minutos de espera | Cumple: «Llegaste al límite de 3 publicaciones en 10 minutos. Podrás publicar de nuevo en 10 minutos.» |
| 4 | Con 2 advertencias, Publicar avisa; con la suspensión vigente, muestra la fecha | Cumple. Cada aviso apareció después de ocultar con tres reportes de spam dos y luego tres ofertas del publicador: «Tienes 2 advertencias en las últimas 24 horas… Con una más, no podrás publicar durante 7 días.»; y luego «No puedes publicar por ahora. Tu cuenta no puede publicar ofertas hasta el 17 de diciembre a las 10:00 p. m..» |

Defecto menor de formato: el texto de la suspensión termina en «p. m..», con dos puntos, porque la hora ya termina en punto.
