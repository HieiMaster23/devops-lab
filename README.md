# devops-lab

Laboratório para praticar DevOps com as mãos, seguindo a ordem de um
curso: Docker, Kubernetes, CI/CD, infraestrutura como código,
observabilidade e cloud.

Cada exercício é um problema pequeno e real. Você escreve os comandos e
os arquivos; o comando `lab` confere o resultado, dá dicas uma por vez e,
no fim, mostra a solução comentada explicando o porquê de cada escolha.

Nasceu de uma limitação: algumas ferramentas não funcionam direito no
WSL2. Aqui tudo roda num Linux de verdade, no **GitHub Codespaces** ou
numa **VM sua** via SSH, com as mesmas ferramentas e versões nos dois.

## Começando no Codespaces

1. No GitHub, na página do repositório: **Code → Codespaces → Create
   codespace on main**.
2. Espere o `postCreateCommand` terminar (instala as ferramentas; leva
   uns 2 minutos na primeira vez).
3. Num terminal novo:

```bash
lab doutor           # confere as ferramentas
lab lista            # mostra os exercícios
lab comecar docker-01
```

### Cota gratuita do Codespaces

Para conta pessoal Free, o GitHub dá por mês **120 core-horas** de
processamento e **15 GB-mês** de armazenamento. Na máquina de 2 cores
(a que este repositório pede), isso dá **60 horas de uso por mês**. Com o
GitHub Student Developer Pack, são 180 core-horas (90 horas em 2 cores).
Sem forma de pagamento cadastrada, quando a cota acaba o uso é bloqueado
até o mês seguinte; não há cobrança.

Para render mais:

- **Pare o Codespace** quando terminar (github.com/codespaces → `...` →
  Stop). Parado, ele não gasta core-horas, só armazenamento.
- Em github.com/settings/codespaces, baixe o **Default idle timeout** para
  15 ou 20 minutos: ele para sozinho se você esquecer.
- Imagens Docker ocupam o disco do Codespace e contam no armazenamento.
  `docker system df` mostra o uso; `docker image prune -a` limpa o que
  nenhum container usa.
- **Faça commit e push da pasta `pratica/`** ao fim de cada sessão. Se
  você apagar o Codespace, o que não foi para o GitHub se perde.

## Começando numa VM Linux (Oracle Cloud ou outra)

Ubuntu 22.04 ou 24.04, Intel/AMD ou ARM (as instâncias Ampere da Oracle
funcionam). Pelo menos 2 GB de memória; 4 GB para os módulos de
Kubernetes.

### Oracle Cloud no Always Free (depois do trial)

Quando o trial acaba, a conta fica só com os recursos Always Free. Pela
documentação da Oracle hoje:

- **Ampere A1 (ARM)**: 2 OCPUs e 12 GB de memória no total, numa VM só ou
  em duas de 1 OCPU. É a que serve para este laboratório, inclusive o
  kind. Se a sua VM foi criada no trial com mais que isso, reduza o shape
  para caber (Edit → Shape), senão a Oracle pode desligá-la. Se o lab
  dividir a VM com outro serviço (VPN, servidor de voz), confira o
  consumo com `free -h` e `docker stats`.
- **AMD E2.1.Micro**: 1/8 de OCPU e 1 GB de memória. Dá para os exercícios
  de Docker com swap (abaixo), mas não para Kubernetes.
- **Disco**: 200 GB no total entre volumes de boot e de dados; cada VM usa
  pelo menos uns 47 GB de boot.
- **VM ociosa é recolhida**: se, em 7 dias, CPU (percentil 95), rede e
  memória (só A1) ficarem abaixo de 20%, a Oracle pode recolher a VM.
  Guarde o seu trabalho no GitHub (`pratica/`) para não depender dela.

Swap de 2 GB para VMs com pouca memória (o `lab doutor` avisa quando
falta):

```bash
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile
sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

```bash
git clone https://github.com/<seu-usuario>/devops-lab.git
cd devops-lab
bash scripts/instalar.sh     # instala Docker (se faltar) e o resto
exit                         # saia e entre de novo no SSH (grupo docker)
cd devops-lab && lab doutor
```

Para abrir as portas dos exercícios no seu navegador sem expor a VM na
internet, use um túnel SSH:

```bash
ssh -L 8080:localhost:8080 usuario@ip-da-vm
# e abra http://localhost:8080 no seu computador
```

## O comando lab

| Comando | O que faz |
|---------|-----------|
| `lab lista` | exercícios e o que você já concluiu |
| `lab comecar <id>` | cria a sua pasta em `pratica/` e mostra o enunciado |
| `lab enunciado <id>` | mostra o enunciado de novo |
| `lab checar <id>` | confere o que você fez |
| `lab dica <id>` | próxima dica (da mais vaga para a mais direta) |
| `lab solucao <id>` | solução comentada (pede confirmação se você ainda não passou) |
| `lab limpar <id>` | apaga containers, redes e volumes do exercício |
| `lab limpar tudo` | apaga tudo que começa com `lab-` |
| `lab doutor [--cluster]` | testa as ferramentas (e um cluster kind) |

## Estrutura

```
.devcontainer/   configuração do Codespaces (Docker in Docker)
scripts/         instalar.sh: as mesmas ferramentas no Codespaces e na VM
bin/lab          o app de prática (Bash; vale ler)
lib/checa.sh     funções que os checks usam
apps/            as aplicações dos exercícios (API em Python e em Go)
modulos/         enunciados, dicas, soluções e checks, por módulo
pratica/         o SEU trabalho: um diretório por exercício
```

## Ferramentas

Docker (com Compose e buildx), kubectl, kind, Helm, Terraform, Ansible,
Argo CD CLI e hadolint. As versões ficam fixas no topo de
`scripts/instalar.sh`.

## Módulos

| Módulo | Situação |
|--------|----------|
| 1. Docker | 12 exercícios |
| 2. Kubernetes | em breve |
| 3. CI/CD e GitOps | em breve |
| 4. Infraestrutura como código | em breve |
| 5. Observabilidade | em breve |
| 6. Cloud | em breve |

## Quando algo der errado

- **`toomanyrequests` ao baixar imagem**: o Docker Hub limita downloads
  anônimos por IP. Faça `docker login` com uma conta gratuita, ou espere
  alguns minutos.
- **Porta já em uso**: outro exercício ainda está rodando. `docker ps` e
  `lab limpar <id>`.
- **`permission denied` no `/var/run/docker.sock` na VM**: saia e entre de
  novo no SSH depois do `instalar.sh` (o grupo `docker` só vale numa
  sessão nova).
