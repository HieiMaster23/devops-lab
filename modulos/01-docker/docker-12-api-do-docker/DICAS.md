## Dica 1

O `curl` fala com socket Unix com `--unix-socket /var/run/docker.sock`. O
endereço depois é qualquer coisa com o caminho certo, por convenção
`http://localhost/<caminho>`. Comece por:

```
curl -s --unix-socket /var/run/docker.sock http://localhost/version | jq
```

A documentação da API está em docs.docker.com, seção "Docker Engine API".

## Dica 2

- imagens: `GET /images/json`
- criar: `POST /containers/create?name=<nome>`, com um corpo JSON
  (`-H "Content-Type: application/json" -d '{...}'`)
- iniciar: `POST /containers/<nome>/start`
- logs: `GET /containers/<nome>/logs?stdout=true&stderr=true`

## Dica 3

O corpo da criação:

```json
{
  "Image": "nginx:alpine",
  "Labels": {"criado-por": "curl"},
  "ExposedPorts": {"80/tcp": {}},
  "HostConfig": {"PortBindings": {"80/tcp": [{"HostPort": "8120"}]}}
}
```

A API não baixa imagem no create: se a `nginx:alpine` não existir, baixe
antes com `POST /images/create?fromImage=nginx&tag=alpine`.
