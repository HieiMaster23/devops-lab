# Solução: Docker 10

## O comando

```bash
docker run -d --name lab-resiliente -p 8100:8000 \
  --memory 128m \
  --cpus 0.5 \
  --restart unless-stopped \
  --health-cmd "wget -qO- http://localhost:8000/health || exit 1" \
  --health-interval 5s \
  --health-timeout 3s \
  --health-retries 3 \
  lab/api:1.0
```

## Os experimentos

```bash
curl localhost:8100/crash
docker ps                                   # "Up 2 seconds": reiniciou
docker inspect -f '{{.RestartCount}}' lab-resiliente

docker events --filter container=lab-resiliente &   # deixe rodando
curl 'localhost:8100/consumir?mb=60'        # total 60 MB
curl 'localhost:8100/consumir?mb=60'        # 120 MB + o Python: passa de 128
# eventos: oom, die, start
```

## Linha por linha

- `--memory 128m`: o Docker configura um **cgroup** (control group) do
  kernel para o container. É o kernel que garante o limite.
- `--cpus 0.5`: também cgroup. O container pode usar 50 ms de CPU a cada
  100 ms. É uma cota de tempo, não um núcleo reservado.
- `--restart unless-stopped`: reinicia sempre que o processo sair, exceto
  se **você** parou com `docker stop`. Inclusive quando o Docker (ou a
  máquina) reinicia.
- `--health-cmd`: roda **dentro** do container a cada `--health-interval`.
  Código de saída 0 é saudável; outro valor é falha. O `|| exit 1`
  garante que qualquer erro vira 1 (o código 2 é reservado pelo Docker).

## Respostas às perguntas

1. **Políticas de reinício:**
   - `no` (padrão): nunca reinicia.
   - `on-failure[:N]`: só se sair com código diferente de 0, até N vezes.
   - `always`: sempre, inclusive se você parou com `docker stop`, assim que
     o daemon reiniciar.
   - `unless-stopped`: como `always`, mas respeita o seu `docker stop`.
   Para uma API, `unless-stopped` é o mais comum: volta de qualquer queda e
   não briga com você na manutenção. `on-failure` serve para tarefas que
   devem terminar (um job que sai com 0 quando acaba).
2. **O kernel mata.** Quando o cgroup passa do limite e o kernel não
   consegue liberar memória, o **OOM killer** do Linux mata o processo.
   O Docker só registra: evento `oom` e `State.OOMKilled=true` (que volta a
   `false` quando o container reinicia, por isso o `docker events` é mais
   confiável para ver isso). Por padrão o swap fica com o mesmo tamanho do
   limite de memória (`MemorySwap` 256 MB = 128 de RAM + 128 de swap), se
   o host tiver swap.
3. **CPU não mata.** Passar da cota de CPU só faz o processo esperar
   (*throttling*): ele fica lento. Memória é um recurso que não dá para
   "esperar" e por isso termina em morte; CPU é tempo, e por isso termina
   em lentidão. No Kubernetes vale a mesma lógica, com `requests` e
   `limits`.
4. **Não.** O Docker sozinho só marca `unhealthy` e dispara um evento. Quem
   age em cima disso é um orquestrador: o Compose usa para o
   `depends_on`, o Swarm substitui o container, e o Kubernetes tem a
   `livenessProbe`, que reinicia. Reiniciar pelo healthcheck no Docker puro
   exige uma ferramenta externa.
5. **Reiniciar é um processo novo.** A memória do processo anterior foi
   embora com ele. Tudo que está só em memória se perde: é por isso que
   estado importante vai para volume ou banco.

## Indo além

- Mudar limites de um container rodando, sem recriar:
  `docker update --memory 256m --memory-swap 256m lab-resiliente`.
- `--memory-swap` igual ao `--memory` desliga o swap para o container.
- `--pids-limit 100` limita quantos processos o container pode criar
  (proteção contra fork bomb).
- No Compose: `deploy.resources.limits` e `restart:`.

Para limpar: `lab limpar docker-10`.
