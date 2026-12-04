# Módulo 1: Docker

Segue a ordem do módulo de Docker do curso: containers, imagens, registry,
volumes, redes, Compose, troubleshooting, recursos e resiliência, segurança
e a API do Docker.

| Exercício | Assunto | Porta usada |
|-----------|---------|-------------|
| docker-01 | Primeiro container: rodar, publicar porta, ver logs | 8080 |
| docker-02 | Investigação: inspect, exec, logs, variáveis | (sorteada) |
| docker-03 | Seu primeiro Dockerfile e o .dockerignore | (sorteada) |
| docker-04 | Multi-stage build: de 400 MB para menos de 25 MB | (sorteada) |
| docker-05 | Registry próprio: tag, push e pull | 5000 |
| docker-06 | Volumes e bind mounts: dados que sobrevivem | 8081, 8082 |
| docker-07 | Redes: DNS entre containers e isolamento | nenhuma |
| docker-08 | Compose: proxy + API + volume + healthcheck | 8088 |
| docker-09 | Troubleshooting: um ambiente quebrado de propósito | 8090, 8091 |
| docker-10 | Limites de CPU e memória, restart e healthcheck | 8100 |
| docker-11 | Segurança: não-root, read-only, capabilities | 8110 |
| docker-12 | A API do Docker pelo socket, sem a CLI | 8120 |

Os exercícios 05, 07 e 10 reaproveitam a imagem `lab/api:1.0` que você
constrói no 03. Faça na ordem.

## Como cada exercício funciona

1. `lab comecar docker-NN` cria a sua pasta em `pratica/01-docker/...`
   e mostra o enunciado: um problema pequeno e real, o objetivo e
   perguntas para pensar.
2. Você escreve os comandos e arquivos. Anote os comandos que usou num
   `NOTAS.md` na sua pasta: no fim do módulo isso vira sua colinha.
3. `lab checar docker-NN` confere o resultado (containers, imagens,
   respostas) e diz o que falta.
4. Travou? `lab dica docker-NN` mostra uma dica por vez, da mais vaga
   para a mais direta.
5. Passou? Leia `lab solucao docker-NN`. Ela explica cada flag e
   responde às perguntas do enunciado. É ali que está a maior parte do
   aprendizado.

## Docker in Docker

Este próprio ambiente é um caso do tópico "Docker in Docker" do curso: no
Codespaces, o daemon do Docker roda **dentro** do container do
Codespaces (veja `.devcontainer/devcontainer.json`). Por isso `localhost`
e os caminhos de pasta funcionam igual a uma máquina comum.
