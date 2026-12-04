# Solução: Docker 03

## Dockerfile

```dockerfile
FROM python:3.12-alpine

WORKDIR /app

COPY app.py .

ENV APP_MODO=producao \
    APP_PORTA=8000

EXPOSE 8000

CMD ["python", "app.py"]
```

## .dockerignore

```
dados-de-teste/
.git
*.md
Dockerfile
.dockerignore
```

## Build e teste

```bash
docker build -t lab/api:1.0 .
docker images lab/api
docker run --rm -p 8000:8000 lab/api:1.0     # Ctrl+C para sair
curl localhost:8000
```

## Linha por linha

- `FROM python:3.12-alpine`: a imagem base. Toda imagem começa de outra.
  A `alpine` tem cerca de 75 MB; a padrão (Debian completo) passa de 1 GB;
  a `slim` fica no meio (uns 130 MB). Alpine usa a musl em vez da glibc,
  o que às vezes quebra pacotes Python com partes em C. Para esta API, que
  só usa a biblioteca padrão, não faz diferença.
- `WORKDIR /app`: cria a pasta se não existir e faz dela o diretório atual
  para as próximas instruções **e** para o container quando rodar. Evita
  `RUN cd ...`, que não funciona (cada `RUN` é um shell novo).
- `COPY app.py .`: copia do **contexto de build** (a pasta que você passou
  no `docker build`) para o diretório atual da imagem (`/app`).
- `ENV`: variáveis que ficam gravadas na imagem e valem para o container.
  Podem ser trocadas na hora de rodar: `docker run -e APP_MODO=dev ...`.
- `EXPOSE 8000`: só documentação. Diz "esta imagem escuta na 8000". Não
  publica nada; quem publica é o `-p` do `docker run`. O `-P` (maiúsculo)
  publica todas as portas do EXPOSE em portas aleatórias do host.
- `CMD ["python", "app.py"]`: o comando padrão do container.

## Respostas às perguntas

1. **`RUN` executa durante o build** e o resultado vira uma camada da imagem
   (instalar pacote, compilar). **`CMD` não executa no build**: só guarda o
   comando que vai rodar quando alguém criar um container.
2. **Forma shell vs exec.** `CMD python app.py` vira
   `/bin/sh -c "python app.py"`: o processo 1 do container é o `sh`, e o
   Python é filho dele. No `docker stop`, o SIGTERM vai para o `sh`, que
   não repassa para o Python; após 10 s o Docker manda SIGKILL. Na forma
   exec, o Python é o processo 1 e recebe o sinal direto: para na hora e
   pode fechar conexões direito. Teste: `time docker stop <container>` nas
   duas formas.
3. **`EXPOSE` não publica.** Ver resposta acima: é metadado.
4. **O contexto de build.** O `docker build` empacota a pasta inteira e
   manda para o daemon antes de ler o Dockerfile. Sem `.dockerignore`, os
   60 MB viajam toda vez, mesmo sem ninguém copiar. E um `COPY . .` (muito
   comum) levaria tudo para dentro da imagem, inclusive segredos como
   `.env`. A linha "transferring context" do build mostra o tamanho.
5. **Cache de camadas.** Cada instrução gera uma camada. Se a instrução e
   os arquivos que ela usa não mudaram, o Docker reaproveita (`CACHED`).
   Quando uma camada muda, todas as de baixo são refeitas. Por isso o que
   muda pouco (instalar dependências) vem antes do que muda muito (seu
   código). Num projeto com dependências:

   ```dockerfile
   COPY requirements.txt .
   RUN pip install -r requirements.txt   # cache enquanto requirements não mudar
   COPY . .                              # muda a cada commit
   ```

## Indo além

- `docker history lab/api:1.0` mostra cada camada e quanto ela pesa.
- `hadolint Dockerfile` revisa o Dockerfile e aponta más práticas (está
  instalado no ambiente). Ele volta no exercício 11.

Para limpar o container de teste do checar: `lab limpar docker-03`. A
imagem fica, porque os próximos exercícios usam.
