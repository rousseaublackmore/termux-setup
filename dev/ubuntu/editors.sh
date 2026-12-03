#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_ubuntu || die "Este script es para Ubuntu/Debian."

pm_update

log_info "Instalando editores y utilidades de shell..."
pm_install neovim tmux zsh fzf ripgrep fd-find curl

if have fdfind && ! have fd; then
  maybe_sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
fi

if ! have starship; then
  log_info "Instalando Starship..."
  curl -fsSL https://starship.rs/install.sh | sh -s -- -y
fi

log_ok "Neovim, tmux, zsh, fzf, ripgrep, fd y Starship listos."
log_info "Para usar zsh: chsh -s \"$(command -v zsh)\" (o ejecuta 'zsh' directamente)."
