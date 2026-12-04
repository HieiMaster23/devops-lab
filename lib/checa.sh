# shellcheck shell=bash
# lib/checa.sh: funcoes usadas pelos check.sh dos exercicios.
#
# Cada check.sh faz "source" deste arquivo e chama "verifica" varias vezes.
# Vale ler: cada funcao aqui e um comando Docker que voce tambem pode usar
# na mao para investigar (docker inspect, docker exec, curl...).

_ok=0
_falhas=0

# verifica "o que esta sendo checado" "dica se falhar" comando [args...]
# Roda o comando em silencio. Codigo de saida 0 = passou.
verifica() {
  local desc="$1" dica="$2"
  shift 2
  if "$@" >/dev/null 2>&1; then
    printf '  \033[32m✓\033[0m %s\n' "$desc"
    _ok=$((_ok + 1))
  else
    printf '  \033[31m✗\033[0m %s\n' "$desc"
    [ -n "$dica" ] && printf '      \033[2m→ %s\033[0m\n' "$dica"
    _falhas=$((_falhas + 1))
  fi
}

# Le um campo do docker inspect. Ex: campo lab-web '{{.State.Status}}'
campo() { docker inspect -f "$2" "$1" 2>/dev/null; }

existe_container() { docker container inspect "$1" >/dev/null 2>&1; }
rodando()          { [ "$(campo "$1" '{{.State.Running}}')" = "true" ]; }
saudavel()         { [ "$(campo "$1" '{{if .State.Health}}{{.State.Health.Status}}{{end}}')" = "healthy" ]; }
existe_imagem()    { docker image inspect "$1" >/dev/null 2>&1; }
existe_volume()    { docker volume inspect "$1" >/dev/null 2>&1; }
existe_rede()      { docker network inspect "$1" >/dev/null 2>&1; }

# A imagem do container termina com o nome dado? (aceita docker.io/library/...)
imagem_do_container_e() {
  local img
  img="$(campo "$1" '{{.Config.Image}}')"
  case "$img" in
    "$2" | */"$2" | "$2":* | */"$2":*) return 0 ;;
  esac
  return 1
}

# Porta do host publicada para uma porta do container. Ex: porta_publicada lab-web 80/tcp
porta_publicada() {
  campo "$1" "{{with index .NetworkSettings.Ports \"$2\"}}{{(index . 0).HostPort}}{{end}}"
}

sem_portas_publicadas() {
  [ -z "$(campo "$1" '{{range $p, $b := .NetworkSettings.Ports}}{{if $b}}{{$p}} {{end}}{{end}}')" ]
}

# Espera ate N segundos por um comando dar certo.
espera() {
  local seg="$1"
  shift
  for _ in $(seq 1 "$seg"); do
    "$@" >/dev/null 2>&1 && return 0
    sleep 1
  done
  return 1
}

http_ok()      { curl -fsS --max-time 5 "$1" >/dev/null; }
http_contem()  { curl -fsS --max-time 5 "$1" | grep -q -- "$2"; }

# Arquivo existe e tem texto alem do que veio no modelo (linhas sem "TODO").
arquivo_preenchido() {
  [ -f "$1" ] && [ "$(grep -v -e '^\s*$' -e 'TODO' -e '^#' "$1" | wc -l)" -ge "${2:-1}" ]
}

# Mostra o placar e devolve 0 se tudo passou.
resultado() {
  echo
  if [ "$_falhas" -eq 0 ]; then
    printf '  \033[32mTudo certo: %d de %d.\033[0m\n' "$_ok" "$_ok"
    return 0
  fi
  printf '  \033[33m%d de %d passaram.\033[0m Ajuste o que falhou e rode de novo.\n' \
    "$_ok" "$((_ok + _falhas))"
  printf '  Travou? \033[1mlab dica %s\033[0m\n' "${LAB_ID:-<exercicio>}"
  return 1
}
