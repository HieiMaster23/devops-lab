#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
C=lab-resiliente

verifica "o container $C esta rodando" "" rodando $C
verifica "usa a imagem lab/api:1.0 (do exercicio 03)" "" imagem_do_container_e $C lab/api:1.0
verifica "porta 8100 do host -> 8000" "" test "$(porta_publicada $C 8000/tcp)" = 8100
verifica "limite de memoria de 128 MB" "opcao --memory" test "$(campo $C '{{.HostConfig.Memory}}')" = 134217728
verifica "limite de meia CPU" "opcao --cpus" test "$(campo $C '{{.HostConfig.NanoCpus}}')" = 500000000
pol=$(campo $C '{{.HostConfig.RestartPolicy.Name}}')
verifica "tem politica de reinicio (agora: ${pol:-nenhuma})" \
  "opcao --restart; pense em qual faz sentido para uma API" \
  sh -c "case '$pol' in unless-stopped|always|on-failure) exit 0;; *) exit 1;; esac"
verifica "tem healthcheck e esta healthy" "opcoes --health-cmd e --health-interval" saudavel $C

# O teste de verdade: derrubar e ver voltar sozinho.
antes=$(campo $C '{{.RestartCount}}')
if rodando $C && http_ok http://localhost:8100/health; then
  echo "  ... chamando /crash e esperando o container voltar sozinho"
  curl -s --max-time 3 http://localhost:8100/crash >/dev/null || true
  espera 20 sh -c "[ \$(docker inspect -f '{{.RestartCount}}' $C) -gt ${antes:-0} ]"
  espera 20 http_ok http://localhost:8100/health
fi
verifica "depois de /crash, o Docker reiniciou o container sozinho" \
  "qual politica de restart reinicia quando o processo sai com erro?" \
  test "$(campo $C '{{.RestartCount}}')" -gt "${antes:-0}"
verifica "e a API voltou a responder" "" http_ok http://localhost:8100/health
resultado
