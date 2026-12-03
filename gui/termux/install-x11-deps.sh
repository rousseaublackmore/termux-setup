#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../lib/common.sh
. "$SCRIPT_DIR/../../lib/common.sh"

have pkg || die "Ejecuta este script en Termux (host), no dentro de proot-distro."

log_info "Actualizando Termux..."
pkg update -y || log_warn "pkg update falló; continúo con la instalación."

log_info "Instalando repositorio y paquetes de Termux:X11..."
pkg install -y x11-repo
pkg install -y termux-x11-nightly pulseaudio curl

if [ "${INSTALL_VIRGL:-1}" = "1" ]; then
  log_info "Instalando soporte de aceleración virgl (opcional)..."
  pkg install -y virglrenderer-android || log_warn "No se pudo instalar virglrenderer-android."
fi

log_ok "Paquetes de Termux listos."

cat <<'EOF'

Falta instalar la app Termux:X11 (APK), que es la que muestra el escritorio.
Descárgala desde:
  https://github.com/termux/termux-x11/releases

Elige el APK universal o arm64-v8a según tu dispositivo.

Luego instala una sesión dentro del proot y lánzala desde Termux:
  gui/termux/launch-x11.sh ubuntu xfce
  gui/termux/launch-x11.sh archlinux kde
EOF

if [ "${INSTALL_APK:-0}" = "1" ] && have curl; then
  log_info "Buscando el APK universal más reciente..."
  url="$(curl -fsSL https://api.github.com/repos/termux/termux-x11/releases/latest \
    | grep -oE 'https://[^"]+\.apk' | grep -i universal | sed -n '1p')"
  if [ -n "$url" ]; then
    out="${PREFIX:-/tmp}/tmp/termux-x11-universal.apk"
    curl -fsSL "$url" -o "$out"
    log_ok "APK descargado en $out"
    if have termux-open; then
      termux-open "$out" || log_warn "Abre el APK manualmente desde $out"
    fi
  else
    log_warn "No se encontró el APK automáticamente; usa el enlace de releases."
  fi
fi
