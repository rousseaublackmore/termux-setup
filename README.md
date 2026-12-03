# Termux Setup

Scripts para automatizar la instalación de un entorno de desarrollo y de
sesiones gráficas dentro de [proot-distro](https://github.com/termux/proot-distro)
sobre Termux.

Soporta **Ubuntu/Debian** y **Arch Linux**. Las sesiones gráficas se muestran
con **Termux:X11** (la app de X11), que es el método recomendado por rendimiento
frente a VNC.

## Estructura

```text
termux-setup/
├── setup.sh                    # lanzador de entorno de desarrollo
├── lib/
│   └── common.sh               # utilidades compartidas (logs, apt/pacman)
├── dev/
│   ├── ubuntu/
│   │   ├── base.sh             # git, compiladores, utilidades
│   │   ├── languages.sh        # python, node, go, rust, java, php
│   │   ├── editors.sh          # neovim, tmux, zsh, fzf, starship...
│   │   ├── databases.sh        # sqlite, postgres, mariadb, redis
│   │   └── install-all.sh      # base + lenguajes + editores + sqlite
│   └── arch/
│       └── ...                 # misma estructura que dev/ubuntu
├── gui/
│   ├── setup.sh                # lanzador de escritorios (dentro del proot)
│   ├── lib/gui-common.sh       # mapeo de sesiones y comandos
│   ├── termux/
│   │   ├── install-x11-deps.sh # x11-repo, termux-x11-nightly, pulse, virgl
│   │   └── launch-x11.sh       # abre la sesión en la app Termux:X11
│   ├── x11/
│   │   ├── ubuntu/
│   │   │   ├── install-desktop.sh
│   │   │   └── start-session.sh
│   │   └── arch/
│   │       ├── install-desktop.sh
│   │       └── start-session.sh
│   └── optimize/note20ultra/   # perfil Exynos 990 + One UI 8 + root
│       ├── termux/
│       └── distro/
├── termux/
│   └── install-proot-distro.sh # prepara Termux e instala las distros
└── scripts/
    └── init-kdex11.sh          # script existente para KDE X11
```

## Requisitos

- Termux instalado (preferiblemente desde F-Droid o GitHub).
- Permisos de almacenamiento concedidos (`termux-setup-storage`).
- `proot-distro` (lo instala `termux/install-proot-distro.sh`).
- App **Termux:X11** instalada (APK de GitHub Releases).
- Conexión a internet.

## Uso rápido

### 1. En Termux (host)

Instala `proot-distro` y crea las distros:

```bash
bash termux/install-proot-distro.sh
```

Instala las dependencias de X11 en Termux:

```bash
bash gui/termux/install-x11-deps.sh
```

### 2. Dentro de la distro

```bash
proot-distro login ubuntu
```

Desde la ruta donde clonaste el repo:

```bash
chmod +x setup.sh lib/common.sh dev/ubuntu/*.sh dev/arch/*.sh \
  gui/setup.sh gui/lib/*.sh gui/termux/*.sh gui/x11/ubuntu/*.sh \
  gui/x11/arch/*.sh termux/*.sh gui/optimize/note20ultra/termux/*.sh \
  gui/optimize/note20ultra/distro/*.sh
./setup.sh all
```

Para Arch Linux es igual, cambiando el login:

```bash
proot-distro login archlinux
./setup.sh all
```

### 3. Instalar un escritorio y abrirlo en Termux:X11

Dentro del proot, instala la sesión que quieras:

```bash
./gui/setup.sh install xfce
./gui/setup.sh install kde
./gui/setup.sh list
```

Sal del proot (`exit`) y, desde Termux, abre la sesión en la app de X11:

```bash
./gui/termux/launch-x11.sh ubuntu xfce
./gui/termux/launch-x11.sh archlinux kde
./gui/termux/launch-x11.sh ubuntu i3 --no-pulse
./gui/termux/launch-x11.sh ubuntu xfce -u dev
```

`launch-x11.sh` arranca `termux-x11`, abre la app y entra al proot con
`--shared-tmp` para que el escritorio se muestre en Termux:X11.

## Entorno de desarrollo

```bash
./setup.sh base
./setup.sh editors

./setup.sh languages                  # python, node, go y rust
./setup.sh languages python node go
./setup.sh languages java php
./setup.sh languages all

./setup.sh databases                  # solo sqlite por defecto
./setup.sh databases sqlite postgres
./setup.sh databases all
```

También puedes ejecutar los scripts directamente:

```bash
bash dev/ubuntu/languages.sh node rust
bash dev/arch/databases.sh postgres redis
```

### Qué instala cada categoría

| Categoría   | Contenido |
|-------------|-----------|
| `base`      | build tools, git, curl, wget, compiladores, cmake, ninja, tmux, jq, ripgrep, fd, fzf |
| `languages` | Python + pip/pipx, Node LTS vía nvm, Go (última versión), Rust vía rustup, Java y PHP opcionales |
| `editors`   | Neovim, tmux, zsh, fzf, ripgrep, fd, Starship |
| `databases` | SQLite, PostgreSQL, MariaDB, Redis |

## Sesiones gráficas soportadas

Ver [`gui/README.md`](gui/README.md) para la tabla de compatibilidad, notas y
solución de problemas.

| Sesión   | Estado |
|----------|--------|
| XFCE     | Recomendado |
| LXQt     | Funciona |
| LXDE     | Funciona |
| MATE     | Funciona |
| Openbox  | Funciona (ligero) |
| Fluxbox  | Funciona (ligero) |
| IceWM    | Funciona (ligero) |
| i3       | Funciona (X11) |
| KDE      | Funciona, pesado |

### Perfil para Note 20 Ultra (Exynos 990, root, One UI 8)

Si tienes un Note 20 Ultra 4G con Exynos 990, Android 16/One UI 8 y root, usa el
perfil específico en [`gui/optimize/note20ultra`](gui/optimize/note20ultra).
Incluye:

- APK **sharedUid** de Termux:X11 para mitigar el throttling de One UI 8.
- Tweaks de root (phantom process killer, whitelist, wakelock).
- VirGL para Mali-G77 y verificación de aceleración.
- Ajustes de KDE (compositor/efectos/Baloo/Akonadi off) y lanzador optimizado.
- Notas sobre chroot como mejora real de rendimiento con root.

```bash
# Termux (host): deps + sharedUid + tweaks de root
bash gui/optimize/note20ultra/termux/setup.sh all

# Dentro del proot: Mesa + optimizar KDE + verificar
./gui/optimize/note20ultra/distro/setup.sh all

# De vuelta en Termux: abre KDE optimizado
bash gui/optimize/note20ultra/termux/setup.sh launch ubuntu
```

Cada `setup.sh` acepta `status` para diagnóstico y `--help` para ver todas las
acciones. Instrucciones completas en
[`gui/optimize/note20ultra/README.md`](gui/optimize/note20ultra/README.md).

## Notas sobre proot-distro

- **No hay systemd**: los servicios deben iniciarse manualmente. Los scripts de
  bases de datos muestran el comando exacto al terminar.
- **Docker no funciona** dentro de proot-distro.
- Las sesiones gráficas requieren `--shared-tmp` para compartir el socket X11.
  El script `launch-x11.sh` ya lo añade.
- Se recomienda iniciar escritorios como usuario normal, no como root:
  crea un usuario dentro del proot y usa `launch-x11.sh ... -u USUARIO`.
- Node (nvm), Go y Rust agregan entradas `PATH` en `~/.profile`. Recarga con:
  ```bash
  source ~/.profile
  ```
- En Ubuntu, el paquete `fd-find` instala el binario `fdfind`; los scripts crean
  un enlace `fd` en `/usr/local/bin` para comodidad.

## Solución de problemas

- Si `apt`/`pacman` falla por red, vuelve a ejecutar el script.
- Si un comando recién instalado no aparece en el `PATH`, cierra y abre la
  sesión de proot-distro o ejecuta `source ~/.profile`.
- Para actualizar todo manualmente:
  ```bash
  apt-get update && apt-get upgrade -y     # Ubuntu
  pacman -Syu --noconfirm --needed         # Arch
  ```
