# Docker 09: Troubleshooting

## Contexto

Segunda-feira, 9h. O ambiente do time de pagamentos (`lab09`) não sobe.
Quem mexeu na sexta não está. Você tem o `compose.yaml`, a configuração do
Nginx, o Dockerfile e a aplicação. O `lab comecar` já tentou subir o
ambiente do jeito que ele está.

Há **quatro problemas**, e alguns só aparecem depois que você resolve
outro (como na vida real).

## Objetivo

Deixe o ambiente funcionando como foi pensado:

- `api` rodando, **healthy**, em modo `producao`, respondendo direto em
  `localhost:8091`;
- `proxy` rodando e respondendo em `localhost:8090`, encaminhando para a
  api.

E preencha o `DIAGNOSTICO.md`: para cada problema, o sintoma, o comando
que revelou a causa e a correção. Esse registro é o que diferencia
"mexi até funcionar" de troubleshooting.

**Regra:** corrija o que está errado, não reescreva tudo. A aplicação
(`api/app.py`) está certa; não mexa nela.

## Método

Comece sempre pelo sintoma mais visível e vá descendo:

1. **Estado**: o que está rodando, parado, reiniciando, unhealthy?
2. **Logs**: o que o processo disse antes de morrer?
3. **Configuração**: o que o Docker acha que configurou (inspect)?
4. **Dentro**: o que o processo está vendo lá dentro (exec)?

## Perguntas para pensar

1. Um container em loop de "Restarting": por que ele nunca fica de pé, e
   onde ver o motivo?
2. Por que o proxy fica parado em "Created" no começo?
3. Container "running" garante que a aplicação responde?
4. Um healthcheck que falha porque o comando não existe: como você
   descobre isso?

## O que o checar confere

Os dois serviços de pé, a saúde da api, as duas portas respondendo, o modo
`producao` e o `DIAGNOSTICO.md` sem nenhum TODO.
