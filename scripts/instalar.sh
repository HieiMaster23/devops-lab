#!/usr/bin/env bash
# instalar.sh: instala as ferramentas do curso.
#
# Funciona em dois lugares:
#   - no Codespaces (roda sozinho quando o container e criado);
#   - numa VM Ubuntu/Debian sua, via SSH: bash scripts/instalar.sh
#
# E idempotente: pode rodar quantas vezes quiser. O que ja estiver na
# versao certa e pulado. Para atualizar uma ferramenta, mude a versao
# abaixo e rode de novo.
set -euo pipefail

# Versoes fixas: todo mundo que clonar o repositorio tem o mesmo ambiente.
# kubectl acompanha a versao do Kubernetes que o kind sobe (o kind v0.31 sobe o
# Kubernetes v1.35; cliente e cluster podem diferir em no maximo uma versao).
KUBECTL_VERSAO="v1.35.0"
KIND_VERSAO="v0.31.0"
HELM_VERSAO="v3.18.4"
TERRAFORM_VERSAO="1.13.5"
ARGOCD_VERSAO="v3.1.0"
HADOLINT_VERSAO="v2.14.0"

DESTINO="/usr/local/bin"
RAIZ="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
pula() { printf '\033[2m    %s ja instalado (%s)\033[0m\n' "$1" "$2"; }

# Usa sudo so quando nao somos root.
if [ "$(id -u)" -eq 0 ]; then SUDO=""; else SUDO="sudo"; fi

case "$(uname -m)" in
  x86_64 | amd64)  ARCH="amd64"; ARCH_HADOLINT="x86_64" ;;
  aarch64 | arm64) ARCH="arm64"; ARCH_HADOLINT="arm64" ;;
  *) echo "Arquitetura $(uname -m) nao suportada" >&2; exit 1 ;;
esac

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

baixa() { curl -fsSL --retry 3 -o "$2" "$1"; }

# Se uma ferramenta falhar (rede, versao que sumiu), as outras seguem e o
# resumo no final diz o que faltou.
FALHARAM=()
tenta() { # tenta <nome> <funcao>
  if ! "$2"; then
    printf '\033[31m    falhou: %s\033[0m\n' "$1"
    FALHARAM+=("$1")
  fi
}

instala_binario() { # instala_binario <arquivo> <nome>
  $SUDO install -m 0755 "$1" "$DESTINO/$2"
}

# --- pacotes basicos -------------------------------------------------------
info "Pacotes basicos (curl, unzip, git, jq, pipx)"
if ! command -v unzip >/dev/null || ! command -v jq >/dev/null || ! command -v pipx >/dev/null; then
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq curl ca-certificates unzip git jq pipx bash-completion >/dev/null
else
  pula "pacotes basicos" "ok"
fi

# --- Docker ---------------------------------------------------------------
# No Codespaces o Docker vem pelo devcontainer. Numa VM, instalamos com o
# script oficial da Docker (get.docker.com) e colocamos seu usuario no
# grupo docker, para nao precisar de sudo em todo comando.
info "Docker"
if command -v docker >/dev/null; then
  pula docker "$(docker --version | cut -d' ' -f3 | tr -d ,)"
else
  baixa https://get.docker.com "$TMP/get-docker.sh" || return 1
  $SUDO sh "$TMP/get-docker.sh"
  if [ "$(id -u)" -ne 0 ]; then
    $SUDO usermod -aG docker "$USER"
    echo "    Saia e entre de novo no SSH para o grupo docker valer."
  fi
fi

# --- kubectl --------------------------------------------------------------
instala_kubectl() {
  info "kubectl $KUBECTL_VERSAO"
  if command -v kubectl >/dev/null && kubectl version --client 2>/dev/null | grep -q "$KUBECTL_VERSAO"; then
    pula kubectl "$KUBECTL_VERSAO"
  else
    baixa "https://dl.k8s.io/release/$KUBECTL_VERSAO/bin/linux/$ARCH/kubectl" "$TMP/kubectl" || return 1
    instala_binario "$TMP/kubectl" kubectl
  fi
}
tenta kubectl instala_kubectl

# --- kind (Kubernetes dentro de containers Docker) ------------------------
instala_kind() {
  info "kind $KIND_VERSAO"
  if command -v kind >/dev/null && kind version | grep -q "$KIND_VERSAO"; then
    pula kind "$KIND_VERSAO"
  else
    baixa "https://github.com/kubernetes-sigs/kind/releases/download/$KIND_VERSAO/kind-linux-$ARCH" "$TMP/kind" || return 1
    instala_binario "$TMP/kind" kind
  fi
}
tenta kind instala_kind

# --- Helm -----------------------------------------------------------------
instala_helm() {
  info "helm $HELM_VERSAO"
  if command -v helm >/dev/null && helm version --short 2>/dev/null | grep -q "$HELM_VERSAO"; then
    pula helm "$HELM_VERSAO"
  else
    baixa "https://get.helm.sh/helm-$HELM_VERSAO-linux-$ARCH.tar.gz" "$TMP/helm.tgz" || return 1
    tar -xzf "$TMP/helm.tgz" -C "$TMP" || return 1
    instala_binario "$TMP/linux-$ARCH/helm" helm
  fi
}
tenta helm instala_helm

# --- Terraform ------------------------------------------------------------
instala_terraform() {
  info "terraform $TERRAFORM_VERSAO"
  if command -v terraform >/dev/null && terraform version | head -1 | grep -q "v$TERRAFORM_VERSAO"; then
    pula terraform "$TERRAFORM_VERSAO"
  else
    baixa "https://releases.hashicorp.com/terraform/$TERRAFORM_VERSAO/terraform_${TERRAFORM_VERSAO}_linux_$ARCH.zip" "$TMP/tf.zip" || return 1
    unzip -q -o "$TMP/tf.zip" -d "$TMP" || return 1
    instala_binario "$TMP/terraform" terraform
  fi
}
tenta terraform instala_terraform

# --- Argo CD CLI ----------------------------------------------------------
instala_argocd() {
  info "argocd $ARGOCD_VERSAO"
  if command -v argocd >/dev/null && argocd version --client --short 2>/dev/null | grep -q "$ARGOCD_VERSAO"; then
    pula argocd "$ARGOCD_VERSAO"
  else
    baixa "https://github.com/argoproj/argo-cd/releases/download/$ARGOCD_VERSAO/argocd-linux-$ARCH" "$TMP/argocd" || return 1
    instala_binario "$TMP/argocd" argocd
  fi
}
tenta argocd instala_argocd

# --- hadolint (revisa Dockerfiles) ----------------------------------------
instala_hadolint() {
  info "hadolint $HADOLINT_VERSAO"
  if command -v hadolint >/dev/null && hadolint --version | grep -q "${HADOLINT_VERSAO#v}"; then
    pula hadolint "$HADOLINT_VERSAO"
  else
    baixa "https://github.com/hadolint/hadolint/releases/download/$HADOLINT_VERSAO/hadolint-linux-$ARCH_HADOLINT" "$TMP/hadolint" || return 1
    instala_binario "$TMP/hadolint" hadolint
  fi
}
tenta hadolint instala_hadolint

# --- Ansible (via pipx, isolado do Python do sistema) ---------------------
instala_ansible() {
  info "ansible"
  export PATH="$HOME/.local/bin:$PATH"
  if command -v ansible >/dev/null; then
    pula ansible "$(ansible --version | head -1 | sed 's/.*core //; s/]//')"
  else
    pipx install --include-deps ansible-core >/dev/null
  fi
}
tenta ansible instala_ansible

# --- o comando lab e atalhos no terminal ----------------------------------
info "comando lab"
$SUDO ln -sf "$RAIZ/bin/lab" "$DESTINO/lab"
chmod +x "$RAIZ/bin/lab" "$RAIZ"/modulos/*/*/*.sh 2>/dev/null || true

BLOCO_INICIO="# >>> devops-lab >>>"
if ! grep -q "$BLOCO_INICIO" "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<'EOF'
# >>> devops-lab >>>
export PATH="$HOME/.local/bin:$PATH"
alias k=kubectl
source <(kubectl completion bash 2>/dev/null)
complete -o default -F __start_kubectl k
source <(kind completion bash 2>/dev/null)
source <(helm completion bash 2>/dev/null)
# <<< devops-lab <<<
EOF
fi

echo
if [ "${#FALHARAM[@]}" -gt 0 ]; then
  printf '\033[31mNao instalou: %s\033[0m\n' "${FALHARAM[*]}"
  echo "Rode o script de novo. Se continuar, veja a mensagem de erro acima."
fi
info "Pronto. Abra um terminal novo (ou rode: source ~/.bashrc) e depois: lab doutor"
