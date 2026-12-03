#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

have pkg || die "Ejecuta este script en Termux (host), no dentro de proot-distro."

log_info "Instalando paquetes base en Termux..."
pkg install -y curl
pkg install -y x11-repo
pkg install -y termux-x11-nightly
pkg install -y virglrenderer-android || log_warn "No se pudo instalar virglrenderer-android."

log_warn "El APK sharedUid solo funciona con Termux de GitHub, NO con F-Droid ni Play Store."

log_info "Buscando el APK sharedUid más reciente..."
api="https://api.github.com/repos/termux/termux-x11/releases/latest"
json="$(curl -fsSL "$api")" || die "No se pudo consultar GitHub. Descarga el APK manualmente."

url="$(printf '%s\n' "$json" | grep -oE 'https://[^"]+\.apk' | grep -i 'shareduid' | sed -n '1p' || true)"
if [ -z "$url" ]; then
  log_warn "No hay APK sharedUid en este release; usando el universal normal."
  url="$(printf '%s\n' "$json" | grep -oE 'https://[^"]+\.apk' | grep -i 'universal' | sed -n '1p' || true)"
fi
[ -n "$url" ] || die "No se encontró APK. Descárgalo de https://github.com/termux/termux-x11/releases"

out="${PREFIX:-/tmp}/tmp/termux-x11-shareduid.apk"
mkdir -p "${PREFIX:-/tmp}/tmp"
log_info "Descargando: $url"
curl -fsSL "$url" -o "$out"
log_ok "APK descargado en $out"

if have tsu; then
  log_info "Instalando el APK con root (tsu)..."
  if tsu -c "pm install -r '$out'"; then
    log_ok "APK instalado. Si Android pide confirmar, acepta."
    exit 0
  fi
  log_warn "tsu no pudo instalar el APK; se abrirá el instalador."
fi

if have su; then
  log_info "Instalando el APK con root (su)..."
  if su -c "pm install -r '$out'"; then
    log_ok "APK instalado."
    exit 0
  fi
  log_warn "su no pudo instalar el APK; se abrirá el instalador."
fi

if have termux-open; then
  log_info "Abriendo el instalador de Android..."
  termux-open "$out"
else
  log_warn "Instala el APK manualmente desde: $out"
fi
