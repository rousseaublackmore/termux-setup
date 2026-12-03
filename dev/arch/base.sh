#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_arch || die "Este script es para Arch Linux."

pm_update

log_info "Instalando herramientas base de desarrollo..."
pm_install \
  base-devel \
  curl wget git ca-certificates gnupg \
  unzip zip tar xz \
  vim nano less \
  htop tree jq \
  ripgrep fd fzf \
  tmux screen \
  openssh \
  make cmake ninja

log_ok "Herramientas base instaladas."
