# Solução: Docker 12

```bash
S=/var/run/docker.sock

# 1. respostas
curl -s --unix-socket $S http://localhost/version | jq -r .ApiVersion
curl -s --unix-socket $S http://localhost/images/json | jq length

# (se precisar) baixar a imagem: equivale ao docker pull
curl -s --unix-socket $S -X POST \
  "http://localhost/images/create?fromImage=nginx&tag=alpine"

# 2. criar
curl -s --unix-socket $S -X POST \
  -H "Content-Type: application/json" \
  "http://localhost/containers/create?name=lab-via-api" \
  -d '{
        "Image": "nginx:alpine",
        "Labels": {"criado-por": "curl"},
        "ExposedPorts": {"80/tcp": {}},
        "HostConfig": {"PortBindings": {"80/tcp": [{"HostPort": "8120"}]}}
      }'
# devolve {"Id": "...", "Warnings": []}

# 3. iniciar (resposta vazia, código 204)
curl -s --unix-socket $S -X POST http://localhost/containers/lab-via-api/start

# 4. logs
curl -s --unix-socket $S \
  "http://localhost/containers/lab-via-api/logs?stdout=true&stderr=true"
```

## Como funciona

- Um **socket Unix** é um arquivo especial pelo qual dois processos da
  mesma máquina conversam, como uma conexão de rede local. O daemon escuta
  ali; a CLI conecta e fala HTTP.
- A API é **versionada**: dá para fixar a versão no caminho
  (`/v1.45/containers/json`), e um cliente antigo continua funcionando com
  um daemon novo.
- Os logs vêm com 8 bytes de cabeçalho em cada linha (indica se é stdout ou
  stderr, e o tamanho). Por isso aparecem uns caracteres estranhos no
  início das linhas. Com `"Tty": true` na criação, isso não acontece.

## Respostas às perguntas

1. **O `docker run`** faz, em sequência: `POST /images/create` (se a
   imagem não existe), `POST /containers/create`,
   `POST /containers/{id}/attach` (se não for `-d`) e
   `POST /containers/{id}/start`. Para ver de verdade, ligue o modo debug
   do daemon (`"debug": true` no `/etc/docker/daemon.json` e reinicie o
   Docker): o log do daemon mostra cada chamada, como
   `Calling POST /v1.xx/containers/create`.
2. **Poder total sobre o host.** Quem fala com o socket pode criar um
   container privilegiado montando `/` do host e virar root de fora. Montar
   o socket é o mesmo que dar root. Quando uma ferramenta precisa (Traefik,
   por exemplo), use um proxy de socket que só libera as chamadas de
   leitura necessárias.
3. **DinD**: um `dockerd` separado roda dentro do container (precisa de
   `--privileged`); containers e imagens ficam isolados do host. **DooD**:
   o container usa o daemon do host pelo socket montado; os containers
   criados são "irmãos", não filhos, e caminhos de bind mount são
   interpretados no **host**, o que confunde muito. O devcontainer deste
   repositório usa **DinD** (a feature `docker-in-docker`), justamente para
   os caminhos das suas pastas valerem nos bind mounts.
4. **Python**: com o SDK oficial (`pip install docker`):

   ```python
   import docker
   cliente = docker.from_env()          # usa /var/run/docker.sock
   c = cliente.containers.run(
       "nginx:alpine", name="lab-via-sdk", detach=True,
       labels={"criado-por": "python"}, ports={"80/tcp": 8121},
   )
   print(c.status, c.logs().decode())
   ```

   Por baixo, as mesmas chamadas HTTP.

Para limpar: `lab limpar docker-12`.
