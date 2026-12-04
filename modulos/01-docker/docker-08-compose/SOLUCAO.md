# Solução: Docker 08

## compose.yaml

```yaml
name: lab08

services:
  api:
    build: ./api
    environment:
      APP_MENSAGEM: ${MENSAGEM}
      APP_MODO: producao
    volumes:
      - dados:/data
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://localhost:8000/health"]
      interval: 5s
      timeout: 3s
      retries: 5
      start_period: 5s
    restart: unless-stopped

  proxy:
    image: nginx:alpine
    ports:
      - "8088:80"
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      api:
        condition: service_healthy
    restart: unless-stopped

volumes:
  dados:
```

## nginx/default.conf

```nginx
server {
    listen 80;

    location / {
        proxy_pass http://api:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
```

## .env

```
MENSAGEM=ola pelo compose
```

## api/Dockerfile

O mesmo do exercício 03.

## Comandos do dia a dia

```bash
docker compose up -d --build   # constrói o que mudou e sobe em segundo plano
docker compose ps              # estado, saúde e portas
docker compose logs -f api     # logs de um serviço
docker compose exec api sh     # shell dentro do serviço
docker compose config          # o arquivo final, com as variáveis resolvidas
docker compose down            # para e remove containers e rede
```

## Linha por linha

- `name: lab08`: o nome do projeto. Sem ele, o Compose usa o nome da pasta.
  Ele vira prefixo de tudo: containers `lab08-api-1`, rede
  `lab08_default`, volume `lab08_dados`.
- `build: ./api`: constrói a imagem a partir dessa pasta (contexto) e do
  `Dockerfile` dela.
- `${MENSAGEM}`: substituído pelo valor do `.env` (ou de uma variável do
  seu shell, que tem prioridade) **quando o Compose lê o arquivo**. Confira
  com `docker compose config`.
- `healthcheck`: o Docker roda o `test` dentro do container a cada
  `interval`. Depois de `retries` falhas seguidas, marca `unhealthy`. O
  `start_period` é uma tolerância inicial em que falhas não contam. A forma
  `["CMD", ...]` executa direto, sem shell; `["CMD-SHELL", "..."]` passa
  por `sh -c`.
- `depends_on` com `condition: service_healthy`: o proxy só é criado quando
  a api está `healthy`.
- `volumes: dados:` no fim: declara o volume nomeado que a api usa.

## Respostas às perguntas

1. **O Compose cria uma rede** `lab08_default` e põe todos os serviços
   nela, com o nome do serviço como nome de DNS. É o exercício 07 feito
   automaticamente.
2. **`depends_on` simples só garante a ordem de criação**: o proxy sobe
   assim que o container da api *iniciou*, não quando a API está pronta
   para responder. Com `service_healthy`, o Compose espera o healthcheck
   passar. Aqui faria pouca diferença, mas com um banco que leva 20 s para
   aceitar conexões, a aplicação quebraria no começo.
3. **`down`** remove containers e redes, e mantém volumes nomeados.
   **`down -v`** remove os volumes também: o contador zera. Cuidado com o
   `-v` em qualquer projeto que tenha banco.
4. **`up -d` sozinho não reconstrói a imagem** se ela já existe; precisa do
   `--build` (ou `docker compose build`). `restart` só reinicia o mesmo
   container, com a mesma imagem. O `up -d` recria um serviço quando a
   **configuração** dele no YAML muda.
5. **Prefixo do projeto**, para dois projetos com um volume `dados` não se
   misturarem.

## Indo além

- `docker compose watch` (com uma seção `develop:` no serviço) sincroniza
  arquivos ou reconstrói sozinho quando você salva.
- `profiles:` deixa serviços opcionais, como uma stack de monitoramento,
  fora do `up` padrão.
- Escalar: `docker compose up -d --scale api=3`. O Nginx resolve `api`
  para os três IPs. (Bom tema para pesquisar: por que ele não balanceia
  direito sem um `resolver`?)

Para limpar (apaga o volume também): `lab limpar docker-08`.
