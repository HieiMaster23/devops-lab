## Dica 1

Estrutura de um `compose.yaml`: chaves no topo `name:`, `services:` e
`volumes:`. Cada serviço tem `image:` ou `build:`, e pode ter
`environment:`, `ports:`, `volumes:`, `healthcheck:` e `depends_on:`.
O Compose lê o `.env` da mesma pasta sozinho; você usa os valores com
`${MENSAGEM}`.

## Dica 2

O Nginx como proxy precisa de um bloco `server` que escuta na 80 e tem
`location / { proxy_pass http://api:8000; }`.

Healthcheck: `test: ["CMD", "wget", "-qO-", "http://localhost:8000/health"]`,
mais `interval`, `timeout` e `retries`.

## Dica 3

```yaml
name: lab08
services:
  api:
    build: ./api
    environment:
      APP_MENSAGEM: ${MENSAGEM}
    healthcheck: ...
    volumes:
      - dados:/data
  proxy:
    image: nginx:alpine
    ports: ["8088:80"]
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      api:
        condition: service_healthy
volumes:
  dados:
```

Falta o healthcheck. E veja o resultado com `docker compose ps`.
