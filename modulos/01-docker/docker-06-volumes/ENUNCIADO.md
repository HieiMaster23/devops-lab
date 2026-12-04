# Docker 06: Volumes e bind mounts

## Contexto

Container é descartável: apagou, perdeu tudo que ele escreveu. Só que a
API do exercício 03 tem um contador (`/contador`) que grava num arquivo em
`/data`, e esse número não pode zerar a cada deploy. E, no dia a dia de
desenvolvimento, você quer editar um arquivo e ver a mudança sem
reconstruir a imagem.

São os dois tipos de montagem que você mais vai usar:

- **volume nomeado**: o Docker guarda e gerencia; serve para dados;
- **bind mount**: uma pasta sua aparece dentro do container; serve para
  código e configuração.

## Objetivo

### Parte 1: dados que sobrevivem

Rode um container `lab-contador` que:

- usa a imagem `python:3.12-alpine` (não a sua imagem: o código vem por
  montagem);
- monta a pasta `app/` deste exercício em `/app`, **somente leitura**;
- monta um volume nomeado `lab-dados` em `/data`;
- roda `python /app/app.py` e responde em `localhost:8081` (a API escuta
  na 8000).

Chame `curl localhost:8081/contador` algumas vezes, **apague o container**,
crie de novo com o mesmo comando, e chame mais vezes. O contador deve
continuar de onde parou e passar de 5.

### Parte 2: editar sem reconstruir

Rode um container `lab-site` com `nginx:alpine`, publicando a porta 8082,
com a sua pasta `site/` montada em `/usr/share/nginx/html`. Crie um
`site/index.html` qualquer e veja em `localhost:8082`. Edite o arquivo e
recarregue: a mudança aparece sem reiniciar nada.

## Perguntas para pensar

1. Onde o Docker guarda de verdade os arquivos do volume `lab-dados`?
2. O que acontece com o volume quando você faz `docker rm -f lab-contador`?
   E com `docker rm -f -v`?
3. Por que montar o código como somente leitura?
4. Volume nomeado ou bind mount para o banco de dados de produção? E para
   o código em desenvolvimento? Por quê?
5. Se a imagem já tem arquivos em `/usr/share/nginx/html`, o que acontece
   com eles quando você monta a sua pasta por cima?

## O que o checar confere

Os dois containers, as portas, cada montagem (tipo, origem e se é
somente leitura), o valor do contador gravado no volume e se o Nginx
devolve exatamente o seu `index.html`.
