#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "$ROOT/lib/common.sh"

require_proot_distro

if is_ubuntu; then
  DISTRO_DIR="$ROOT/dev/ubuntu"
elif is_arch; then
  DISTRO_DIR="$ROOT/dev/arch"
else
  die "Distro no soportada: ${DISTRO_ID:-desconocida}. Usa Ubuntu/Debian o Arch."
fi

action="${1:-all}"
shift || true

case "$action" in
  all)
    exec bash "$DISTRO_DIR/install-all.sh"
    ;;
  base | editors)
    exec bash "$DISTRO_DIR/$action.sh"
    ;;
  languages | databases)
    exec bash "$DISTRO_DIR/$action.sh" "$@"
    ;;
  -h | --help | help)
    cat <<EOF
Uso: $0 [accion] [opciones]

Acciones:
  all                     Instala el entorno de desarrollo completo
  base                    Herramientas base (git, compiladores, etc.)
  languages [langs...]    python, node, go, rust, java, php, all
  editors                 neovim, tmux, zsh, fzf, ripgrep, fd, starship
  databases [dbs...]      sqlite, postgres, mariadb, redis, all

Ejemplos:
  ./setup.sh all
  ./setup.sh languages python node go
  ./setup.sh databases sqlite postgres
EOF
    ;;
  *)
    die "Acción desconocida: $action (usa --help)"
    ;;
esac
