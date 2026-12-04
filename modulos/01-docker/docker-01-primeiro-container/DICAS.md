## Dica 1

Tudo começa com `docker run`. Rode `docker run --help` e procure as opções
para: dar nome ao container, rodar em segundo plano ("detached") e publicar
uma porta.

## Dica 2

As opções são `--name`, `-d` e `-p HOST:CONTAINER`. A imagem é escrita como
`nome:tag`, e a tag aqui é `alpine`.

Para os logs: `docker logs`. Para listar: `docker ps` (e uma opção dele
mostra também os parados).

## Dica 3

O formato é:

```
docker run -d --name <nome> -p <porta-host>:<porta-container> <imagem>:<tag>
```

Para parar e subir o mesmo container: `docker stop <nome>` e
`docker start <nome>`.
