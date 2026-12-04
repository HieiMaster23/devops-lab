# Docker 02: Investigação de um container desconhecido

## Contexto

Você chegou num servidor e tem um container rodando que ninguém documentou.
Antes de mexer em qualquer coisa, precisa descobrir o que ele é. Esse é o
dia a dia de quem dá suporte: investigar sem derrubar.

O `lab comecar` já subiu esse container para você. Ele se chama
`lab-misterio` e os valores dentro dele foram sorteados agora, então não
dá para adivinhar: só investigando.

## Objetivo

Preencha o arquivo `respostas.env` na sua pasta com:

| Campo | O que é |
|-------|---------|
| `IP` | o endereço IP do container na rede do Docker |
| `MENSAGEM` | o valor da variável de ambiente `APP_MENSAGEM` |
| `PORTA` | a porta em que a aplicação escuta **dentro** do container |
| `SEGREDO` | o conteúdo do arquivo `/tmp/segredo.txt`, que só existe lá dentro |
| `IMAGEM` | a imagem usada, no formato `nome:tag` |

Regra do jogo: **não pare nem recrie o container**. Investigação é só
leitura.

## Perguntas para pensar

1. A porta da aplicação aparece em `docker ps`? Por quê?
2. Você consegue chamar a API a partir do seu terminal (fora do
   container)? O que faltaria para isso funcionar?
3. Rodar um comando dentro do container cria um container novo?
4. Por que é perigoso guardar senha em variável de ambiente, sabendo o que
   você viu neste exercício?

## O que o checar confere

Cada resposta contra o valor real do container, e se a API responde lá
dentro.
