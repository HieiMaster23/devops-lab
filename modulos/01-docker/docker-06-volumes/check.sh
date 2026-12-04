#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
montagem() { # montagem <container> <destino> -> "tipo nome origem rw"
  docker inspect -f "{{range .Mounts}}{{if eq .Destination \"$2\"}}{{.Type}} {{.Name}}|{{.Source}}|{{.RW}}{{end}}{{end}}" "$1" 2>/dev/null
}

echo "  Parte 1: lab-contador"
C=lab-contador
m_app=$(montagem $C /app)
m_data=$(montagem $C /data)
verifica "o container $C esta rodando" "imagem python:3.12-alpine, rodando python /app/app.py" rodando $C
verifica "porta 8081 do host -> 8000 do container" "" test "$(porta_publicada $C 8000/tcp)" = 8081
verifica "/app e um bind mount da pasta app/ deste exercicio" \
  "bind mount usa caminho do host: -v \"\$(pwd)/app\":/app" \
  test "${m_app%%|*}" = "bind " -a "$(echo "$m_app" | cut -d'|' -f2)" = "$LAB_PRATICA/app"
verifica "/app esta montado somente leitura" "acrescente :ro no fim do -v" test "${m_app##*|}" = false
verifica "/data e o volume nomeado lab-dados" "volume nomeado: -v lab-dados:/data" test "${m_data%%|*}" = "volume lab-dados"
verifica "a API responde em http://localhost:8081/contador" "" http_ok http://localhost:8081/contador
valor=$(docker run --rm -v lab-dados:/d alpine:3.20 cat /d/contador.txt 2>/dev/null || echo 0)
verifica "o contador no volume passou de 5 (agora: ${valor:-0})" \
  "chame /contador, apague o container (docker rm -f), crie de novo e chame mais" test "${valor:-0}" -gt 5

echo
echo "  Parte 2: lab-site"
S=lab-site
m_site=$(montagem $S /usr/share/nginx/html)
verifica "o container $S esta rodando" "nginx:alpine" rodando $S
verifica "porta 8082 do host -> 80 do container" "" test "$(porta_publicada $S 80/tcp)" = 8082
verifica "a pasta site/ esta montada em /usr/share/nginx/html" "" \
  test "$(echo "$m_site" | cut -d'|' -f2)" = "$LAB_PRATICA/site"
verifica "http://localhost:8082 devolve exatamente o seu site/index.html" \
  "crie site/index.html; nao precisa reiniciar o container" \
  sh -c "[ -s site/index.html ] && curl -fsS --max-time 5 http://localhost:8082/ | cmp -s - site/index.html"
resultado
