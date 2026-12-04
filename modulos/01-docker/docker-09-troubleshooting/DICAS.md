## Dica 1

`docker compose ps -a` mostra o estado de cada serviço, inclusive os que
morreram. `docker compose logs api` mostra por que morreu. Depois de cada
correção, `docker compose up -d --build` de novo.

## Dica 2

Os quatro problemas estão em: uma variável de ambiente da api, um
mapeamento de portas, o teste do healthcheck e o `proxy_pass` do Nginx.

Para o healthcheck: `docker inspect --format '{{json .State.Health}}' lab09-api-1`
mostra a saída de cada tentativa.

## Dica 3

- Leia o docstring no topo do `app.py`: quais valores `APP_MODO` aceita, e
  em qual porta ela escuta?
- `docker compose exec api which curl wget`: qual existe na imagem?
- O `proxy_pass` aponta para um nome. Esse nome existe na rede do
  projeto? Quais nomes existem?
