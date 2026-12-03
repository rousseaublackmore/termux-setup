#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

have pkg || die "Ejecuta este script en Termux (host), no dentro de proot-distro."

run_root() {
  if have tsu; then
    tsu -c "$*"
  elif have su; then
    su -c "$*"
  else
    return 1
  fi
}

if ! run_root true >/dev/null 2>&1; then
  die "No hay root disponible. Instala 'pkg install tsu' y concede permisos de superusuario."
fi

log_info "Desactivando el phantom process killer..."
run_root "settings put global settings_enable_monitor_phantom_procs false" \
  || log_warn "No se pudo cambiar settings_enable_monitor_phantom_procs."
run_root "cmd device_config put activity_manager max_phantom_processes 2147483647" \
  || log_warn "No se pudo cambiar max_phantom_processes."

log_info "Excluyendo Termux y Termux:X11 de la optimización de batería..."
run_root "dumpsys deviceidle whitelist +com.termux" >/dev/null 2>&1 \
  || log_warn "No se pudo añadir com.termux a la whitelist."
run_root "dumpsys deviceidle whitelist +com.termux.x11" >/dev/null 2>&1 \
  || log_warn "No se pudo añadir com.termux.x11 a la whitelist."

if have termux-wake-lock; then
  termux-wake-lock || true
  log_ok "Wakelock de Termux activado."
else
  log_warn "Instala termux-api y la app Termux:API para usar termux-wake-lock."
fi

log_ok "Tweaks de root aplicados."
log_info "En One UI 8 la mayor mejora viene del APK sharedUid de Termux:X11."
log_info "Para que se apliquen al arrancar, usa Termux:Boot con ~/.termux/boot/00-root-tweaks.sh."
