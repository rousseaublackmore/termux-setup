#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

require_proot_distro

pm_update

if is_ubuntu; then
  log_info "Instalando Mesa y utilidades de diagnóstico para Ubuntu..."
  pm_install mesa-utils libgl1-mesa-dri libglx-mesa0 libegl-mesa0 libgles2 libglapi-mesa
elif is_arch; then
  log_info "Instalando Mesa y utilidades de diagnóstico para Arch..."
  pm_install mesa mesa-utils mesa-demos libglvnd
else
  die "Distro no soportada: ${DISTRO_ID:-desconocida}."
fi

log_ok "Mesa instalado."
log_info "Verifica la aceleración con: gui/optimize/note20ultra/distro/verify-gpu.sh"
