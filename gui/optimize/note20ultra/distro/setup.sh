#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

usage() {
  cat <<EOF
Uso: $0 [accion]

Orquesta la parte de la distro (proot) del perfil Note 20 Ultra.

Acciones:
  all                 Instala Mesa, optimiza KDE si existe y verifica la GPU
  mesa                Instala Mesa y utilidades de diagnóstico
  kde                 Optimiza KDE Plasma (requiere tenerlo instalado)
  install-kde         Instala KDE Plasma usando gui/setup.sh
  verify              Comprueba si VirGL/Mali está activo
  status              Muestra distro, KDE, Mesa, DISPLAY y estado del compositor
  help                Muestra esta ayuda

Ejemplos:
  $0 status
  $0 all
  $0 install-kde
  $0 verify
EOF
}

ensure_proot() {
  [ -f /etc/os-release ] || die "Ejecuta este script dentro de proot-distro, no en Termux."
  require_proot_distro
  if ! is_ubuntu && ! is_arch; then
    die "Distro no soportada: ${DISTRO_ID:-desconocida}. Usa Ubuntu/Debian o Arch."
  fi
}

kde_installed() {
  have kwriteconfig6 || have kwriteconfig5 || have plasmashell || have startplasma-x11
}

kde_read() {
  local file="$1" group="$2" key="$3"
  if have kreadconfig6; then
    kreadconfig6 --file "$file" --group "$group" --key "$key"
  elif have kreadconfig5; then
    kreadconfig5 --file "$file" --group "$group" --key "$key"
  else
    return 1
  fi
}

show_status() {
  local renderer comp

  log_info "Distro: ${PRETTY_NAME:-$DISTRO_ID}"
  log_info "Arquitectura: $(uname -m)"

  if kde_installed; then
    log_ok "KDE Plasma detectado."
  else
    log_warn "KDE Plasma no detectado. Instálalo con: $0 install-kde"
  fi

  if have glxinfo; then
    renderer="$(glxinfo -B 2>/dev/null | grep -i 'OpenGL renderer' | sed -n '1p' || true)"
    [ -n "$renderer" ] && log_info "$renderer"
  else
    log_warn "Mesa/glxinfo no instalado. Ejecuta: $0 mesa"
  fi

  if [ -n "${DISPLAY:-}" ]; then
    log_info "DISPLAY=$DISPLAY"
  else
    log_warn "DISPLAY no definido (normal fuera de una sesión X11)."
  fi

  comp="$(kde_read kwinrc Compositing Enabled 2>/dev/null || true)"
  case "$comp" in
    false)
      log_ok "Compositor de KWin desactivado."
      ;;
    "")
      log_info "No se pudo leer el estado del compositor (KDE puede no estar configurado)."
      ;;
    *)
      log_warn "Compositor de KWin activo ($comp). Ejecuta: $0 kde"
      ;;
  esac
}

run_mesa() {
  bash "$SCRIPT_DIR/install-mesa.sh"
}

run_kde() {
  if ! kde_installed; then
    die "KDE no está instalado. Ejecuta: $0 install-kde"
  fi
  bash "$SCRIPT_DIR/kde-optimize.sh"
}

run_install_kde() {
  local gui_setup="$SCRIPT_DIR/../../../setup.sh"
  [ -f "$gui_setup" ] || die "No se encontró gui/setup.sh en $gui_setup"
  bash "$gui_setup" install kde
}

run_verify() {
  bash "$SCRIPT_DIR/verify-gpu.sh"
}

action="${1:-all}"
shift || true

case "$action" in
  all)
    ensure_proot
    run_mesa
    if kde_installed; then
      run_kde
    else
      log_warn "KDE no detectado; se omite la optimización. Instálalo con: $0 install-kde"
    fi
    if [ -n "${DISPLAY:-}" ] && have glxinfo; then
      run_verify
    else
      log_info "Verificación de GPU pendiente. Cuando abras la sesión ejecuta: $0 verify"
    fi
    log_ok "Orquestación de la distro completada."
    ;;
  mesa)
    ensure_proot
    run_mesa
    ;;
  kde)
    ensure_proot
    run_kde
    ;;
  install-kde)
    ensure_proot
    run_install_kde
    ;;
  verify)
    ensure_proot
    run_verify
    ;;
  status)
    ensure_proot
    show_status
    ;;
  -h | --help | help)
    usage
    ;;
  *)
    die "Acción desconocida: $action (usa --help)"
    ;;
esac
