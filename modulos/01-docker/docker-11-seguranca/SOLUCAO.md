# Solução: Docker 11

## Dockerfile

```dockerfile
FROM python:3.12-alpine

# Usuário e grupo de sistema, sem home e sem senha.
RUN addgroup -S app && adduser -S -G app -H app

WORKDIR /app
# Sem --chown: o arquivo fica do root, e o usuário app só consegue ler.
COPY app.py .

ENV APP_MODO=producao \
    APP_PORTA=8000 \
    APP_DADOS=/data \
    PYTHONDONTWRITEBYTECODE=1

EXPOSE 8000
USER app

CMD ["python", "app.py"]
```

```bash
hadolint Dockerfile
docker build -t lab/api:seguro .
```

## O container

```bash
docker run -d --name lab-seguro -p 8110:8000 \
  --read-only \
  --tmpfs /data \
  --cap-drop ALL \
  --security-opt no-new-privileges \
  lab/api:seguro

docker exec lab-seguro id               # uid=100(app)...
docker exec lab-seguro touch /app/x     # Read-only file system
curl localhost:8110/contador            # funciona: /data é tmpfs
```

## Linha por linha

- `adduser -S -G app -H app`: usuário de sistema (UID baixo, sem login),
  no grupo `app`, sem pasta home.
- `COPY app.py .` **sem** `--chown`: o dono é root, a permissão é de
  leitura para todos. A API lê e executa; não altera.
- `PYTHONDONTWRITEBYTECODE=1`: o Python não tenta gravar os `.pyc`, o que
  daria erro (inofensivo, mas barulhento) num disco somente leitura.
- `USER app` no fim: tudo antes dele (o `RUN addgroup`) precisa de root;
  o processo final, não.
- `--read-only`: a camada gravável do container fica somente leitura. Um
  atacante não consegue baixar ferramentas nem alterar arquivos.
- `--tmpfs /data`: uma pasta em memória, gravável, que some quando o
  container para. Para dados que precisam durar, use um volume (exercício
  06); volumes continuam graváveis mesmo com `--read-only`.
- `--cap-drop ALL`: remove todas as capabilities.
- `--security-opt no-new-privileges`: impede ganhar privilégios depois de
  iniciado.

## Respostas às perguntas

1. **É o mesmo UID 0 do host**, só que com limites: namespaces (vê só os
   próprios processos e arquivos), cgroups e menos capabilities. Se aparecer
   uma falha no kernel ou no runtime que permita "escapar" do container,
   ou se alguém montou algo sensível (como o socket do Docker, que você vai
   usar no exercício 12), o root de dentro vira root de fora. O recurso
   *user namespaces* (`userns-remap` no daemon, ou Docker rootless) mapeia
   o root de dentro para um usuário comum do host, e resolve boa parte
   disso.
2. **Capabilities** dividem os poderes do root em pedaços. Exemplos:
   `CAP_NET_RAW` (criar pacotes de rede crus, usado em ataques de
   spoofing; vem ligada por padrão no Docker), `CAP_CHOWN` (trocar dono de
   qualquer arquivo), `CAP_SYS_ADMIN` (quase root completo, por isso nunca
   vem por padrão). Veja as do container: `docker exec lab-seguro grep Cap
   /proc/1/status`, e decodifique com `capsh --decode=<valor>`.
3. **Não.** Portas abaixo de 1024 exigem `CAP_NET_BIND_SERVICE`. Por isso a
   API escuta na 8000 e quem publica na 80 é o `-p`. Se fosse obrigatório,
   seria `--cap-drop ALL --cap-add NET_BIND_SERVICE`: tirar tudo e devolver
   só o necessário.
4. **`no-new-privileges`** impede que um programa ganhe privilégios ao ser
   executado, como fazem os binários com bit setuid (`su`, `sudo`, `ping`
   em sistemas antigos). Mesmo que exista um setuid na imagem, ele não
   funciona.
5. **Defesa em camadas.** Se o atacante controlar a API, ele age como o
   usuário `app`, que não consegue alterar o código para deixar uma porta
   dos fundos. O `--read-only` cobre o mesmo risco por outro caminho: se um
   falhar, o outro segura.

## Indo além

- Procurar vulnerabilidades conhecidas nos pacotes da imagem: `trivy` ou
  `grype` (ferramentas de *scan*). `docker scout cves lab/api:seguro`
  também faz isso, com login no Docker Hub.
- Imagens *distroless* ou `scratch` (exercício 04) somam a tudo isso a
  falta de shell.
- No Kubernetes, tudo isso vira o `securityContext` do Pod:
  `runAsNonRoot`, `readOnlyRootFilesystem`, `capabilities.drop: ["ALL"]`,
  `allowPrivilegeEscalation: false`. Os mesmos conceitos, outro arquivo.

Para limpar: `lab limpar docker-11`.
