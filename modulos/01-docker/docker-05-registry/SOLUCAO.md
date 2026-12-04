# Solução: Docker 05

## Os comandos

```bash
# 1. o registry
docker run -d --name lab-registry -p 5000:5000 \
  -v lab-registry-dados:/var/lib/registry registry:2

# 2 e 3. tags e push
docker tag lab/api:1.0 localhost:5000/lab/api:1.0
docker tag lab/api:1.0 localhost:5000/lab/api:estavel
docker push localhost:5000/lab/api:1.0
docker push localhost:5000/lab/api:estavel

# conferindo pela API do registry
curl localhost:5000/v2/_catalog
curl localhost:5000/v2/lab/api/tags/list

# 4. apaga as cópias locais e baixa de volta
docker rmi localhost:5000/lab/api:1.0 localhost:5000/lab/api:estavel
docker pull localhost:5000/lab/api:1.0

# 5. bônus: o volume guarda as imagens
docker rm -f lab-registry
docker run -d --name lab-registry -p 5000:5000 \
  -v lab-registry-dados:/var/lib/registry registry:2
curl localhost:5000/v2/_catalog       # lab/api continua lá
```

## Como funciona

**O nome de uma imagem tem quatro partes:** `registry/caminho:tag`.
`localhost:5000/lab/api:1.0` é registry `localhost:5000`, caminho
`lab/api`, tag `1.0`. Quando não há registry no nome (`nginx:alpine`), o
Docker completa com `docker.io/library/`. Por isso `docker tag` é o que
"aponta" a imagem para um registry: ele só cria outro nome para a mesma
imagem.

**`docker push`** manda as camadas que o registry ainda não tem. Se você
fizer push da tag `estavel` logo depois da `1.0`, ele responde
"Layer already exists" para todas: nada é enviado de novo.

**O registry é só uma API HTTP.** O `docker push` e o `docker pull` falam
com ela; o `curl` também. `/v2/_catalog` lista os repositórios;
`/v2/<repo>/tags/list`, as tags.

## Respostas às perguntas

1. **Pelo nome**: a parte antes da primeira `/`, se tiver ponto ou porta, é
   o registry (veja acima).
2. **Não ocupa o dobro.** `docker images` mostra o mesmo IMAGE ID para as
   tags: são dois nomes para o mesmo conteúdo. Tag é como um link.
3. **Tag é mutável.** Um push de outra imagem como `1.0` move a tag, e quem
   fizer pull depois recebe a nova, sem aviso. O **digest**
   (`sha256:...`, aparece no fim do push) é o hash do conteúdo e nunca
   muda. Em produção, fixar por digest (`lab/api@sha256:...`) garante que
   é exatamente aquela imagem. Por isso muitos times nunca reaproveitam
   tags de versão e usam o hash do commit como tag.
4. **`localhost` é exceção.** O Docker exige HTTPS de qualquer registry,
   exceto `127.0.0.0/8`. Com o IP da máquina, o push falharia com
   "server gave HTTP response to HTTPS client". Para liberar, você teria que
   listar o endereço em `insecure-registries` no `/etc/docker/daemon.json`,
   ou, o certo, colocar um certificado TLS no registry.

## Indo além

- Registries de verdade têm autenticação. Com o `registry:2` dá para usar
  um arquivo `htpasswd`. Login: `docker login localhost:5000`.
- No GitHub, o GHCR (`ghcr.io/<usuario>/<imagem>`) é grátis para
  repositórios públicos e é o que você vai usar no GitHub Actions.
- `docker buildx imagetools inspect localhost:5000/lab/api:1.0` mostra o
  manifesto e o digest.

Para limpar (apaga também o volume e as imagens publicadas):
`lab limpar docker-05`.
