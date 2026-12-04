# Solução: Docker 06

## Parte 1

```bash
docker run -d --name lab-contador -p 8081:8000 \
  -v "$(pwd)/app":/app:ro \
  -v lab-dados:/data \
  python:3.12-alpine python /app/app.py

for i in 1 2 3; do curl -s localhost:8081/contador; done   # 1, 2, 3
docker rm -f lab-contador
docker run -d --name lab-contador -p 8081:8000 \
  -v "$(pwd)/app":/app:ro -v lab-dados:/data \
  python:3.12-alpine python /app/app.py
for i in 1 2 3; do curl -s localhost:8081/contador; done   # 4, 5, 6
```

## Parte 2

```bash
echo '<h1>Ola do bind mount</h1>' > site/index.html
docker run -d --name lab-site -p 8082:80 \
  -v "$(pwd)/site":/usr/share/nginx/html:ro nginx:alpine
curl localhost:8082
echo '<h1>Mudei sem rebuild</h1>' > site/index.html
curl localhost:8082        # já mostra o novo
```

## Como funciona

**`-v lab-dados:/data`**: como `lab-dados` não começa com `/`, o Docker
entende que é um volume nomeado. Se não existe, cria. Os arquivos ficam
numa pasta gerenciada pelo Docker (`docker volume inspect lab-dados` mostra
o `Mountpoint`, normalmente `/var/lib/docker/volumes/lab-dados/_data`).
O volume existe separado do container: é por isso que o contador
sobreviveu.

**`-v "$(pwd)/app":/app:ro`**: começa com `/`, então é bind mount. A pasta
do host aparece dentro do container; é a mesma pasta, não uma cópia. O
`:ro` impede o container de escrever nela. As aspas protegem caminhos com
espaço.

**`--mount`** é a forma longa, mais explícita, que o Docker recomenda em
scripts:

```bash
--mount type=bind,source="$(pwd)/app",target=/app,readonly
--mount type=volume,source=lab-dados,target=/data
```

Uma diferença: com `--mount type=bind`, se a pasta do host não existir, dá
erro. Com `-v`, o Docker cria uma pasta vazia (de dono root), o que
costuma esconder erros de digitação.

## Respostas às perguntas

1. Em `/var/lib/docker/volumes/lab-dados/_data` no host do Docker. No
   Codespaces, o Docker roda dentro do container do Codespaces, então essa
   pasta está lá. Não mexa nela direto: use containers para ler e gravar.
2. **`docker rm -f`** não apaga volumes nomeados: eles ficam até você rodar
   `docker volume rm lab-dados`. O `-v` do `docker rm` só apaga volumes
   **anônimos** (sem nome, criados por `VOLUME` no Dockerfile ou por
   `-v /data` sem origem). Liste os órfãos com
   `docker volume ls -f dangling=true`.
3. **Somente leitura** porque o código não deveria mudar em execução. Se
   alguém explorar uma falha na API, não consegue alterar o código. E evita
   acidentes, como um processo gravar log dentro da pasta do seu projeto.
4. **Banco de produção: volume nomeado.** O Docker gerencia permissões e
   local, funciona igual em qualquer host, e dá para usar drivers de
   armazenamento (disco de rede, NFS). **Código em desenvolvimento: bind
   mount**, porque você quer editar no seu editor e ver na hora. Em
   produção o código vai **dentro da imagem**, não montado.
5. **A montagem esconde** o que a imagem tinha naquela pasta. A página
   padrão do Nginx some (não é apagada; só fica coberta enquanto a
   montagem existir). Volume nomeado **vazio** é diferente: na primeira vez
   o Docker copia para ele o conteúdo da imagem naquela pasta.

## Indo além

- `docker volume ls`, `docker volume inspect`, `docker volume prune` (apaga
  os que nenhum container usa; cuidado).
- Backup de volume com um container descartável:
  `docker run --rm -v lab-dados:/d -v "$(pwd)":/backup alpine tar czf /backup/dados.tgz -C /d .`
- `--tmpfs /tmp` cria uma pasta só em memória, que some quando o container
  para. Aparece no exercício 11.

Para limpar (apaga o volume e o contador): `lab limpar docker-06`.
