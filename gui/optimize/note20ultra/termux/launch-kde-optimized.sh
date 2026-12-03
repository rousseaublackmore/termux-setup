#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../../../lib/common.sh
. "$SCRIPT_DIR/../../../../lib/common.sh"
# shellcheck source=../../../lib/gui-common.sh
. "$SCRIPT_DIR/../../../lib/gui-common.sh"

usage() {
  cat <<EOF
Uso: $0 [distro] [opciones]

Abre KDE Plasma (X11) optimizado para Note 20 Ultra / Exynos 990 / Mali-G77.

Opciones:
  -u, --user USUARIO   Inicia como ese usuario del proot
  -d, --display DISPLAY  Display X (por defecto :0)
      --no-virgl       Desactiva VirGL y usa software (llvmpipe)
      --no-pulse       Desactiva PulseAudio
      --shm            Permite MIT-SHM (por defecto se desactiva)
  -h, --help           Muestra esta ayuda

Ejemplo:
  $0 ubuntu
  $0 archlinux -u dev
EOF
}

distro="ubuntu"
user=""
display=":0"
use_virgl=1
use_pulse=1
use_shm=0
distro_set=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    -u | --user) user="${2:?Falta usuario}"; shift 2 ;;
    -d | --display) display="${2:?Falta display}"; shift 2 ;;
    --no-virgl) use_virgl=0; shift ;;
    --no-pulse) use_pulse=0; shift ;;
    --shm) use_shm=1; shift ;;
    -*) die "Opción desconocida: $1 (usa --help)" ;;
    *)
      if [ "$distro_set" -eq 0 ]; then distro="$1"; distro_set=1
      else die "Argumento extra: $1"
      fi
      shift
      ;;
  esac
done

have pkg || die "Ejecuta este script en Termux (host), no dentro de proot-distro."
have termux-x11 || die "Falta termux-x11-nightly. Ejecuta gui/termux/install-x11-deps.sh"
have proot-distro || die "Falta proot-distro."

session_cmd="$(session_command kde)"

if [ "$use_pulse" = "1" ] && have pulseaudio; then
  log_info "Iniciando PulseAudio..."
  pulseaudio --start --exit-idle-time=-1 >/dev/null 2>&1 || true
  if have pactl; then
    pactl load-module module-native-protocol-tcp \
      auth-ip-acl=127.0.0.1 auth-anonymous=1 >/dev/null 2>&1 || true
  fi
fi

if [ "$use_virgl" = "1" ]; then
  if have virgl_test_server_android; then
    if [ -e "${TMPDIR:-/tmp}/.virgl_test" ]; then
      log_info "El servidor VirGL ya está activo."
    else
      log_info "Iniciando servidor VirGL (Mali-G77)..."
      virgl_test_server_android >/tmp/virgl.log 2>&1 &
      sleep 1
    fi
  else
    log_warn "virglrenderer-android no está instalado; se usará software."
    use_virgl=0
  fi
fi

disp_num="${display#:}"
if [ -e "${TMPDIR:-/tmp}/.X${disp_num}-lock" ]; then
  log_info "termux-x11 ya parece estar corriendo en $display."
else
  log_info "Iniciando termux-x11 en $display..."
  termux-x11 "$display" >/tmp/termux-x11.log 2>&1 &
  sleep 1
fi

if have am; then
  am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity >/dev/null 2>&1 || true
fi

inner="export DISPLAY=$display XDG_RUNTIME_DIR=/tmp;"
inner+=" export KWIN_COMPOSE=N KWIN_EFFECTS_FORCE_ANIMATIONS=0 KWIN_X11_NO_SYNC_TO_VBLANK=1 KWIN_EXPLICIT_SYNC=0;"
if [ "$use_shm" != "1" ]; then
  inner+=" export QT_X11_NO_MITSHM=1;"
fi
if [ "$use_virgl" = "1" ]; then
  inner+=" export GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0;"
else
  inner+=" export GALLIUM_DRIVER=llvmpipe;"
fi
if [ "$use_pulse" = "1" ]; then
  inner+=" export PULSE_SERVER=tcp:127.0.0.1;"
fi
inner+=" if command -v dbus-launch >/dev/null 2>&1; then exec dbus-launch --exit-with-session $session_cmd; else exec $session_cmd; fi"

log_info "Abriendo KDE Plasma en '$distro' con perfil optimizado..."
log_info "Mantén Termux visible o usa el APK sharedUid para evitar el throttling de One UI 8."

if [ -n "$user" ]; then
  proot-distro login --user "$user" --shared-tmp "$distro" -- bash -c "$inner"
else
  proot-distro login --shared-tmp "$distro" -- bash -c "$inner"
fi
