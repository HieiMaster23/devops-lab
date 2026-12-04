#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
P=lab09
ctr() { docker ps -aq --filter "label=com.docker.compose.project=$P" --filter "label=com.docker.compose.service=$1" | head -1; }
API=$(ctr api); PROXY=$(ctr proxy)

verifica "o servico api esta rodando (e nao reiniciando em loop)" \
  "docker compose ps; docker compose logs api" \
  sh -c "[ \"\$(docker inspect -f '{{.State.Status}}' ${API:-x})\" = running ]"
verifica "a api esta healthy" \
  "docker inspect --format '{{json .State.Health}}' <container> mostra a saida do teste" saudavel "${API:-x}"
verifica "a api responde direto em localhost:8091" \
  "qual porta a aplicacao escuta de verdade? veja o log dela" http_contem http://localhost:8091/ pagamentos
verifica "o proxy esta rodando" "docker compose logs proxy" \
  sh -c "[ \"\$(docker inspect -f '{{.State.Status}}' ${PROXY:-x})\" = running ]"
verifica "localhost:8090 responde passando pelo proxy" "" http_contem http://localhost:8090/ pagamentos
verifica "a api roda em modo producao" "" http_contem http://localhost:8090/ '"producao"'
verifica "DIAGNOSTICO.md foi preenchido (nenhum TODO sobrando)" \
  "anote sintoma, comando e causa de cada problema: e o que vai para o seu relatorio" \
  sh -c "[ -f DIAGNOSTICO.md ] && ! grep -q TODO DIAGNOSTICO.md"
resultado
