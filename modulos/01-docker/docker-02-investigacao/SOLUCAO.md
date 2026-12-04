# Solução: Docker 02

## Os comandos

```bash
docker ps                                   # IMAGEM: coluna IMAGE
docker inspect lab-misterio | less          # tudo, para explorar
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' lab-misterio   # IP
docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' lab-misterio                  # MENSAGEM e PORTA
docker logs lab-misterio                    # PORTA, dita pela própria aplicação
docker exec lab-misterio cat /tmp/segredo.txt   # SEGREDO
docker exec lab-misterio wget -qO- http://localhost:<PORTA>/   # a API, de dentro
```

## O que cada ferramenta mostra

**`docker inspect`** devolve o JSON com a configuração e o estado do
container. As partes mais úteis:

- `Config.Image`, `Config.Env`, `Config.Cmd`: como ele foi criado;
- `State`: rodando ou não, código de saída, quantas vezes reiniciou;
- `NetworkSettings.Networks`: em quais redes está e com qual IP;
- `Mounts`: pastas e volumes montados (aqui tem um: a pasta da aplicação,
  em modo somente leitura).

O `-f` usa templates do Go. `{{.Config.Env}}` imprime a lista;
`{{range ...}}{{println .}}{{end}}` imprime um item por linha. Outra saída
é `docker inspect lab-misterio | jq '.[0].Config.Env'`, se você prefere jq.

**`docker logs`** mostra o stdout/stderr do processo principal. Aplicações
bem feitas contam o que estão fazendo ao subir: porta, modo, versão.

**`docker exec`** roda um processo **novo dentro do container que já
existe**. Não cria container. `docker exec -it lab-misterio sh` abre um
shell interativo lá dentro (`-i` mantém a entrada aberta, `-t` cria um
terminal). Saia com `exit`: o container continua rodando, porque o shell
não é o processo principal.

## Respostas às perguntas

1. **A porta não aparece em `docker ps`** porque nenhuma foi publicada com
   `-p`. A coluna PORTS só mostra portas publicadas ou declaradas com
   `EXPOSE` na imagem. A aplicação escuta numa porta *dentro* do
   container, mas nada encaminha o host até lá.
2. **Do seu terminal**, `curl <IP>:<PORTA>` até funciona numa máquina
   Linux, porque o host alcança a rede bridge do Docker. Mas isso é um
   detalhe de implementação: em Mac/Windows não funciona e o IP muda a cada
   recriação. O jeito certo de expor é publicar a porta com `-p` ao criar o
   container (não dá para publicar porta num container que já existe).
3. **`docker exec` não cria container.** Ele roda mais um processo dentro do
   mesmo container. Veja com `docker top lab-misterio` enquanto um
   `docker exec -it lab-misterio sh` está aberto em outro terminal.
4. **Variáveis de ambiente aparecem para qualquer um** que possa rodar
   `docker inspect` (ou ler `/proc/1/environ` lá dentro). Senhas vão melhor
   em arquivos montados ou em "secrets" (Compose e Kubernetes têm isso).

## Indo além

- `docker top lab-misterio`: processos rodando no container, vistos do
  host.
- `docker diff lab-misterio`: arquivos criados ou alterados desde que o
  container nasceu. O `/tmp/segredo.txt` aparece ali com um `A` (added).
- `docker cp lab-misterio:/tmp/segredo.txt .`: copia um arquivo de dentro
  para fora.

Para limpar: `lab limpar docker-02`.
