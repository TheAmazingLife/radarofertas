#!/usr/bin/env bash
# Recrea la base local del recorrido, carga el seed y reinicia la API.
# Uso: reset.sh <carpeta_de_trabajo> <raíz_del_repositorio>
# <carpeta_de_trabajo>/mig debe tener una copia de db/migrations (se monta con :Z,
# por SELinux, y por eso no se monta la carpeta del repositorio).
set -euo pipefail
S=$1
R=$2
kill "$(cat "$S/api.pid")" 2>/dev/null || true
podman rm -f ro-recorrido >/dev/null
podman run -d --name ro-recorrido -e POSTGRES_DB=radarofertas -e POSTGRES_USER=radar -e POSTGRES_PASSWORD=radar \
    -p 127.0.0.1:55432:5432 -v "$S/mig:/docker-entrypoint-initdb.d:ro,Z" docker.io/postgis/postgis:17-3.5 \
    postgres -c 'search_path="$user",public,extensions' >/dev/null
for _ in $(seq 1 60); do
    podman logs ro-recorrido 2>&1 | grep -q "PostgreSQL init process complete" && break
    sleep 1
done
sleep 2
podman exec -i ro-recorrido psql -q -v ON_ERROR_STOP=1 -U radar -d radarofertas <"$R/db/seeds/demo.sql" >/dev/null
cd "$R/apps/api"
env -i HOME="$HOME" PATH="$PATH" DATABASE_URL=postgresql://radar:radar@127.0.0.1:55432/radarofertas \
    CORS_ORIGINS=http://localhost:5174 JWT_SECRET=clave-solo-local-recorrido-0123456789abcdef \
    FOTOS_BACKEND=local FOTOS_DIR="$S/fotos" FOTOS_URL_BASE=http://localhost:8001/ofertas/fotos \
    nohup .venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8001 >"$S/api.log" 2>&1 &
echo $! >"$S/api.pid"
sleep 4
curl -s http://127.0.0.1:8001/health
