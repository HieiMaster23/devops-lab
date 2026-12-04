# Docker 04: Multi-stage build

## Contexto

Agora a API é em Go (`main.go`, já na sua pasta). Go é compilado: o
compilador gera um único arquivo executável, que não precisa do Go
instalado para rodar. O problema é que a imagem do compilador pesa uns
400 MB, e ninguém quer mandar 400 MB para produção só para rodar um
binário de 6 MB.

## Objetivo

Construa duas imagens e compare:

1. **`lab/api-go:ingenua`**, a partir de `Dockerfile.ingenua`: uma etapa só,
   baseada em `golang:1.24-alpine`, que compila e roda na mesma imagem.
2. **`lab/api-go:enxuta`**, a partir de `Dockerfile`: um **multi-stage
   build**. A primeira etapa compila; a etapa final recebe só o binário e
   fica com **menos de 25 MB**. Ela também deve rodar com um usuário sem
   privilégio (não root).

A API escuta na porta 8080 e responde em `/` e `/health`.

## Perguntas para pensar

1. O que vai para a imagem final num multi-stage: todas as etapas ou só a
   última?
2. Qual base usar na etapa final: `alpine`, `scratch` ou `distroless`? O
   que cada uma tem e o que você perde (shell, ferramentas de debug)?
3. Para rodar em `scratch` (imagem vazia), o binário precisa ser estático.
   O que `CGO_ENABLED=0` tem a ver com isso?
4. Em `scratch` não existe `/etc/passwd`. Como dizer qual usuário roda o
   processo?
5. Além do tamanho, que vantagem de segurança a imagem enxuta tem?

## O que o checar confere

Os dois Dockerfiles, as duas imagens, os tamanhos (ingênua acima de
200 MB, enxuta abaixo de 25 MB), o usuário não-root e que a enxuta sobe e
responde.
