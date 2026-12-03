#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$ROOT/../lib/common.sh"
# shellcheck source=lib/gui-common.sh
. "$ROOT/lib/gui-common.sh"

action="${1:-list}"
shift || true

case "$action" in
  -h | --help | help)
    cat <<EOF
Uso: $0 <accion> [sesion]

Acciones:
  list                Muestra las sesiones soportadas
  install <sesion>    Instala el escritorio/gestor dentro del proot
  start <sesion>      Inicia la sesión en Termux:X11

Sesiones: $(known_sessions)

Desde Termux (host) el flujo recomendado es:
  gui/termux/install-x11-deps.sh
  gui/termux/launch-x11.sh <ubuntu|archlinux> <sesion>
EOF
    exit 0
    ;;
esac

require_proot_distro

if is_ubuntu; then
  DISTRO_DIR="$ROOT/x11/ubuntu"
elif is_arch; then
  DISTRO_DIR="$ROOT/x11/arch"
else
  die "Distro no soportada: ${DISTRO_ID:-desconocida}. Usa Ubuntu/Debian o Arch."
fi

case "$action" in
  list)
    log_info "Sesiones soportadas: $(known_sessions)"
    log_info "Instala una con: $0 install <sesion>"
    log_info "Iníciala con: $0 start <sesion> (Termux:X11 debe estar corriendo)"
    ;;
  install)
    exec bash "$DISTRO_DIR/install-desktop.sh" "${1:-xfce}"
    ;;
  start)
    exec bash "$DISTRO_DIR/start-session.sh" "${1:-xfce}"
    ;;
  *)
    die "Acción desconocida: $action (usa --help)"
    ;;
esac
