export DISPLAY=:1
export XDG_RUNTIME_DIR=/tmp/runtime-z
export KWIN_COMPOSE=N
mkdir -p "$XDG_RUNTIME_DIR" && chmod 700 "$XDG_RUNTIME_DIR"
dbus-launch --exit-with-session startplasma-x11