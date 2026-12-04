#!/usr/bin/env bash
set -euo pipefail
[ -f app.py ] || cp "$LAB_RAIZ/apps/api-python/app.py" .
