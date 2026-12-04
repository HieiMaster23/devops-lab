# Docker 10: Recursos e resiliência

## Contexto

Num servidor com vários containers, um só que vaze memória pode derrubar
todos os outros (e o próprio servidor). E aplicação cai: por bug, por
falta de memória, por um erro raro. O que você controla é o que acontece
depois.

A sua API tem duas rotas para testar isso:

- `/crash` encerra o processo com erro;
- `/consumir?mb=N` aloca N MB de memória (e acumula a cada chamada).

## Objetivo

Rode um container `lab-resiliente` com a imagem `lab/api:1.0` que:

- responde em `localhost:8100`;
- pode usar no máximo **128 MB** de memória e **meia CPU**;
- tem uma **política de reinício** que o traz de volta quando o processo
  morre por erro;
- tem um **healthcheck** (definido no `docker run`, não no Dockerfile)
  chamando `/health`.

Depois, faça os experimentos:

1. Chame `/crash` e acompanhe com `docker ps` e `docker inspect`.
2. Em outro terminal, rode `docker events --filter container=lab-resiliente`.
   No primeiro, chame `/consumir?mb=60` duas vezes. O que aparece nos
   eventos?
3. Rode `docker stats lab-resiliente` e chame `/consumir?mb=30` algumas
   vezes, olhando a coluna de memória.

O checar chama o `/crash` por você e confere se o container volta sozinho.

## Perguntas para pensar

1. `no`, `on-failure`, `always` e `unless-stopped`: qual a diferença? Qual
   escolheu e por quê?
2. O que o kernel faz quando o container passa de 128 MB? Quem decide
   matar, o Docker ou o Linux?
3. O que acontece quando o processo tenta usar mais de meia CPU? Morre
   também?
4. O container ficou `unhealthy`. O Docker reinicia ele sozinho?
5. Depois do reinício, por que `/consumir` mostra o total zerado?

## O que o checar confere

Imagem, porta, limites de memória e CPU, política de reinício,
healthcheck saudável e o teste de derrubar e voltar.
