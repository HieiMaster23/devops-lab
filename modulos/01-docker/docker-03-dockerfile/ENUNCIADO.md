# Docker 03: Seu primeiro Dockerfile

## Contexto

O time tem uma API em Python (`app.py`, já na sua pasta) e cada pessoa
roda de um jeito. Você vai empacotar a API numa imagem, para que ela rode
igual em qualquer lugar.

Leia o começo do `app.py`: ele diz em qual porta escuta e quais variáveis
de ambiente usa. Saber o que a aplicação espera é metade do trabalho.

A API só usa a biblioteca padrão do Python: não tem `requirements.txt` nem
`pip install`.

## Objetivo

Escreva um `Dockerfile` e construa a imagem `lab/api:1.0` que:

- parte de uma imagem oficial do Python 3.12 (escolha a variante);
- trabalha na pasta `/app` dentro da imagem;
- copia só o `app.py` (e o que mais for necessário);
- define `APP_MODO=producao` como padrão;
- declara que usa a porta 8000;
- inicia a API com `CMD` na **forma exec**.

Na sua pasta também tem `dados-de-teste/`, com 60 MB que não devem ir
para a imagem. Escreva um `.dockerignore` que deixe ela de fora.

A imagem final deve ter menos de 120 MB.

## Perguntas para pensar

1. Qual a diferença entre `RUN` e `CMD`? Quando cada um executa?
2. `CMD python app.py` e `CMD ["python", "app.py"]`: qual a diferença
   prática? (Pense em quem recebe o sinal de `docker stop`.)
3. `EXPOSE 8000` publica a porta? O que ele faz, então?
4. Mesmo com `COPY app.py .`, por que o `.dockerignore` importa? Olhe a
   primeira linha da saída do `docker build`.
5. Por que a ordem das instruções importa para o tempo de build? Rode o
   build duas vezes e compare.

## O que o checar confere

Que a imagem existe, os metadados (WORKDIR, EXPOSE, ENV, CMD), o
`.dockerignore`, o tamanho, e que um container dela sobe e responde.

Esta imagem é usada nos exercícios 05, 07 e 10.
