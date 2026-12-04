# Solução: Docker 04

## Dockerfile.ingenua

```dockerfile
FROM golang:1.24-alpine
WORKDIR /src
COPY . .
RUN go build -o /api-go .
EXPOSE 8080
CMD ["/api-go"]
```

## Dockerfile (multi-stage)

```dockerfile
# Etapa 1: compila. Tem o Go, o código-fonte e o cache do compilador.
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY go.mod ./
COPY *.go ./
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/api-go .

# Etapa 2: só o que roda. Começa vazia.
FROM scratch
COPY --from=build /out/api-go /api-go
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/api-go"]
```

```bash
docker build -f Dockerfile.ingenua -t lab/api-go:ingenua .
docker build -t lab/api-go:enxuta .
docker images lab/api-go
```

## Linha por linha

- `FROM golang:1.24-alpine AS build`: a etapa ganha um nome, usado depois
  no `COPY --from`.
- `COPY go.mod ./` antes do código: em projetos com dependências, você
  roda `go mod download` logo depois, e essa camada fica em cache enquanto
  o `go.mod` não muda. Aqui não há dependências, mas o hábito vale.
- `CGO_ENABLED=0`: desliga o cgo, a ponte do Go com código C. Com ele
  desligado, o binário é **estático**: não procura a libc nem nenhuma outra
  biblioteca do sistema. Por isso roda numa imagem vazia.
- `-ldflags="-s -w"`: tira tabela de símbolos e dados de debug. Uns 30% a
  menos no binário.
- `FROM scratch`: imagem vazia, zero bytes. Só existe o que você copiar.
- `COPY --from=build`: copia de outra etapa, não do seu contexto.
- `USER 65532:65532`: UID e GID numéricos. Sem `/etc/passwd` não dá para
  usar nome. 65532 é a convenção do usuário `nonroot` das imagens
  distroless.
- `ENTRYPOINT` em vez de `CMD`: o executável fica fixo, e o que você passar
  depois do nome da imagem no `docker run` vira argumento dele. Com `CMD`,
  o que você passa **substitui** o comando.

## Respostas às perguntas

1. **Só a última etapa** vira a imagem. As anteriores ficam no cache de
   build da sua máquina, mas não vão no `docker push`.
2. **Bases finais.** `scratch`: nada, nem shell. Menor possível, mas
   `docker exec ... sh` não funciona e não tem certificados de CA (se a API
   chamasse HTTPS, você teria que copiar
   `/etc/ssl/certs/ca-certificates.crt` da etapa de build).
   `gcr.io/distroless/static`: uns 2 MB, já traz certificados, fuso
   horário e o usuário nonroot, e também não tem shell. `alpine`: uns 8 MB,
   tem shell e `apk`; mais fácil de depurar, e mais coisa para um atacante
   usar.
3. **`CGO_ENABLED=0`**: explicado acima. Com cgo ligado, o binário depende
   da libc do sistema onde foi compilado, que não existe no scratch. O erro
   típico é um confuso `exec /api-go: no such file or directory`: o
   arquivo existe, quem falta é o carregador dinâmico que ele pede.
4. **Usuário em scratch**: por número, como acima. O kernel só entende
   números; nomes são uma tradução feita pelo `/etc/passwd`.
5. **Superfície de ataque.** Sem shell, sem gerenciador de pacotes, sem
   compilador: quem invadir a aplicação não tem ferramentas lá dentro. E
   scanners de vulnerabilidade acham bem menos coisa, porque quase não há
   pacotes para analisar.

## Indo além

- `docker history lab/api-go:ingenua` vs `enxuta`: veja de onde vem o peso.
- `docker run --rm lab/api-go:enxuta sh` falha. Por quê? (Não existe `sh`.)
- Com o BuildKit, o cache do Go pode ficar entre builds:
  `RUN --mount=type=cache,target=/root/.cache/go-build go build ...`
- `docker buildx build --platform linux/amd64,linux/arm64 ...` gera a
  mesma imagem para duas arquiteturas. Útil se a sua VM da Oracle for ARM.

Para limpar o container de teste: `lab limpar docker-04`.
