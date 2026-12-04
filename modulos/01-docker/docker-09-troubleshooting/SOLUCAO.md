# Solução: Docker 09

## Os quatro problemas

### 1. `APP_MODO: prod`

- **Sintoma:** a api fica em "Restarting"; o proxy fica em "Created" e nunca inicia
  ("dependency failed to start").
- **Comando:** `docker compose logs api` mostra
  `ERRO: APP_MODO='prod' e invalido. Use 'dev' ou 'producao'.`
- **Correção:** `APP_MODO: producao`.

### 2. Healthcheck com `curl`

- **Sintoma:** a api agora fica de pé, mas `unhealthy`; o proxy continua
  sem subir, porque espera `service_healthy`.
- **Comando:** `docker inspect --format '{{json .State.Health}}' lab09-api-1`
  mostra `exec: "curl": executable file not found in $PATH`.
  `docker compose exec api which curl wget` confirma: só tem `wget`
  (vem do BusyBox, no Alpine).
- **Correção:** `test: ["CMD", "wget", "-qO-", "http://localhost:8000/health"]`.
  (Outra opção: instalar o curl na imagem; mais peso por nada.)

### 3. `proxy_pass http://backend:8000`

- **Sintoma:** o proxy é criado e entra em loop de restart.
- **Comando:** `docker compose logs proxy` mostra
  `host not found in upstream "backend"`.
- **Correção:** `proxy_pass http://api:8000;`. Na rede do Compose, o nome
  de DNS é o **nome do serviço** (`api`). O Nginx resolve os nomes do
  `proxy_pass` quando sobe; se não resolve, ele nem inicia.

### 4. `ports: "8091:80"`

- **Sintoma:** tudo "running" e healthy, `localhost:8090` funciona, mas
  `curl localhost:8091` dá "Connection reset" ou "Empty reply".
- **Comando:** `docker compose logs api` diz `escutando na porta 8000`;
  `docker compose port api 80` mostra a ligação para a 80, onde ninguém
  escuta. `docker compose exec api netstat -tln` confirma a 8000.
- **Correção:** `"8091:8000"`.

Repare que o problema 4 não aparece no proxy: o proxy fala com a api pela
rede interna, direto na 8000, e o mapeamento de portas só vale para quem
vem de fora.

## compose.yaml corrigido

```yaml
name: lab09

services:
  api:
    build: ./api
    environment:
      APP_MENSAGEM: "api de pagamentos"
      APP_MODO: producao
    ports:
      - "8091:8000"
    healthcheck:
      test: ["CMD", "wget", "-qO-", "http://localhost:8000/health"]
      interval: 5s
      timeout: 3s
      retries: 3
    restart: unless-stopped

  proxy:
    image: nginx:alpine
    ports:
      - "8090:80"
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro
    depends_on:
      api:
        condition: service_healthy
    restart: unless-stopped
```

## Respostas às perguntas

1. **Loop de restart:** o processo principal sai com erro, a política
   `restart: unless-stopped` sobe de novo, ele sai de novo... O Docker
   espera cada vez mais entre as tentativas. O motivo está no **log**: ele
   sobrevive entre as reinicializações porque é o mesmo container.
   `docker inspect -f '{{.State.ExitCode}} {{.RestartCount}}'` também ajuda:
   código 2 aqui é o `sys.exit(2)` da aplicação.
2. **O proxy é criado mas nunca iniciado** porque depende de `service_healthy`, e a api
   nunca fica healthy. O Compose desiste e mostra "dependency failed to
   start". Um erro no serviço de baixo aparece como erro no de cima: sempre
   investigue a dependência primeiro.
3. **Running não é funcionando.** Running só diz que o processo existe. Pode
   estar travado, escutando na porta errada ou devolvendo erro 500. É por
   isso que existem healthchecks, e é por isso que o problema 4 passou
   despercebido.
4. **Healthcheck quebrado:** o `.State.Health.Log` guarda as últimas
   execuções, com código de saída e saída de texto. Um healthcheck também
   pode mentir para o outro lado: um teste que sempre passa esconde
   problemas. Teste sempre o comando na mão com `docker compose exec`.

## Comandos que valem ouro

```bash
docker compose ps -a
docker compose logs --tail 50 <servico>
docker inspect --format '{{json .State}}' <container> | jq
docker compose exec <servico> sh
docker compose port <servico> <porta>
docker events               # tudo que o daemon faz, ao vivo
```

Para limpar: `lab limpar docker-09`.
