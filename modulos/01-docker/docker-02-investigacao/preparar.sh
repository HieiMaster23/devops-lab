#!/usr/bin/env bash
# Sobe um container "misterioso" com valores sorteados. Voce investiga.
set -euo pipefail
if docker container inspect lab-misterio >/dev/null 2>&1; then
  echo "O lab-misterio ja existe; mantendo o mesmo (para recomecar: lab limpar docker-02)."
  exit 0
fi
palavras=(girassol tempestade farol cometa ametista bussola mangue trovao)
msg="${palavras[RANDOM % ${#palavras[@]}]}-$((RANDOM % 900 + 100))"
porta=$((RANDOM % 1000 + 7000))
docker run -d --name lab-misterio \
  -e APP_MENSAGEM="$msg" -e APP_PORTA="$porta" -e APP_MODO=producao \
  -v "$LAB_RAIZ/apps/api-python:/app:ro" \
  python:3.12-alpine \
  sh -c 'head -c 4 /dev/urandom | od -An -tx1 | tr -d " \n" > /tmp/segredo.txt; exec python /app/app.py' \
  >/dev/null
if [ ! -f respostas.env ]; then
  cat > respostas.env <<'R'
# Preencha depois do sinal de igual, sem espacos e sem aspas.
IP=
MENSAGEM=
PORTA=
SEGREDO=
IMAGEM=
R
fi
echo "Container lab-misterio no ar."
