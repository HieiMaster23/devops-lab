## Dica 1

Um Dockerfile é uma receita lida de cima para baixo. As instruções que
você precisa aqui: `FROM`, `WORKDIR`, `COPY`, `ENV`, `EXPOSE` e `CMD`.
Construa com `docker build`, que precisa de um nome (`-t`) e da pasta de
contexto (`.`).

## Dica 2

As imagens oficiais do Python têm tags como `3.12`, `3.12-slim` e
`3.12-alpine`. Compare o tamanho: `docker images python`.

O `.dockerignore` funciona como um `.gitignore`: um padrão por linha.

## Dica 3

Esqueleto (complete os `...`):

```dockerfile
FROM python:...
WORKDIR ...
COPY ... .
ENV ...=...
EXPOSE ...
CMD ["...", "..."]
```

E para construir: `docker build -t lab/api:1.0 .`
