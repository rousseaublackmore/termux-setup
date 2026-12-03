#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

have pkg || die "Ejecuta este script dentro de Termux, no dentro de proot-distro."

log_info "Actualizando Termux..."
pkg update -y || log_warn "pkg update falló; continúo con la instalación."

log_info "Instalando proot-distro..."
pkg install -y proot-distro

ROOTFS_BASE="${PREFIX:-/data/data/com.termux/files/usr}/var/lib/proot-distro/installed-rootfs"

install_distro() {
  local name="$1"
  if [ -d "$ROOTFS_BASE/$name" ]; then
    log_ok "$name ya está instalado."
    return 0
  fi
  log_info "Instalando $name..."
  if ! proot-distro install "$name"; then
    log_warn "No se pudo instalar $name. Revisa la red o el nombre de la distro."
  fi
}

install_distro ubuntu
install_distro archlinux

cat <<'EOF'

Listo. Próximos pasos:

  Ubuntu:
    proot-distro login ubuntu
    # dentro del entorno, desde la ruta del repo:
    ./setup.sh all

  Arch Linux:
    proot-distro login archlinux
    # dentro del entorno, desde la ruta del repo:
    ./setup.sh all

Para escritorio gráfico en Termux:X11:
    bash gui/termux/install-x11-deps.sh
    # dentro del proot:
    ./gui/setup.sh install xfce
    # de vuelta en Termux:
    ./gui/termux/launch-x11.sh ubuntu xfce

Consejo: comparte /tmp con Termux usando:
    proot-distro login ubuntu --shared-tmp
EOF
