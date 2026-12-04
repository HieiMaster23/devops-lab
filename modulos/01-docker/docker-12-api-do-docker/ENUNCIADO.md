# Docker 12: A API do Docker

## Contexto

O comando `docker` é só um cliente. Quem faz o trabalho é o daemon
(`dockerd`), que expõe uma **API HTTP** num socket Unix,
`/var/run/docker.sock`. Tudo que a CLI faz, você pode fazer com `curl`. É
assim que funcionam as ferramentas que gerenciam containers (Portainer,
Traefik, o SDK do Python, runners de CI), e é por isso que dar acesso a
esse socket é dar acesso de root à máquina.

## Objetivo

Usando **só `curl` no socket** (e `jq` para ler o JSON), sem nenhum
comando `docker`:

1. Descubra a versão da API do daemon e quantas imagens existem, e
   preencha `respostas.env`.
2. Crie um container chamado `lab-via-api`, com a imagem `nginx:alpine`, o
   rótulo `criado-por=curl`, publicando a porta 8120 do host na 80 do
   container.
3. Inicie o container.
4. Leia os logs dele pela API.

O `docker` só pode ser usado no fim, para conferir.

## Perguntas para pensar

1. Que chamadas da API o `docker run` faz por baixo? (Você acabou de fazer
   algumas delas.)
2. Montar `/var/run/docker.sock` dentro de um container dá a ele que
   poder?
3. Qual a diferença entre "Docker in Docker" (um daemon dentro do
   container) e "Docker out of Docker" (o socket do host montado)? Qual
   este ambiente usa no Codespaces?
4. Como um programa em Python faria a mesma coisa?

## O que o checar confere

As duas respostas, e o container: nome, estado, imagem, rótulo, porta e
se responde.
