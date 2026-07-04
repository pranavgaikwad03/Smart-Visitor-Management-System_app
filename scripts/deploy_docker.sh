#!/usr/bin/env bash
# Start VeriGo API + MySQL with Docker Compose (from repo root).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Created .env from .env.example — edit secrets before production."
fi

if [[ "${1:-}" == "--down" ]]; then
  docker compose down
  exit 0
fi

docker compose up -d --build
echo ""
echo "API:  http://localhost:8000"
echo "Docs: http://localhost:8000/docs"
echo "Logs: docker compose logs -f api"
