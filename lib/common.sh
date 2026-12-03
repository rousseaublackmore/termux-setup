#!/usr/bin/env bash
set -euo pipefail

if [ -t 1 ]; then
  C_RESET=$'\033[0m'
  C_INFO=$'\033[1;34m'
  C_OK=$'\033[1;32m'
  C_WARN=$'\033[1;33m'
  C_ERR=$'\033[1;31m'
else
  C_RESET=""
  C_INFO=""
  C_OK=""
  C_WARN=""
  C_ERR=""
fi

log_info() { printf '%s[INFO]%s %s\n' "$C_INFO" "$C_RESET" "$*"; }
log_ok()   { printf '%s[ OK ]%s %s\n' "$C_OK" "$C_RESET" "$*"; }
log_warn() { printf '%s[WARN]%s %s\n' "$C_WARN" "$C_RESET" "$*"; }
log_err()  { printf '%s[ERR ]%s %s\n' "$C_ERR" "$C_RESET" "$*" >&2; }

die() { log_err "$*"; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

require_proot_distro() {
  [ -f /etc/os-release ] || die "No se encontró /etc/os-release; ¿estás dentro de proot-distro?"
  # shellcheck disable=SC1091
  . /etc/os-release
  DISTRO_ID="${ID:-}"
}

is_ubuntu() { [ "${DISTRO_ID:-}" = "ubuntu" ] || [ "${DISTRO_ID:-}" = "debian" ]; }
is_arch()   { [ "${DISTRO_ID:-}" = "arch" ] || [ "${DISTRO_ID:-}" = "archarm" ]; }

detect_pm() {
  if have apt-get; then
    printf 'apt'
  elif have pacman; then
    printf 'pacman'
  else
    die "Gestor de paquetes no soportado (ni apt ni pacman)."
  fi
}

pm_update() {
  if [ "${TERMUX_SETUP_SKIP_UPDATE:-0}" = "1" ]; then
    log_info "Actualización de paquetes omitida (TERMUX_SETUP_SKIP_UPDATE=1)."
    return 0
  fi
  case "$(detect_pm)" in
    apt)
      log_info "Actualizando índices de apt..."
      DEBIAN_FRONTEND=noninteractive apt-get update -y
      ;;
    pacman)
      log_info "Sincronizando y actualizando pacman..."
      pacman -Syu --noconfirm --needed
      ;;
  esac
}

pm_install() {
  [ "$#" -gt 0 ] || return 0
  case "$(detect_pm)" in
    apt)
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$@"
      ;;
    pacman)
      pacman -S --noconfirm --needed "$@"
      ;;
  esac
}

maybe_sudo() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  elif have sudo; then
    sudo "$@"
  else
    die "Se requieren privilegios de root o sudo para: $*"
  fi
}

add_to_profile() {
  local line="$1"
  [ -f "$HOME/.profile" ] || touch "$HOME/.profile"
  grep -Fxq "$line" "$HOME/.profile" || printf '%s\n' "$line" >> "$HOME/.profile"
}
