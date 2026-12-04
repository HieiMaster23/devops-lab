"""
api-lab: uma API pequena, so com a biblioteca padrao do Python.

Ela existe para os exercicios terem algo real para empacotar, rodar,
conectar e quebrar. Voce nao precisa mexer neste arquivo, mas vale ler:
saber o que a aplicacao espera (porta, variaveis, pasta de dados) e
metade do trabalho de quem coloca ela num container.

Variaveis de ambiente que ela le:
  APP_PORTA     porta onde escuta (padrao 8000)
  APP_MENSAGEM  texto devolvido em GET /   (padrao "ola do container")
  APP_MODO      "dev" ou "producao"        (padrao "dev"; outro valor = erro)
  APP_DADOS     pasta onde grava o contador (padrao /data)

Rotas:
  GET /             JSON com mensagem, hostname, modo e versao
  GET /health       "ok" (para healthchecks)
  GET /contador     soma 1 num arquivo em APP_DADOS e devolve o total
  GET /consumir?mb=N  aloca N MB de memoria (para testar limites)
  GET /crash        encerra o processo com codigo 1 (para testar restart)
"""

import json
import os
import socket
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

VERSAO = "1.0.0"
PORTA = int(os.environ.get("APP_PORTA", "8000"))
MENSAGEM = os.environ.get("APP_MENSAGEM", "ola do container")
MODO = os.environ.get("APP_MODO", "dev")
DADOS = os.environ.get("APP_DADOS", "/data")

_memoria = []  # guarda os blocos alocados por /consumir
_trava = threading.Lock()


def log(msg):
    # Escreve no stdout: e assim que "docker logs" enxerga a aplicacao.
    print(msg, flush=True)


class Handler(BaseHTTPRequestHandler):
    def _responde(self, codigo, corpo, tipo="application/json"):
        dados = corpo.encode() if isinstance(corpo, str) else corpo
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(dados)))
        self.end_headers()
        self.wfile.write(dados)

    def log_message(self, fmt, *args):
        log("%s %s" % (self.address_string(), fmt % args))

    def do_GET(self):
        url = urlparse(self.path)

        if url.path == "/":
            corpo = {
                "mensagem": MENSAGEM,
                "host": socket.gethostname(),
                "modo": MODO,
                "versao": VERSAO,
            }
            self._responde(200, json.dumps(corpo, ensure_ascii=False) + "\n")

        elif url.path == "/health":
            self._responde(200, "ok\n", "text/plain")

        elif url.path == "/contador":
            try:
                os.makedirs(DADOS, exist_ok=True)
                arquivo = os.path.join(DADOS, "contador.txt")
                with _trava:
                    atual = 0
                    if os.path.exists(arquivo):
                        with open(arquivo) as f:
                            atual = int(f.read().strip() or "0")
                    atual += 1
                    with open(arquivo, "w") as f:
                        f.write(str(atual))
                self._responde(200, json.dumps({"contador": atual}) + "\n")
            except OSError as erro:
                log("erro ao gravar em %s: %s" % (DADOS, erro))
                self._responde(500, json.dumps({"erro": str(erro)}) + "\n")

        elif url.path == "/consumir":
            mb = int(parse_qs(url.query).get("mb", ["50"])[0])
            log("alocando %d MB de memoria..." % mb)
            _memoria.append(bytearray(mb * 1024 * 1024))
            total = sum(len(b) for b in _memoria) // (1024 * 1024)
            self._responde(200, json.dumps({"alocado_mb": total}) + "\n")

        elif url.path == "/crash":
            log("recebi /crash: encerrando com codigo 1")
            self._responde(200, "tchau\n", "text/plain")
            threading.Timer(0.2, lambda: os._exit(1)).start()

        else:
            self._responde(404, json.dumps({"erro": "rota nao existe"}) + "\n")


def main():
    if MODO not in ("dev", "producao"):
        log("ERRO: APP_MODO='%s' e invalido. Use 'dev' ou 'producao'." % MODO)
        sys.exit(2)
    log("api-lab %s escutando na porta %d (modo %s)" % (VERSAO, PORTA, MODO))
    servidor = ThreadingHTTPServer(("0.0.0.0", PORTA), Handler)
    try:
        servidor.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
