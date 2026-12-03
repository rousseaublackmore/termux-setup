#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

require_proot_distro

if ! have glxinfo; then
  die "glxinfo no está instalado. Ejecuta gui/optimize/note20ultra/distro/install-mesa.sh"
fi

log_info "Información de OpenGL:"
glxinfo -B 2>/dev/null | grep -Ei 'OpenGL renderer|OpenGL version|direct rendering' || true

if glxinfo -B 2>/dev/null | grep -qi 'virgl'; then
  log_ok "VirGL activo: la GPU Mali-G77 está renderizando."
elif glxinfo -B 2>/dev/null | grep -qi 'llvmpipe'; then
  log_warn "Estás en llvmpipe (software). Inicia virgl_test_server_android en Termux y usa GALLIUM_DRIVER=virpipe."
else
  log_warn "No se pudo confirmar VirGL. Revisa virgl_test_server_android y las variables de entorno."
fi
