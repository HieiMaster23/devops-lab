# Docker 05: Seu próprio registry

## Contexto

Imagem que só existe na sua máquina não serve para ninguém. Para outro
servidor (ou o Kubernetes, mais adiante) rodar a sua API, ela precisa estar
num **registry**: Docker Hub, GitHub Container Registry, ECR da AWS...
Aqui você sobe um registry particular, que roda num container, e publica
a imagem do exercício 03 nele.

## Objetivo

1. Suba um container `lab-registry` com a imagem oficial `registry:2`,
   publicando a porta 5000, e guardando os dados num volume nomeado
   `lab-registry-dados` montado em `/var/lib/registry`.
2. Publique a sua `lab/api:1.0` nesse registry, como
   `localhost:5000/lab/api:1.0`.
3. Publique a mesma imagem também com a tag `estavel`.
4. Prove que funciona: apague as cópias locais (`localhost:5000/...`) e
   baixe de volta do registry.
5. Bônus: apague o container `lab-registry`, crie de novo com o mesmo
   volume, e veja que as imagens continuam lá.

## Perguntas para pensar

1. Como o Docker sabe para qual registry mandar a imagem? (Olhe o nome
   completo `localhost:5000/lab/api:1.0` e compare com `nginx:alpine`.)
2. Uma imagem com duas tags ocupa o dobro de espaço? Ver o IMAGE ID ajuda.
3. Tag é imutável? O que acontece se você fizer push de outra imagem com a
   mesma tag `1.0`? E o que é o "digest"?
4. Por que o Docker aceitou `localhost:5000` sem HTTPS? Funcionaria com o
   IP da máquina?

## O que o checar confere

O container, a porta, o volume, e pela API HTTP do registry: o catálogo e
as duas tags.
