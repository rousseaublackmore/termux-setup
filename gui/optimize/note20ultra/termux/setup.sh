#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

usage() {
  cat <<EOF
Uso: $0 [accion] [argumentos]

Orquesta la parte de Termux (host) del perfil Note 20 Ultra.

Acciones:
  all                 Instala X11 sharedUid + virgl y aplica tweaks de root
  install             Instala dependencias de X11 y el APK sharedUid
  tweaks              Aplica tweaks de root (phantom killer, whitelist, wakelock)
  launch [distro]     Abre KDE optimizado (pasa opciones a launch-kde-optimized.sh)
  status              Muestra el estado del equipo y de los componentes
  help                Muestra esta ayuda

Ejemplos:
  $0 status
  $0 all
  $0 launch ubuntu
  $0 launch archlinux -u dev
EOF
}

ensure_host() {
  if ! have pkg; then
    if [ -f /etc/os-release ]; then
      die "Estás dentro de proot-distro. Sal con 'exit' y ejecuta este script en Termux."
    fi
    die "Este script debe ejecutarse en Termux (host), no en otro Linux."
  fi
}

have_root_tool() {
  have tsu || have su
}

show_status() {
  local model android oneui installer renderer

  model="$(getprop ro.product.model 2>/dev/null || true)"
  android="$(getprop ro.build.version.release 2>/dev/null || true)"
  oneui="$(getprop ro.build.version.oneui 2>/dev/null || true)"

  log_info "Equipo: ${model:-desconocido}"
  log_info "Android: ${android:-desconocido}${oneui:+ / One UI $oneui}"
  log_info "Arquitectura: $(uname -m)"

  if have termux-x11; then
    log_ok "termux-x11-nightly instalado."
  else
    log_warn "termux-x11-nightly no instalado."
  fi

  if have virgl_test_server_android; then
    log_ok "virglrenderer-android instalado."
  else
    log_warn "virglrenderer-android no instalado."
  fi

  if have_root_tool; then
    log_ok "Herramienta de root detectada ($(command -v tsu || command -v su))."
  else
    log_warn "No hay tsu/su. Instala 'pkg install tsu' para los tweaks de root."
  fi

  if pm list packages 2>/dev/null | grep -qx 'package:com.termux.x11'; then
    if dumpsys package com.termux.x11 2>/dev/null | grep -qi 'sharedUserId=com.termux'; then
      log_ok "Termux:X11 sharedUid detectado."
    else
      log_warn "Termux:X11 instalado, pero no se pudo confirmar sharedUid."
    fi
  else
    log_warn "Termux:X11 no instalado."
  fi

  installer="$(pm list packages -i com.termux 2>/dev/null | sed -n 's/.*installer=//p' | sed -n '1p' || true)"
  case "$installer" in
    *vending* | *fdroid*)
      log_warn "Termux viene de '$installer'; sharedUid NO funcionará. Usa el APK de GitHub."
      ;;
    "")
      log_info "No se pudo determinar el instalador de Termux."
      ;;
    *)
      log_info "Instalador de Termux: $installer"
      ;;
  esac

  if have glxinfo; then
    renderer="$(glxinfo -B 2>/dev/null | grep -i 'OpenGL renderer' | sed -n '1p' || true)"
    [ -n "$renderer" ] && log_info "$renderer"
  fi
}

run_install() {
  log_info "Paso 1: dependencias de X11 y APK sharedUid."
  bash "$SCRIPT_DIR/install-shareduid-x11.sh"
}

run_tweaks() {
  if ! have_root_tool; then
    log_warn "Root no disponible; se omiten los tweaks. Instala tsu y concede root."
    return 0
  fi
  log_info "Paso 2: tweaks de root."
  if ! bash "$SCRIPT_DIR/root-tweaks.sh"; then
    log_warn "Los tweaks de root fallaron o se canceló el permiso."
  fi
}

action="${1:-all}"
shift || true

case "$action" in
  all)
    ensure_host
    run_install
    run_tweaks
    log_ok "Termux preparado."
    log_info "Siguiente paso, dentro del proot:"
    log_info "  ./gui/optimize/note20ultra/distro/setup.sh all"
    log_info "Después, desde Termux:"
    log_info "  $0 launch ubuntu"
    ;;
  install | x11 | deps)
    ensure_host
    run_install
    ;;
  tweaks | root)
    ensure_host
    run_tweaks
    ;;
  launch)
    ensure_host
    exec bash "$SCRIPT_DIR/launch-kde-optimized.sh" "$@"
    ;;
  status)
    ensure_host
    show_status
    ;;
  -h | --help | help)
    usage
    ;;
  *)
    die "Acción desconocida: $action (usa --help)"
    ;;
esac
