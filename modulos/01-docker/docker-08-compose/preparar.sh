#!/usr/bin/env bash
set -euo pipefail
mkdir -p api nginx
[ -f api/app.py ] || cp "$LAB_RAIZ/apps/api-python/app.py" api/
