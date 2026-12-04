#!/usr/bin/env bash
set -euo pipefail
[ -f main.go ] || cp "$LAB_RAIZ/apps/api-go/main.go" "$LAB_RAIZ/apps/api-go/go.mod" .
