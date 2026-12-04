#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
C=lab-web

verifica "existe um container chamado $C" \
  "crie com docker run e a opcao --name" existe_container $C
verifica "o container esta rodando" \
  "veja o estado com: docker ps -a" rodando $C
verifica "a imagem e nginx:alpine" \
  "a imagem e o ultimo argumento do docker run: nome:tag" imagem_do_container_e $C nginx:alpine
verifica "a porta 8080 do host aponta para a 80 do container" \
  "confira com: docker port $C" test "$(porta_publicada $C 80/tcp)" = 8080
verifica "http://localhost:8080 responde com o Nginx" \
  "teste com: curl -i localhost:8080" http_contem http://localhost:8080 nginx

# Reiniciado: o ultimo start aconteceu pelo menos 3 s depois da criacao.
reiniciado() {
  local criado iniciado
  criado=$(date -d "$(campo $C '{{.Created}}')" +%s)
  iniciado=$(date -d "$(campo $C '{{.State.StartedAt}}')" +%s)
  [ $((iniciado - criado)) -ge 3 ]
}
verifica "o container foi parado e iniciado de novo (o mesmo, nao um novo)" \
  "use docker stop e docker start, sem docker rm" reiniciado

resultado
