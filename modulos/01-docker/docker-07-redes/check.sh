#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
redes_de() { docker inspect -f '{{range $n, $_ := .NetworkSettings.Networks}}{{$n}} {{end}}' "$1" 2>/dev/null; }

verifica "existe a rede lab-rede" "docker network create" existe_rede lab-rede
verifica "lab-rede usa o driver bridge" "" \
  test "$(docker network inspect -f '{{.Driver}}' lab-rede 2>/dev/null)" = bridge
for c in lab-api lab-cliente lab-intruso; do
  verifica "o container $c esta rodando" "" rodando $c
done
verifica "lab-api esta so na lab-rede" "" test "$(redes_de lab-api)" = "lab-rede "
verifica "lab-cliente esta so na lab-rede" "" test "$(redes_de lab-cliente)" = "lab-rede "
verifica "lab-intruso esta so na rede bridge padrao" "" test "$(redes_de lab-intruso)" = "bridge "
verifica "lab-api nao publica nenhuma porta no host" \
  "nesse desenho so quem esta na rede fala com a API: sem -p" sem_portas_publicadas lab-api
verifica "lab-cliente chama a API pelo NOME: http://lab-api:8000/" \
  "teste: docker exec lab-cliente wget -qO- http://lab-api:8000/" \
  docker exec lab-cliente wget -qO- -T 3 http://lab-api:8000/
verifica "lab-intruso NAO consegue chegar em lab-api pelo nome" "" \
  sh -c '! docker exec lab-intruso wget -qO- -T 3 http://lab-api:8000/'
ip_api=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' lab-api 2>/dev/null)
verifica "lab-intruso NAO consegue chegar em lab-api nem pelo IP ($ip_api)" \
  "redes bridge diferentes ficam isoladas uma da outra" \
  sh -c "[ -n '$ip_api' ] && ! docker exec lab-intruso wget -qO- -T 3 http://$ip_api:8000/"
resultado
