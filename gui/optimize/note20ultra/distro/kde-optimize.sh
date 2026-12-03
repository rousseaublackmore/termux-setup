#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"

require_proot_distro

kc="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
[ -n "$kc" ] || die "No se encontró kwriteconfig5/6. Instala KDE Plasma primero."

backup() {
  local f="$1"
  if [ -f "$f" ]; then
    cp -a "$f" "$f.bak.$(date +%s)"
  fi
}

set_kde() {
  local file="$1" group="$2" key="$3" value="$4"
  "$kc" --file "$file" --group "$group" --key "$key" "$value"
}

mkdir -p "$HOME/.config"
backup "$HOME/.config/kwinrc"
backup "$HOME/.config/kdeglobals"
backup "$HOME/.config/baloofilerc"
backup "$HOME/.config/kscreenlockerrc"

log_info "Desactivando compositor y efectos de KWin..."
set_kde kwinrc Compositing Enabled false
set_kde kwinrc Compositing AnimationSpeed 0
set_kde kwinrc Plugins blurEnabled false
set_kde kwinrc Plugins contrastEnabled false
set_kde kwinrc Plugins slideEnabled false
set_kde kwinrc Plugins zoomEnabled false
set_kde kwinrc Plugins kwin4_effect_fadeEnabled false
set_kde kwinrc Plugins kwin4_effect_scaleEnabled false
set_kde kwinrc Plugins kwin4_effect_translucencyEnabled false

log_info "Desactivando animaciones globales..."
set_kde kdeglobals KDE AnimationDurationFactor 0
set_kde kdeglobals KDE SingleClick false

log_info "Desactivando el indexador Baloo..."
set_kde baloofilerc "Basic Settings" Indexing-Enabled false
if have balooctl6; then
  balooctl6 disable >/dev/null 2>&1 || true
elif have balooctl; then
  balooctl disable >/dev/null 2>&1 || true
fi

log_info "Deteniendo Akonadi (PIM) si está activo..."
if have akonadictl; then
  akonadictl stop >/dev/null 2>&1 || true
fi

log_info "Desactivando bloqueo de pantalla y splash..."
set_kde kscreenlockerrc Daemon Autolock false
set_kde ksplashrc KSplash Engine none

if have qdbus6; then
  qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
elif have qdbus; then
  qdbus org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi

log_ok "KDE optimizado para Termux:X11 (compositor y efectos desactivados)."
log_info "Reinicia la sesión de Plasma para aplicar los cambios."
