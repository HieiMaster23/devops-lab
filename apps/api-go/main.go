// api-go: a mesma ideia da api-lab, escrita em Go.
//
// Ela existe para o exercicio de multi-stage build. Go compila para um
// unico binario que nao precisa de nada instalado para rodar. Entao a
// imagem final pode ter so esse binario, enquanto o compilador (centenas
// de MB) fica numa etapa de build que e descartada.
//
// Variaveis: APP_PORTA (padrao 8080), APP_MENSAGEM.
package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
)

const versao = "1.0.0"

func env(nome, padrao string) string {
	if v := os.Getenv(nome); v != "" {
		return v
	}
	return padrao
}

func main() {
	porta := env("APP_PORTA", "8080")
	mensagem := env("APP_MENSAGEM", "ola do binario Go")
	host, _ := os.Hostname()

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(map[string]string{
			"mensagem":  mensagem,
			"host":      host,
			"versao":    versao,
			"linguagem": "go",
		})
	})
	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte("ok\n"))
	})

	log.Printf("api-go %s escutando na porta %s", versao, porta)
	log.Fatal(http.ListenAndServe(":"+porta, nil))
}
