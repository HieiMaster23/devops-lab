# Docker 11: Segurança

## Contexto

Por padrão, o processo de um container roda como **root**, com um
sistema de arquivos gravável e com várias *capabilities* do Linux. Se
alguém achar uma falha na sua API, é com esses poderes que vai trabalhar.
Endurecer (*hardening*) é tirar tudo que a aplicação não precisa.

## Objetivo

### A imagem

Na sua pasta tem o `app.py`. Escreva um `Dockerfile` e construa
`lab/api:seguro` que:

- roda a API com um **usuário sem privilégios** criado na imagem;
- deixa o código pertencendo ao root, para o usuário da API **só ler**;
- passa no `hadolint` sem erros nem avisos.

### O container

Rode `lab-seguro` a partir dela, em `localhost:8110`, com:

- sistema de arquivos **somente leitura**;
- **todas** as capabilities removidas;
- `no-new-privileges` ligado;
- e a rota `/contador` ainda funcionando. Ela grava um arquivo na pasta
  de `APP_DADOS`. Dê a ela uma pasta gravável que **não** seja o disco do
  container.

## Perguntas para pensar

1. Root dentro do container é o mesmo root do host? O que pode dar errado?
2. O que são *capabilities*? Cite duas que um servidor web comum não
   precisa.
3. A API escuta na 8000. Funcionaria na porta 80 sem capability nenhuma?
4. O que `no-new-privileges` impede?
5. Por que o código pertencer ao root ajuda, se a API roda com outro
   usuário?

## O que o checar confere

Na imagem: hadolint, usuário e dono dos arquivos. No container: UID,
read-only, capabilities, no-new-privileges, a API e o `/contador`
respondendo, e que não dá para escrever em `/app`.
