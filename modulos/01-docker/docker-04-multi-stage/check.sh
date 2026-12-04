#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
ING=lab/api-go:ingenua
ENX=lab/api-go:enxuta
mb() { echo $(( $(docker image inspect -f '{{.Size}}' "$1" 2>/dev/null || echo 0) / 1024 / 1024 )); }

verifica "existe Dockerfile.ingenua" "" test -f Dockerfile.ingenua
verifica "existe Dockerfile (o multi-stage)" "" test -f Dockerfile
verifica "o Dockerfile tem mais de um FROM (multi-stage)" \
  "uma etapa compila, outra so recebe o binario" \
  test "$(grep -ciE '^\s*FROM ' Dockerfile 2>/dev/null)" -ge 2
verifica "existe a imagem $ING" "docker build -f Dockerfile.ingenua -t $ING ." existe_imagem $ING
verifica "existe a imagem $ENX" "" existe_imagem $ENX
verifica "a ingenua e grande (mais de 200 MB), como esperado" \
  "a ingenua roda direto na imagem golang, com o compilador junto" test "$(mb $ING)" -gt 200
verifica "a enxuta tem menos de 25 MB (agora: $(mb $ENX) MB)" \
  "a etapa final nao precisa do Go instalado; veja a dica 3" test "$(mb $ENX)" -lt 25
nao_root() {
  local u
  u=$(docker image inspect -f '{{.Config.User}}' $ENX)
  [ -n "$u" ] && [ "$u" != root ] && [ "${u%%:*}" != 0 ]
}
verifica "a enxuta roda com usuario sem privilegio (USER)" \
  "em imagem scratch nao existe /etc/passwd: use um numero, ex. USER 65532" nao_root

docker rm -f lab-check-04 >/dev/null 2>&1
if docker run -d --name lab-check-04 -p 127.0.0.1::8080 $ENX >/dev/null 2>&1; then
  porta=$(porta_publicada lab-check-04 8080/tcp)
  espera 10 http_ok "http://127.0.0.1:$porta/health"
fi
verifica "um container da enxuta sobe e responde" \
  "rode voce mesmo: docker run --rm -p 8080:8080 $ENX ; e veja docker logs" \
  http_contem "http://127.0.0.1:${porta:-0}/" '"linguagem":"go"'
docker rm -f lab-check-04 >/dev/null 2>&1

echo
echo "  Tamanhos: ingenua $(mb $ING) MB, enxuta $(mb $ENX) MB"
resultado
