# Docker 07: Redes

## Contexto

Na vida real a API não fica sozinha: tem banco, cache, proxy. Eles
precisam se encontrar, e IP de container muda toda vez que ele é recriado.
Ao mesmo tempo, nem todo container deveria enxergar todos os outros.

## Objetivo

Monte este cenário:

```
       lab-rede (sua, bridge)          bridge (padrão do Docker)
   ┌──────────────────────────┐       ┌──────────────────────┐
   │  lab-api   ◄── lab-cliente│       │      lab-intruso     │
   │  (porta 8000)             │       │                      │
   └──────────────────────────┘       └──────────────────────┘
```

1. Crie uma rede `lab-rede` com o driver bridge.
2. `lab-api`: a sua imagem `lab/api:1.0` (exercício 03), na `lab-rede`,
   **sem publicar porta** no host.
3. `lab-cliente`: imagem `alpine:3.20`, na `lab-rede`, rodando
   `sleep infinity` para ficar vivo.
4. `lab-intruso`: imagem `alpine:3.20`, `sleep infinity`, na rede padrão
   (não passe rede nenhuma).

Prove que:

- de dentro do `lab-cliente`, `wget -qO- http://lab-api:8000/` funciona,
  **usando o nome**;
- de dentro do `lab-intruso`, não funciona nem pelo nome nem pelo IP.

## Perguntas para pensar

1. Quem responde "lab-api é o IP tal"? Por que isso funciona na sua rede e
   não na rede `bridge` padrão?
2. A API não publicou porta. Por que o cliente consegue chamar a 8000
   mesmo assim?
3. Por que o intruso não alcança nem pelo IP?
4. E se você quiser que um container fique em duas redes ao mesmo tempo?
5. O que muda com `--network host`? E com `--network none`?

## O que o checar confere

A rede e o driver, os três containers e em quais redes cada um está, que a
API não publica porta e os testes de conexão nos dois sentidos.
