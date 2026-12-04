## Dica 1

Tudo isso são opções do `docker run`. Procure em `docker run --help` por
`memory`, `cpus`, `restart` e `health`.

## Dica 2

- memória: `--memory 128m`
- CPU: `--cpus 0.5`
- reinício: `--restart <politica>` (as políticas estão na pergunta 1)
- healthcheck: `--health-cmd "<comando>"`, `--health-interval 5s`,
  `--health-retries 3`

A imagem é Alpine: tem `wget`, não tem `curl`.

## Dica 3

```
docker run -d --name lab-resiliente -p 8100:8000 \
  --memory 128m --cpus 0.5 --restart unless-stopped \
  --health-cmd "wget -qO- http://localhost:8000/health || exit 1" \
  --health-interval 5s --health-retries 3 \
  lab/api:1.0
```
