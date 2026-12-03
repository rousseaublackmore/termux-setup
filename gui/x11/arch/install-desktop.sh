#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../lib/common.sh
. "$SCRIPT_DIR/../../../lib/common.sh"
# shellcheck source=../../lib/gui-common.sh
. "$SCRIPT_DIR/../../lib/gui-common.sh"

require_proot_distro
is_arch || die "Este script es para Arch Linux."

target="${1:-xfce}"

case "$target" in
  xfce | lxqt | lxde | mate | openbox | fluxbox | icewm | i3 | kde | plasma) ;;
  *) die "Sesión desconocida: $target. Opciones: $(known_sessions)" ;;
esac

pm_update

log_info "Instalando dependencias X11 comunes..."
pm_install dbus xorg-xauth xorg-xrdb xorg-setxkbmap xorg-xrandr xorg-xprop ttf-dejavu

log_info "Instalando la sesión '$target'..."
case "$target" in
  xfce)
    pm_install xfce4 xfce4-goodies
    ;;
  lxqt)
    pm_install lxqt-session lxqt-panel lxqt-config lxqt-runner qterminal
    ;;
  lxde)
    pm_install lxde-common lxsession lxpanel pcmanfm
    ;;
  mate)
    pm_install mate mate-extra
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
    pm_install i3-wm i3status dmenu xterm
    ;;
  kde | plasma)
    pm_install plasma-desktop konsole
    ;;
esac

log_ok "Sesión '$target' instalada para Arch Linux."
log_info "Iníciala desde Termux con: gui/termux/launch-x11.sh archlinux $target"
log_info "O dentro del proot con: gui/x11/arch/start-session.sh $target"
