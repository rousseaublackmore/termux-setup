#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_ubuntu || die "Este script es para Ubuntu/Debian."

pm_update

log_info "Instalando herramientas base de desarrollo..."
pm_install \
  build-essential pkg-config \
  curl wget git ca-certificates gnupg lsb-release \
  unzip zip tar xz-utils \
  vim nano less \
  htop tree jq \
  ripgrep fd-find fzf \
  tmux screen \
  openssh-client \
  make cmake ninja-build

if have fdfind && ! have fd; then
  maybe_sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
fi

log_ok "Herramientas base instaladas."
