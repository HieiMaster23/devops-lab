#!/usr/bin/env bash
set -uo pipefail
[ -f api/app.py ] || cp "$LAB_RAIZ/apps/api-python/app.py" api/
if [ -z "$(docker ps -aq --filter label=com.docker.compose.project=lab09)" ]; then
  echo "Subindo o ambiente quebrado (docker compose up -d --build)..."
  docker compose up -d --build 2>&1 | tail -4
  echo
  echo "Se apareceu erro acima, otimo: e por ai que a investigacao comeca."
fi
