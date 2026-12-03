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

case "$target" in
  xfce | lxqt | lxde | mate | openbox | fluxbox | icewm | i3 | kde | plasma) ;;
  *) die "Sesión desconocida: $target. Opciones: $(known_sessions)" ;;
esac

pm_update

log_info "Instalando dependencias X11 comunes..."
pm_install dbus-x11 x11-utils xauth x11-xserver-utils fonts-dejavu

log_info "Instalando la sesión '$target'..."
case "$target" in
  xfce)
    pm_install xfce4 xfce4-goodies
    ;;
  lxqt)
    pm_install lxqt lxqt-session qterminal
    ;;
  lxde)
    pm_install lxde
    ;;
  mate)
    pm_install mate-desktop-environment
    ;;
  openbox)
    pm_install openbox obconf tint2 lxterminal
    ;;
  fluxbox)
    pm_install fluxbox xterm
    ;;
  icewm)
    pm_install icewm xterm
    ;;
  i3)
    pm_install i3 i3status dmenu xterm
    ;;
  kde | plasma)
    pm_install kde-plasma-desktop konsole
    ;;
esac

log_ok "Sesión '$target' instalada para Ubuntu."
log_info "Iníciala desde Termux con: gui/termux/launch-x11.sh ubuntu $target"
log_info "O dentro del proot con: gui/x11/ubuntu/start-session.sh $target"
