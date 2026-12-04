#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
C=lab-misterio

verifica "o container $C existe e esta rodando" \
  "ele foi criado no lab comecar; se sumiu: lab limpar docker-02 && lab comecar docker-02" rodando $C

[ -f respostas.env ] || { echo "  falta o arquivo respostas.env na sua pasta"; exit 1; }
resp() { grep -E "^$1=" respostas.env | head -1 | cut -d= -f2- | tr -d '"'"'"' '; }

ip_real=$(campo $C '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}')
msg_real=$(campo $C '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^APP_MENSAGEM=//p')
porta_real=$(campo $C '{{range .Config.Env}}{{println .}}{{end}}' | sed -n 's/^APP_PORTA=//p')
segredo_real=$(docker exec $C cat /tmp/segredo.txt 2>/dev/null)

verifica "IP do container" \
  "o IP fica na parte de rede do docker inspect" test "$(resp IP)" = "$ip_real"
verifica "MENSAGEM (variavel de ambiente APP_MENSAGEM)" \
  "variaveis de ambiente aparecem no docker inspect, em Config.Env" test "$(resp MENSAGEM)" = "$msg_real"
verifica "PORTA em que a aplicacao escuta dentro do container" \
  "a aplicacao conta isso no log assim que sobe" test "$(resp PORTA)" = "$porta_real"
verifica "SEGREDO (conteudo de /tmp/segredo.txt dentro do container)" \
  "esse arquivo so existe la dentro: rode um comando dentro do container" test "$(resp SEGREDO)" = "$segredo_real"
verifica "IMAGEM usada pelo container (nome:tag)" \
  "docker ps mostra a imagem" test "$(resp IMAGEM | sed 's#^docker.io/library/##')" = "python:3.12-alpine"

# Bonus: a aplicacao responde de dentro do container?
verifica "a API responde dentro do container (teste voce tambem)" "" \
  docker exec $C wget -qO- "http://localhost:$porta_real/health"

resultado
