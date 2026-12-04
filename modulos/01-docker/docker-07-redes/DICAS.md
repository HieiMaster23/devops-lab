## Dica 1

Redes têm comandos próprios: `docker network create`, `ls`, `inspect`. Para
pôr um container numa rede ao criar: opção `--network` do `docker run`.

## Dica 2

O alpine sai na hora se não tiver o que fazer. Por isso o `sleep infinity`
depois do nome da imagem. Para testar: `docker exec lab-cliente wget ...`
(o alpine tem `wget`, não tem `curl`).

## Dica 3

```
docker network create lab-rede
docker run -d --name lab-api --network lab-rede lab/api:1.0
docker run -d --name lab-cliente --network lab-rede alpine:3.20 sleep infinity
docker run -d --name lab-intruso alpine:3.20 sleep infinity
docker exec lab-cliente wget -qO- http://lab-api:8000/
```
