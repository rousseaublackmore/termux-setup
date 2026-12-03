#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_ubuntu || die "Este script es para Ubuntu/Debian."

install_python() {
  log_info "Instalando Python, pip y pipx..."
  pm_install python3 python3-pip python3-venv python3-dev pipx
  pipx ensurepath >/dev/null 2>&1 || true
  log_ok "Python $(python3 --version | awk '{print $2}') instalado."
}

install_node() {
  export NVM_DIR="$HOME/.nvm"
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    log_info "Instalando nvm..."
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
  fi
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"
  log_info "Instalando Node.js LTS con nvm..."
  nvm install --lts >/dev/null
  nvm alias default 'lts/*' >/dev/null
  nvm use default >/dev/null
  log_ok "Node $(node -v) / npm $(npm -v) instalado."
}

install_go() {
  if have go; then
    log_ok "Go ya está instalado: $(go version)"
    return 0
  fi
  local version arch tmp
  version="$(curl -fsSL 'https://go.dev/VERSION?m=text' | sed -n '1p')"
  case "$(uname -m)" in
    aarch64 | arm64) arch=arm64 ;;
    x86_64 | amd64) arch=amd64 ;;
    armv7l) arch=armv6l ;;
    *) die "Arquitectura no soportada para Go: $(uname -m)" ;;
  esac
  tmp="$(mktemp -d)"
  log_info "Descargando ${version} (${arch})..."
  curl -fsSL "https://go.dev/dl/${version}.linux-${arch}.tar.gz" -o "$tmp/go.tar.gz"
  maybe_sudo rm -rf /usr/local/go
  maybe_sudo tar -C /usr/local -xzf "$tmp/go.tar.gz"
  rm -rf "$tmp"
  add_to_profile 'export PATH="/usr/local/go/bin:$HOME/go/bin:$PATH"'
  export PATH="/usr/local/go/bin:$HOME/go/bin:$PATH"
  log_ok "Go instalado: $(go version)"
}

install_rust() {
  if have rustup; then
    log_info "Actualizando Rust..."
    rustup update
  else
    log_info "Instalando Rust con rustup..."
    curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain stable --profile default
  fi
  # shellcheck disable=SC1091
  . "$HOME/.cargo/env"
  log_ok "Rust $(rustc --version) instalado."
}

install_java() {
  log_info "Instalando OpenJDK..."
  pm_install default-jdk
  log_ok "Java instalado: $(java -version 2>&1 | sed -n '1p')"
}

install_php() {
  log_info "Instalando PHP y Composer..."
  pm_install php php-cli php-mbstring php-xml php-curl php-zip composer
  log_ok "PHP $(php -r 'echo PHP_VERSION;') instalado."
}

install_all() {
  install_python
  install_node
  install_go
  install_rust
}

main() {
  local targets=("$@")
  [ "${#targets[@]}" -gt 0 ] || targets=(python node go rust)

  pm_update

  if [ "${targets[0]}" = "all" ]; then
    install_all
    return 0
  fi

  for t in "${targets[@]}"; do
    case "$t" in
      python) install_python ;;
      node | nodejs) install_node ;;
      go | golang) install_go ;;
      rust) install_rust ;;
      java | jdk) install_java ;;
      php) install_php ;;
      *) die "Lenguaje desconocido: $t (usa: python, node, go, rust, java, php, all)" ;;
    esac
  done
}

main "$@"
