## Dica 1

Três comandos resolvem quase toda investigação: um que mostra a
configuração completa do container em JSON, um que mostra o que ele
escreveu na saída, e um que roda um comando lá dentro.

## Dica 2

- `docker inspect lab-misterio`: tudo sobre o container (IP, variáveis,
  imagem, montagens). É um JSON grande; use `| less` ou `| grep`.
- `docker logs lab-misterio`: a aplicação diz a porta quando sobe.
- `docker exec lab-misterio <comando>`: roda um comando lá dentro.

## Dica 3

O `inspect` aceita um filtro com `-f`, no formato de templates do Go:

```
docker inspect -f '{{.Config.Env}}' lab-misterio
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' lab-misterio
```

Para o arquivo: `docker exec lab-misterio cat /tmp/segredo.txt`.
