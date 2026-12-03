known_sessions() {
  printf '%s\n' "xfce lxqt lxde mate openbox fluxbox icewm i3 kde"
}

session_command() {
  case "${1:-}" in
    xfce) printf '%s\n' "startxfce4" ;;
    lxqt) printf '%s\n' "startlxqt" ;;
    lxde) printf '%s\n' "startlxde" ;;
    mate) printf '%s\n' "mate-session" ;;
    openbox) printf '%s\n' "openbox-session" ;;
    fluxbox) printf '%s\n' "startfluxbox" ;;
    icewm) printf '%s\n' "icewm-session" ;;
    i3) printf '%s\n' "i3" ;;
    kde | plasma) printf '%s\n' "startplasma-x11" ;;
    *) return 1 ;;
  esac
}
