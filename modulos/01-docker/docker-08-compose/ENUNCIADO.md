# Docker 08: Compose

## Contexto

Nos exercícios anteriores você subiu cada peça com um `docker run`
comprido. Imagine passar isso para outra pessoa, ou lembrar daqui a um
mês. O Compose descreve o ambiente inteiro num arquivo YAML: serviços,
redes, volumes e a ordem de subida. Um `docker compose up` sobe tudo.

## Objetivo

Na sua pasta já existe `api/app.py`. Crie:

- `api/Dockerfile` (pode copiar o seu do exercício 03);
- `nginx/default.conf`: um proxy reverso que manda tudo para a api;
- `.env` com a variável `MENSAGEM=` e um texto seu;
- `compose.yaml` com:
  - nome de projeto `lab08`;
  - serviço **`api`**: construído a partir de `./api`, recebendo
    `APP_MENSAGEM` com o valor de `MENSAGEM` do `.env`, com um
    **healthcheck** em `/health`, um volume nomeado `dados` em `/data`, e
    **sem** publicar porta;
  - serviço **`proxy`**: `nginx:alpine`, publicando `8088:80`, com o seu
    `default.conf` montado em `/etc/nginx/conf.d/default.conf`, e que só
    sobe **depois que a api estiver saudável**.

Suba com `docker compose up -d --build` e teste `curl localhost:8088` e
`curl localhost:8088/contador`.

## Perguntas para pensar

1. Você não criou rede nenhuma. Como o proxy acha a api pelo nome?
2. `depends_on` sozinho espera a api estar pronta? Qual a diferença para
   `condition: service_healthy`?
3. Qual a diferença entre `docker compose down` e `docker compose down -v`?
4. Você mudou o `app.py`. `docker compose up -d` pega a mudança? E
   `docker compose restart`?
5. Por que o volume se chama `lab08_dados` e não `dados`?

## O que o checar confere

O arquivo e se ele é válido, o nome do projeto, os dois serviços
rodando, o healthcheck, as portas, a ordem de subida, a mensagem do `.env`
chegando pela cadeia proxy → api, e o volume.
