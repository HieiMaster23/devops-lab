# Solução: Docker 07

## Os comandos

```bash
docker network create lab-rede            # bridge é o driver padrão
docker run -d --name lab-api     --network lab-rede lab/api:1.0
docker run -d --name lab-cliente --network lab-rede alpine:3.20 sleep infinity
docker run -d --name lab-intruso alpine:3.20 sleep infinity

docker exec lab-cliente wget -qO- http://lab-api:8000/     # funciona
docker exec lab-intruso wget -qO- -T 3 http://lab-api:8000/   # bad address
IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' lab-api)
docker exec lab-intruso wget -qO- -T 3 http://$IP:8000/       # timeout
```

## Como funciona

Uma **rede bridge** é um switch virtual dentro do host. Cada container
ganha uma placa de rede virtual ligada nesse switch, com um IP de uma
faixa privada (veja `docker network inspect lab-rede`, campo `Subnet`).
Para quem vem de hardware: é bem literalmente uma bridge Linux
(`ip link show type bridge` no host mostra), com pares de interfaces
virtuais (`veth`) ligando cada container nela.

## Respostas às perguntas

1. **O DNS embutido do Docker** (no endereço `127.0.0.11` dentro do
   container; veja `docker exec lab-cliente cat /etc/resolv.conf`). Em
   redes criadas por você, ele resolve o nome de cada container (e os
   apelidos de `--network-alias`) para o IP atual. Na rede `bridge` padrão
   isso **não existe** por motivo histórico: ela é anterior a esse recurso,
   e lá só dava para ligar containers com o antigo `--link`. Por isso a
   regra prática: **sempre crie uma rede sua**. O Compose faz isso sozinho.
2. **Publicar porta (`-p`) é só para quem está fora do Docker**, no host ou
   na internet. Dentro da mesma rede, todo container alcança todas as
   portas dos outros. É por isso que banco de dados quase nunca publica
   porta: só a API precisa falar com ele.
3. **Redes bridge diferentes são isoladas** por regras de firewall
   (iptables/nftables) que o Docker cria. Não há rota entre os dois
   switches. Esse isolamento é uma ferramenta de segurança: segmente
   frontend, backend e banco em redes diferentes.
4. **Várias redes**: `docker network connect outra-rede lab-api`. O
   container ganha uma interface em cada rede. É o desenho típico de um
   proxy: numa rede pública com o mundo e numa interna com a API.
5. **`--network host`**: o container usa a pilha de rede do host direto,
   sem isolamento e sem `-p` (a porta 8000 da API vira a 8000 do host).
   Mais rápido, menos seguro. **`--network none`**: só a interface de
   loopback, nenhuma conexão externa. Bom para tarefas que processam
   arquivos e não devem falar com ninguém.

## Indo além

- `docker network inspect lab-rede` lista os containers ligados e os IPs.
- `docker run --rm --network container:lab-api alpine wget -qO- localhost:8000`
  compartilha a rede de outro container: é exatamente o que um Pod do
  Kubernetes faz com os seus containers.
- `docker network create --internal` cria uma rede sem saída para a
  internet.

Para limpar: `lab limpar docker-07`.
