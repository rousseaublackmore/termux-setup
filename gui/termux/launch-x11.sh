#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../lib/common.sh
. "$SCRIPT_DIR/../../lib/common.sh"
# shellcheck source=../lib/gui-common.sh
. "$SCRIPT_DIR/../lib/gui-common.sh"

usage() {
  cat <<EOF
Uso: $0 [distro] [sesion] [opciones]

Abre una sesión gráfica dentro de proot-distro y la muestra en la app Termux:X11.

Distros: ubuntu (por defecto), archlinux
Sesiones: $(known_sessions)

Opciones:
  -u, --user USUARIO     Inicia sesión como ese usuario del proot
  -d, --display DISPLAY  Display de X (por defecto :0)
      --pulse            Inicia/usa PulseAudio (por defecto)
      --no-pulse         No usar PulseAudio
      --virgl            Inicia servidor virgl y activa aceleración (experimental)
  -h, --help             Muestra esta ayuda

Ejemplos:
  $0
  $0 ubuntu xfce
  $0 archlinux kde
  $0 ubuntu i3 --no-pulse
  $0 ubuntu xfce -u dev
EOF
}

distro="ubuntu"
session="xfce"
user=""
display=":0"
start_pulse="${START_PULSE:-1}"
start_virgl="${START_VIRGL:-0}"
distro_set=0
session_set=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h | --help)
      usage
      exit 0
      ;;
    -u | --user)
      user="${2:?Falta el usuario para --user}"
      shift 2
      ;;
    -d | --display)
      display="${2:?Falta el valor para --display}"
      shift 2
      ;;
    --pulse)
      start_pulse=1
      shift
      ;;
    --no-pulse)
      start_pulse=0
      shift
      ;;
    --virgl)
      start_virgl=1
      shift
      ;;
    -*)
      die "Opción desconocida: $1 (usa --help)"
      ;;
    *)
      if [ "$distro_set" -eq 0 ]; then
        distro="$1"
        distro_set=1
      elif [ "$session_set" -eq 0 ]; then
        session="$1"
        session_set=1
      else
        die "Argumento extra: $1"
      fi
      shift
      ;;
  esac
done

have pkg || die "Ejecuta este script en Termux (host), no dentro de proot-distro."
have termux-x11 || die "Falta termux-x11-nightly. Ejecuta: gui/termux/install-x11-deps.sh"
have proot-distro || die "Falta proot-distro. Ejecuta: termux/install-proot-distro.sh"

session_cmd="$(session_command "$session")" || die "Sesión desconocida: $session. Opciones: $(known_sessions)"

if [ "$start_pulse" = "1" ] && have pulseaudio; then
  log_info "Iniciando PulseAudio..."
  pulseaudio --start --exit-idle-time=-1 >/dev/null 2>&1 || true
  if have pactl; then
    pactl load-module module-native-protocol-tcp \
      auth-ip-acl=127.0.0.1 auth-anonymous=1 >/dev/null 2>&1 || true
  fi
fi

if [ "$start_virgl" = "1" ] && have virgl_test_server_android; then
  log_info "Iniciando servidor virgl..."
  virgl_test_server_android >/tmp/virgl.log 2>&1 &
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
if [ "$start_pulse" = "1" ]; then
  inner+=" export PULSE_SERVER=tcp:127.0.0.1;"
fi
if [ "$start_virgl" = "1" ]; then
  inner+=" export GALLIUM_DRIVER=virpipe VTEST_SOCKET_NAME=/tmp/.virgl_test;"
fi
inner+=" if command -v dbus-launch >/dev/null 2>&1; then exec dbus-launch --exit-with-session $session_cmd; else exec $session_cmd; fi"

log_info "Abriendo '$session' en '$distro' por Termux:X11 (DISPLAY=$display)..."
if [ -n "$user" ]; then
  proot-distro login --user "$user" --shared-tmp "$distro" -- bash -c "$inner"
else
  proot-distro login --shared-tmp "$distro" -- bash -c "$inner"
fi
