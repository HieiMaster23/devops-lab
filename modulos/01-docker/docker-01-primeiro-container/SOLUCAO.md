# Solução: Docker 01

## Os comandos

```bash
docker run -d --name lab-web -p 8080:80 nginx:alpine
curl localhost:8080
docker logs lab-web
docker ps
docker ps -a
docker stop lab-web
curl localhost:8080          # falha: ninguém escuta mais na 8080
docker start lab-web
curl localhost:8080          # volta a responder
```

## Linha por linha

`docker run -d --name lab-web -p 8080:80 nginx:alpine`

- `docker run` faz três coisas de uma vez: baixa a imagem se ela não
  existir (`pull`), cria o container (`create`) e inicia (`start`).
- `-d` (detached) roda em segundo plano. O Docker imprime o ID do container
  e devolve o terminal.
- `--name lab-web` dá um nome fixo. Sem ele o Docker inventa um
  (`quirky_turing`), e você teria que usar o ID em todo comando.
- `-p 8080:80` publica uma porta: **host:container**. O Nginx escuta na 80
  *dentro* do container; o Docker cria uma regra que encaminha quem chega
  na 8080 do host para lá.
- `nginx:alpine` é `imagem:tag`. A variante alpine usa o Alpine Linux como
  base e é bem menor que a padrão (Debian).

`docker logs lab-web` mostra o que o processo principal escreveu no stdout
e no stderr. A imagem do Nginx manda o log de acesso para o stdout de
propósito, para você ver com `docker logs`. Use `-f` para acompanhar ao
vivo, como um `tail -f`.

`docker ps` lista só os containers rodando. `docker ps -a` inclui os
parados. Um container parado continua existindo: com o sistema de
arquivos dele, a configuração e os logs.

`docker stop` manda SIGTERM para o processo principal e, se ele não sair
em 10 segundos, SIGKILL. `docker start` liga **o mesmo** container de
novo, com a mesma configuração.

## Respostas às perguntas

1. **Sem `-d`** o terminal fica ligado ao processo principal do container
   (o Nginx), mostrando a saída dele. Ctrl+C manda o sinal para o Nginx,
   que encerra, e com ele o container para. Um container vive enquanto o
   seu processo principal vive.
2. **Em `8080:80`** o primeiro número é o host e o segundo o container.
   Com `80:8080`, o Docker encaminharia a porta 80 do host para a 8080 do
   container, onde ninguém escuta: a conexão seria recusada.
3. **stop/start** preserva o container: arquivos que você alterou lá dentro,
   logs e configuração. **rm/run** destrói o container e cria um novo a
   partir da imagem, limpinho. Tudo que foi escrito dentro do container
   antigo se perde, a não ser que esteja num volume (exercício 06).
4. **Rodar o mesmo `docker run` duas vezes** dá erro porque o nome `lab-web`
   já está em uso. E se você tirar o `--name`, o segundo falha na porta:
   só um processo pode escutar na 8080 do host.

## Como o checar soube que você reiniciou

`docker inspect lab-web` mostra `State.StartedAt` (último início) e
`Created` (criação). Se o início é bem depois da criação, o container foi
parado e iniciado de novo. Experimente:

```bash
docker inspect -f '{{.Created}} {{.State.StartedAt}}' lab-web
```

## Indo além

- `docker run --rm ...` apaga o container sozinho quando ele para. Ótimo
  para testes rápidos.
- `docker stats lab-web` mostra CPU e memória em tempo real.
- `docker port lab-web` lista as portas publicadas.

Para limpar: `lab limpar docker-01`.
