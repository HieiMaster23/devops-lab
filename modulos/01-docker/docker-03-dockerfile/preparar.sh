#!/usr/bin/env bash
set -euo pipefail
[ -f app.py ] || cp "$LAB_RAIZ/apps/api-python/app.py" .
# Uma pasta pesada que NAO deve ir para dentro da imagem.
if [ ! -d dados-de-teste ]; then
  mkdir -p dados-de-teste
  head -c 60M /dev/urandom > dados-de-teste/dump-grande.bin
  echo "arquivo de teste local, nao vai para producao" > dados-de-teste/LEIA.txt
fi
