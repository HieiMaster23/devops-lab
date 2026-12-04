## Dica 1

Três partes: subir o registry (`docker run` com nome, porta e volume),
dar à imagem um nome que aponte para ele (`docker tag`) e enviar
(`docker push`).

## Dica 2

Volume nomeado no `docker run`: `-v <nome-do-volume>:<pasta-no-container>`.
O nome da imagem começa com o endereço do registry:
`docker tag lab/api:1.0 localhost:5000/lab/api:1.0`.

## Dica 3

```
docker run -d --name lab-registry -p 5000:5000 -v lab-registry-dados:/var/lib/registry registry:2
docker tag lab/api:1.0 localhost:5000/lab/api:1.0
docker push localhost:5000/lab/api:1.0
```

Repita tag e push para `estavel`. Para ver o que tem lá:
`curl localhost:5000/v2/_catalog`.
