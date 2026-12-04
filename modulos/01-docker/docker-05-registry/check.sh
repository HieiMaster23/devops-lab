#!/usr/bin/env bash
source "$LAB_RAIZ/lib/checa.sh"
C=lab-registry
R=http://localhost:5000

verifica "o container $C esta rodando" "imagem oficial: registry:2" rodando $C
verifica "ele usa a imagem registry" "" sh -c "docker inspect -f '{{.Config.Image}}' $C | grep -q registry"
verifica "porta 5000 do host -> 5000 do container" "" test "$(porta_publicada $C 5000/tcp)" = 5000
volume_ok() {
  docker inspect -f '{{range .Mounts}}{{.Type}} {{.Name}} {{.Destination}}{{println}}{{end}}' $C \
    | grep -q '^volume lab-registry-dados /var/lib/registry$'
}
verifica "os dados do registry ficam no volume lab-registry-dados (em /var/lib/registry)" \
  "sem isso, apagar o container apaga todas as imagens dele" volume_ok
verifica "a API do registry responde em $R/v2/" "" http_ok $R/v2/
verifica "o repositorio lab/api aparece no catalogo" \
  "curl $R/v2/_catalog ; voce fez docker tag e docker push?" http_contem $R/v2/_catalog '"lab/api"'
verifica "lab/api tem a tag 1.0" "" http_contem $R/v2/lab/api/tags/list '"1.0"'
verifica "lab/api tem a tag estavel" \
  "uma imagem pode ter varias tags: docker tag de novo e push" http_contem $R/v2/lab/api/tags/list '"estavel"'

resultado
