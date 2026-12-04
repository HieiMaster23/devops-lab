## Dica 1

No Alpine, cria-se usuário com `addgroup` e `adduser` (BusyBox), numa
instrução `RUN`. Depois, `USER <nome>`. O resto é opção do `docker run`:
procure `--read-only`, `--cap-drop`, `--security-opt` e `--tmpfs`.

## Dica 2

```dockerfile
RUN addgroup -S app && adduser -S -G app -H app
```

`-S` cria usuário de sistema, `-H` sem pasta home.

Com `--read-only`, a API não consegue gravar em `/data`. Uma pasta em
memória resolve: `--tmpfs /data`.

## Dica 3

```
docker run -d --name lab-seguro -p 8110:8000 \
  --read-only --tmpfs /data \
  --cap-drop ALL --security-opt no-new-privileges \
  lab/api:seguro
```

Se o hadolint reclamar de versão de pacote ou de `FROM` sem tag, leia a
mensagem: cada regra tem um código (DL3018...) e uma explicação no site
do hadolint.
