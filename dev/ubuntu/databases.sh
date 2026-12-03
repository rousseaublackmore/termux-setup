#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
. "$SCRIPT_DIR/../lib/common.sh"

require_proot_distro
is_ubuntu || die "Este script es para Ubuntu/Debian."

install_sqlite() {
  log_info "Instalando SQLite..."
  pm_install sqlite3 libsqlite3-dev
  log_ok "SQLite instalado."
}

install_postgres() {
  log_info "Instalando PostgreSQL..."
  pm_install postgresql postgresql-contrib libpq-dev
  log_ok "PostgreSQL instalado."
  log_info "proot no usa systemd; inicia el cluster manualmente con:"
  log_info "  pg_ctlcluster $(ls /etc/postgresql 2>/dev/null | tail -n1) main start"
}

install_mariadb() {
  log_info "Instalando MariaDB..."
  pm_install mariadb-server libmariadb-dev
  log_ok "MariaDB instalado."
  log_info "proot no usa systemd; inicia el servidor manualmente con:"
  log_info "  service mariadb start   (alternativa: mysqld_safe &)"
}

install_redis() {
  log_info "Instalando Redis..."
  pm_install redis-server
  log_ok "Redis instalado."
  log_info "proot no usa systemd; inicia el servidor manualmente con:"
  log_info "  redis-server --daemonize yes"
}

install_all() {
  install_sqlite
  install_postgres
  install_mariadb
  install_redis
}

main() {
  local targets=("$@")
  [ "${#targets[@]}" -gt 0 ] || targets=(sqlite)

  pm_update

  if [ "${targets[0]}" = "all" ]; then
    install_all
    return 0
  fi

  for t in "${targets[@]}"; do
    case "$t" in
      sqlite) install_sqlite ;;
      postgres | postgresql) install_postgres ;;
      mariadb | mysql) install_mariadb ;;
      redis) install_redis ;;
      *) die "Base de datos desconocida: $t (usa: sqlite, postgres, mariadb, redis, all)" ;;
    esac
  done
}

main "$@"
