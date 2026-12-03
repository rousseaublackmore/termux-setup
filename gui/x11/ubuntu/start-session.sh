#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../lib/common.sh
. "$SCRIPT_DIR/../../../lib/common.sh"
# shellcheck source=../../lib/gui-common.sh
. "$SCRIPT_DIR/../../lib/gui-common.sh"

require_proot_distro
is_ubuntu || die "Este script es para Ubuntu/Debian."

target="${1:-xfce}"
session="$(session_command "$target")" || die "Sesión desconocida: $target. Opciones: $(known_sessions)"

export DISPLAY="${DISPLAY:-:0}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
if [ "$XDG_RUNTIME_DIR" != "/tmp" ]; then
  mkdir -p "$XDG_RUNTIME_DIR"
  chmod 700 "$XDG_RUNTIME_DIR" 2>/dev/null || true
fi

log_info "Iniciando '$target' en DISPLAY=$DISPLAY..."
if have dbus-launch; then
  exec dbus-launch --exit-with-session "$session"
else
  log_warn "dbus-launch no está disponible; iniciando sin bus de sesión."
  exec "$session"
fi
