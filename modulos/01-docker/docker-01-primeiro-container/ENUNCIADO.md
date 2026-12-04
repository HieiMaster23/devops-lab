# Docker 01: Primeiro container de verdade

## Contexto

Pediram para você subir um servidor web rápido para um teste. Nada de
instalar Nginx na máquina: a ideia é rodar dentro de um container, que
você consegue apagar depois sem deixar sujeira.

## Objetivo

Deixe rodando um container que:

- se chama `lab-web`;
- usa a imagem oficial do Nginx na variante `alpine`;
- roda em segundo plano (o terminal fica livre);
- responde em `http://localhost:8080` (porta 8080 do host ligada à porta 80
  do container).

Depois, sem parar o container:

1. veja os logs dele e encontre a linha do acesso que você fez com `curl`;
2. liste os containers que estão rodando e os que já pararam;
3. pare o container, confirme que `curl localhost:8080` falha e suba ele de
   novo **sem criar outro** (o checar confere que é o mesmo container).

## Perguntas para pensar

1. O que acontece se você rodar sem a opção de segundo plano? Por que o
   terminal fica "preso"?
2. Em `8080:80`, qual número é do host e qual é do container? O que
   aconteceria com `80:8080`?
3. Qual a diferença entre `docker stop` + `docker start` e `docker rm` +
   `docker run`? O que se perde em cada caso?
4. Se você rodar o mesmo `docker run` duas vezes, por que dá erro?

## O que o checar confere

- existe um container `lab-web` e ele está rodando;
- a imagem é `nginx:alpine`;
- a porta 8080 do host aponta para a 80 do container;
- `http://localhost:8080` responde com a página do Nginx;
- o container já foi reiniciado pelo menos uma vez (parar e subir de novo).
