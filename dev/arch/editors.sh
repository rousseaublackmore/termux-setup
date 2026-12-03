#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_arch || die "Este script es para Arch Linux."

pm_update

log_info "Instalando editores y utilidades de shell..."
pm_install neovim tmux zsh fzf ripgrep fd starship curl

log_ok "Neovim, tmux, zsh, fzf, ripgrep, fd y Starship listos."
log_info "Para usar zsh: chsh -s \"$(command -v zsh)\" (o ejecuta 'zsh' directamente)."
