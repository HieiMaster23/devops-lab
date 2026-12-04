#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
P=lab08
# Acha o container de um servico do projeto pelos rotulos que o Compose poe.
ctr() { docker ps -aq --filter "label=com.docker.compose.project=$P" --filter "label=com.docker.compose.service=$1" | head -1; }

verifica "existe compose.yaml" "" test -f compose.yaml
verifica "o arquivo e valido (docker compose config)" \
  "rode docker compose config e leia o erro" docker compose config -q
verifica "o projeto se chama lab08" "chave name: no topo do compose.yaml" \
  sh -c "docker compose config --format json | jq -e '.name == \"lab08\"'"
verifica "existe .env com a variavel MENSAGEM" "" sh -c "grep -q '^MENSAGEM=' .env"
verifica "existe api/Dockerfile" "pode partir do Dockerfile do exercicio 03" test -f api/Dockerfile
verifica "existe nginx/default.conf" "" test -f nginx/default.conf

API=$(ctr api); PROXY=$(ctr proxy)
verifica "o servico api esta rodando" "docker compose up -d --build ; docker compose ps" rodando "${API:-x}"
verifica "o servico proxy esta rodando" "veja: docker compose logs proxy" rodando "${PROXY:-x}"
verifica "a api foi construida a partir de ./api (build:)" "" \
  sh -c "docker compose config --format json | jq -e '.services.api.build'"
verifica "a api tem healthcheck e esta healthy" \
  "healthcheck: no servico api; o python:alpine tem wget, nao curl" saudavel "${API:-x}"
verifica "a api NAO publica porta (so o proxy fala com ela)" "" sem_portas_publicadas "${API:-x}"
verifica "o proxy publica a 8088 do host -> 80" "" test "$(porta_publicada "${PROXY:-x}" 80/tcp)" = 8088
verifica "o proxy so sobe depois da api ficar saudavel" \
  "depends_on com condition: service_healthy" \
  sh -c "docker compose config --format json | jq -e '.services.proxy.depends_on.api.condition == \"service_healthy\"'"
MSG=$(grep '^MENSAGEM=' .env 2>/dev/null | cut -d= -f2- | tr -d '"')
verifica "localhost:8088 passa pelo proxy e mostra a MENSAGEM do .env" \
  "a api le APP_MENSAGEM; no compose, use \${MENSAGEM}" http_contem http://localhost:8088/ "${MSG:-x}"
verifica "/contador funciona pelo proxy" "" http_ok http://localhost:8088/contador
verifica "o volume lab08_dados existe e esta em /data da api" "" \
  sh -c "docker inspect -f '{{range .Mounts}}{{.Name}}:{{.Destination}} {{end}}' ${API:-x} | grep -q 'lab08_dados:/data'"
resultado
