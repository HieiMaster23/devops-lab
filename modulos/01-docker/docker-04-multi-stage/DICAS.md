## Dica 1

Comece pela ingênua: `FROM golang:...`, copie o código, rode `go build`
gerando um executável, e use ele no `CMD`. Construa com
`docker build -f Dockerfile.ingenua -t lab/api-go:ingenua .`

## Dica 2

No multi-stage, cada `FROM` começa uma etapa nova. Dê nome à primeira com
`FROM ... AS build`. Na segunda, traga só o executável com
`COPY --from=build <origem> <destino>`.

## Dica 3

Para a etapa final caber em 25 MB, ela não pode ser a imagem `golang`. Use
`FROM scratch` (vazia) e compile com `CGO_ENABLED=0 go build -o ...`, para o
binário não depender de bibliotecas do sistema. Para o usuário:
`USER 65532:65532`.
