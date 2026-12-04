#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
C=lab-via-api
SOCK=/var/run/docker.sock
api() { curl -fsS --unix-socket $SOCK "http://localhost$1"; }
resp() { grep -E "^$1=" respostas.env 2>/dev/null | head -1 | cut -d= -f2- | tr -d '"'"'"' '; }

verifica "API_VERSAO correta" "GET /version" test "$(resp API_VERSAO)" = "$(api /version | jq -r .ApiVersion)"
total=$(api /images/json | jq length)
verifica "TOTAL_IMAGENS correto (agora: $total; o numero muda se voce baixar ou apagar imagens)" \
  "GET /images/json devolve uma lista; jq length conta" test "$(resp TOTAL_IMAGENS)" = "$total"

verifica "o container $C existe" "POST /containers/create?name=$C" existe_container $C
verifica "esta rodando" "criar nao e iniciar: POST /containers/<nome>/start" rodando $C
verifica "usa a imagem nginx:alpine" "" imagem_do_container_e $C nginx:alpine
verifica "tem o rotulo criado-por=curl" "campo Labels no JSON de criacao" \
  test "$(campo $C '{{index .Config.Labels "criado-por"}}')" = curl
verifica "publica a 8120 do host para a 80" "HostConfig.PortBindings no JSON" \
  test "$(porta_publicada $C 80/tcp)" = 8120
verifica "localhost:8120 responde" "" http_contem http://localhost:8120 nginx
resultado
