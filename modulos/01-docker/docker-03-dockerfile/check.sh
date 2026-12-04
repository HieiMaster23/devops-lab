#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
IMG=lab/api:1.0

verifica "existe um Dockerfile na sua pasta" "o nome e exatamente Dockerfile" test -f Dockerfile
verifica "existe a imagem $IMG" \
  "construa com docker build e de o nome com -t" existe_imagem $IMG
verifica "o diretorio de trabalho da imagem e /app" \
  "instrucao WORKDIR" test "$(docker image inspect -f '{{.Config.WorkingDir}}' $IMG 2>/dev/null)" = /app
verifica "a imagem declara a porta 8000 (EXPOSE)" "" \
  sh -c "docker image inspect -f '{{json .Config.ExposedPorts}}' $IMG | grep -q '8000/tcp'"
verifica "APP_MODO=producao vem definido na imagem" \
  "instrucao ENV" sh -c "docker image inspect -f '{{json .Config.Env}}' $IMG | grep -q 'APP_MODO=producao'"
forma_exec() {
  local cmd
  cmd=$(docker image inspect -f '{{json .Config.Cmd}}' $IMG)
  # forma shell vira ["/bin/sh","-c","..."]
  [ -n "$cmd" ] && [ "$cmd" != null ] && ! echo "$cmd" | grep -q '"/bin/sh","-c"'
}
verifica "CMD esta na forma exec (lista JSON), nao na forma shell" \
  "use CMD [\"programa\", \"arg\"] com colchetes e aspas duplas" forma_exec
verifica "existe um .dockerignore" "" test -f .dockerignore
verifica "a pasta dados-de-teste NAO foi para dentro da imagem" \
  "o .dockerignore tira coisas do contexto de build" \
  sh -c "docker run --rm --entrypoint sh $IMG -c '! ls /app/dados-de-teste' "
verifica "a imagem tem menos de 120 MB" \
  "uma base menor ajuda (procure a variante alpine ou slim)" \
  test "$(docker image inspect -f '{{.Size}}' $IMG 2>/dev/null || echo 999999999)" -lt 125829120

# Roda um container de teste numa porta livre e chama a API.
docker rm -f lab-check-03 >/dev/null 2>&1
if docker run -d --name lab-check-03 -p 127.0.0.1::8000 $IMG >/dev/null 2>&1; then
  porta=$(porta_publicada lab-check-03 8000/tcp)
  espera 10 http_ok "http://127.0.0.1:$porta/health"
fi
verifica "um container da imagem sobe e responde em modo producao" \
  "rode voce mesmo: docker run --rm -p 8000:8000 $IMG" \
  http_contem "http://127.0.0.1:${porta:-0}/" producao
docker rm -f lab-check-03 >/dev/null 2>&1

resultado
