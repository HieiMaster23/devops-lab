#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
IMG=lab/api:seguro
C=lab-seguro

echo "  A imagem"
verifica "existe um Dockerfile" "" test -f Dockerfile
if command -v hadolint >/dev/null; then
  verifica "hadolint nao acha nenhum erro nem aviso no Dockerfile" \
    "rode: hadolint Dockerfile" hadolint --failure-threshold warning Dockerfile
fi
verifica "existe a imagem $IMG" "" existe_imagem $IMG
usuario=$(docker image inspect -f '{{.Config.User}}' $IMG 2>/dev/null)
verifica "a imagem define um usuario que nao e root (agora: '${usuario:-root}')" \
  "instrucao USER" sh -c "[ -n '$usuario' ] && [ '$usuario' != root ] && [ '${usuario%%:*}' != 0 ]"
verifica "o app.py dentro da imagem pertence ao root (o usuario da API so le)" \
  "COPY sem --chown deixa o dono como root, e e isso que voce quer" \
  sh -c "[ \"\$(docker run --rm --entrypoint stat $IMG -c %u /app/app.py)\" = 0 ]"

echo
echo "  O container"
verifica "o container $C esta rodando" "" rodando $C
verifica "usa a imagem $IMG" "" imagem_do_container_e $C $IMG
verifica "porta 8110 do host -> 8000" "" test "$(porta_publicada $C 8000/tcp)" = 8110
verifica "o processo roda com UID diferente de 0" "" \
  sh -c "[ \"\$(docker exec $C id -u)\" != 0 ]"
verifica "sistema de arquivos somente leitura" "opcao --read-only" \
  test "$(campo $C '{{.HostConfig.ReadonlyRootfs}}')" = true
verifica "todas as capabilities removidas" "opcao --cap-drop" \
  sh -c "docker inspect -f '{{.HostConfig.CapDrop}}' $C | grep -qiE 'ALL'"
verifica "no-new-privileges ligado" "opcao --security-opt" \
  sh -c "docker inspect -f '{{.HostConfig.SecurityOpt}}' $C | grep -q 'no-new-privileges'"
verifica "a API responde em localhost:8110" "veja docker logs $C" http_contem http://localhost:8110/ mensagem
verifica "/contador funciona mesmo com o disco somente leitura" \
  "a API grava em APP_DADOS; de a ela um lugar gravavel e temporario" http_ok http://localhost:8110/contador
verifica "e o container nao consegue escrever fora disso (ex: /app)" "" \
  sh -c "! docker exec $C touch /app/invasao"
resultado
