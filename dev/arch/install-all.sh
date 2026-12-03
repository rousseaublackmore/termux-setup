#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_arch || die "Este script es para Arch Linux."

pm_update
export TERMUX_SETUP_SKIP_UPDATE=1

bash "$SCRIPT_DIR/base.sh"
bash "$SCRIPT_DIR/languages.sh" all
bash "$SCRIPT_DIR/editors.sh"
bash "$SCRIPT_DIR/databases.sh" sqlite

log_ok "Setup de desarrollo para Arch Linux completado."
log_info "Recarga tu shell con: source ~/.profile"
