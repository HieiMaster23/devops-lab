## Dica 1

As duas montagens usam a mesma opção `-v ORIGEM:DESTINO[:ro]` (ou a forma
mais explícita `--mount`). A diferença está na origem: um **nome** cria ou
usa um volume; um **caminho absoluto** monta uma pasta do host.

## Dica 2

Caminho absoluto da pasta atual: `$(pwd)`. Então `-v "$(pwd)/app":/app:ro`.
O comando que o container roda vem depois do nome da imagem:
`docker run ... python:3.12-alpine python /app/app.py`.

## Dica 3

```
docker run -d --name lab-contador -p 8081:8000 \
  -v "$(pwd)/app":/app:ro -v lab-dados:/data \
  python:3.12-alpine python /app/app.py
```

Para ver o conteúdo do volume sem a API:
`docker run --rm -v lab-dados:/d alpine cat /d/contador.txt`
