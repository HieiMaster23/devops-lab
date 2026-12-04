#!/usr/bin/env bash
set -euo pipefail
mkdir -p app site
[ -f app/app.py ] || cp "$LAB_RAIZ/apps/api-python/app.py" app/
