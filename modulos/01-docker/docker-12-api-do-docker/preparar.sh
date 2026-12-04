#!/usr/bin/env bash
set -euo pipefail
if [ ! -f respostas.env ]; then
  cat > respostas.env <<'R'
# Responda usando so curl no socket do Docker (nada de comandos docker).
# Versao da API do daemon (campo ApiVersion):
API_VERSAO=
# Quantas imagens existem agora na maquina:
TOTAL_IMAGENS=
R
fi
