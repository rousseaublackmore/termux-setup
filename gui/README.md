# Sesiones gráficas con Termux:X11

Esta sección instala escritorios y gestores de ventanas dentro de
proot-distro (Ubuntu/Debian o Arch) y los muestra en la app **Termux:X11**.

## Cómo funciona

```text
Termux (host)                         proot-distro
┌───────────────────────┐             ┌────────────────────────┐
│ termux-x11 :0         │  socket X11 │ DISPLAY=:0             │
│ app Termux:X11        │◄────────────┤ dbus-launch sesión     │
│ pulseaudio (opcional) │  /tmp       │ XFCE/LXQt/i3/...       │
└───────────────────────┘             └────────────────────────┘
```

Requiere lanzar el proot con `--shared-tmp`; `launch-x11.sh` lo hace solo.

## Flujo recomendado

### 1. En Termux (host)

```bash
bash gui/termux/install-x11-deps.sh
```

Instala `x11-repo`, `termux-x11-nightly`, `pulseaudio` y (opcional) virgl.
También debes instalar el APK **Termux:X11** desde:
<https://github.com/termux/termux-x11/releases>

### 2. Dentro del proot

```bash
proot-distro login ubuntu          # o archlinux
./gui/setup.sh install xfce        # xfce lxqt lxde mate openbox fluxbox icewm i3 kde
./gui/setup.sh list
```

### 3. De vuelta en Termux

```bash
./gui/termux/launch-x11.sh ubuntu xfce
./gui/termux/launch-x11.sh archlinux kde
./gui/termux/launch-x11.sh ubuntu i3 --no-pulse
./gui/termux/launch-x11.sh ubuntu xfce -u dev
```

Esto arranca el servidor X, abre la app Termux:X11 y lanza la sesión dentro del
proot. Si el escritorio no aparece, revisa la terminal donde ejecutaste el
script.

## Sesiones soportadas

| Sesión   | Ubuntu/Debian | Arch Linux | Comando de sesión | Notas |
|----------|---------------|------------|-------------------|-------|
| `xfce`   | `xfce4 xfce4-goodies` | `xfce4 xfce4-goodies` | `startxfce4` | Recomendado: estable y completo |
| `lxqt`   | `lxqt lxqt-session qterminal` | `lxqt-session lxqt-panel lxqt-config lxqt-runner qterminal` | `startlxqt` | Ligero, Qt |
| `lxde`   | `lxde` | `lxde-common lxsession lxpanel pcmanfm` | `startlxde` | Muy ligero, clásico |
| `mate`   | `mate-desktop-environment` | `mate mate-extra` | `mate-session` | Intermedio |
| `openbox`| `openbox obconf tint2 lxterminal` | `openbox obconf tint2 lxterminal` | `openbox-session` | Gestor de ventanas minimalista |
| `fluxbox`| `fluxbox xterm` | `fluxbox xterm` | `startfluxbox` | Minimalista |
| `icewm`  | `icewm xterm` | `icewm xterm` | `icewm-session` | Muy ligero |
| `i3`     | `i3 i3status dmenu xterm` | `i3-wm i3status dmenu xterm` | `i3` | Tiling, requiere teclado |
| `kde`    | `kde-plasma-desktop konsole` | `plasma-desktop konsole` | `startplasma-x11` | Pesado; puede ir lento |

## Qué funciona y qué no

Funciona bien por X11:

- XFCE, LXQt, LXDE, MATE, Openbox, Fluxbox, IceWM, i3 y KDE Plasma (X11).
- Herramientas GTK/Qt, navegadores, terminales, editores gráficos.

No recomendado o no funciona:

- **GNOME**: depende de systemd/logind; dentro de proot suele fallar.
- **Cinnamon**: puede requerir componentes de sesión problemáticos.
- **Sway / Hyprland / Wayland puro**: Termux:X11 es un servidor X11; los
  compositores Wayland-only no se muestran directamente. Se puede usar Weston
  anidado, pero no está incluido aquí.
- **systemd / snap / Docker**: no funcionan en proot-distro.

## Opciones y variables

`gui/termux/launch-x11.sh`:

```text
distro                 ubuntu (por defecto) o archlinux
sesion                 xfce (por defecto) o cualquiera de la tabla
-u, --user USUARIO     inicia como ese usuario del proot
-d, --display DISPLAY  display X (por defecto :0)
    --pulse            usa PulseAudio (por defecto)
    --no-pulse         desactiva audio
    --virgl            activa virgl (experimental)
```

Variables:

```bash
START_PULSE=0 ./gui/termux/launch-x11.sh ubuntu xfce
START_VIRGL=1 ./gui/termux/launch-x11.sh ubuntu xfce
INSTALL_VIRGL=0 bash gui/termux/install-x11-deps.sh
INSTALL_APK=1 bash gui/termux/install-x11-deps.sh   # descarga el APK
```

Dentro del proot también puedes iniciar la sesión manualmente si ya arrancaste
`termux-x11`:

```bash
DISPLAY=:0 ./gui/x11/ubuntu/start-session.sh xfce
DISPLAY=:0 ./gui/x11/arch/start-session.sh kde
```

## Optimización para Note 20 Ultra / Exynos 990 con root

Si usas un Note 20 Ultra 4G (Exynos 990, Mali-G77), One UI 8/Android 16 y root,
hay un perfil dedicado en
[`optimize/note20ultra/`](optimize/note20ultra/). Incluye:

- APK **sharedUid** de Termux:X11 (mitiga el throttling de One UI 8).
- Tweaks de root: phantom process killer, whitelist de batería y wakelock.
- VirGL para Mali-G77 (no Turnip/Zink, eso es Adreno) y verificación.
- Ajustes de KDE: compositor, efectos, Baloo y Akonadi desactivados.
- Lanzador `launch-kde-optimized.sh` y notas sobre chroot.

## Solución de problemas

- **No aparece nada en Termux:X11**
  - Verifica que el APK Termux:X11 esté instalado.
  - Asegúrate de usar `--shared-tmp` (el lanzador ya lo añade).
  - Revisa la salida de `launch-x11.sh` y de `/tmp/termux-x11.log`.

- **"Cannot open display" / no conecta al servidor X**
  - Comprueba que `termux-x11 :0` esté corriendo en Termux.
  - Dentro del proot debe existir `DISPLAY=:0` y `/tmp` compartido.

- **"Server is already active for display 0"**
  - Cierra la app Termux:X11, fuerza su detención y limpia el lock:
    ```bash
    rm -f "$TMPDIR"/.X0-lock
    ```
  - Vuelve a ejecutar el lanzador.

- **Pantalla negra o la sesión se cierra al instante**
  - Ejecuta el comando de sesión dentro del proot para ver el error real:
    ```bash
    DISPLAY=:0 xfce4-session
    ```
  - Puede faltar `dbus-x11` (Ubuntu) o `dbus` (Arch).

- **Va lento**
  - Desactiva el compositor del escritorio (XFCE: Configuración → Gestor de
    ventanas → Compositor).
  - Usa un gestor ligero: `openbox`, `fluxbox`, `icewm` o `i3`.
  - No actives `--virgl` si no tienes soporte GPU estable.

- **Problemas al ejecutar como root**
  - Crea un usuario dentro del proot y lanza con `-u`:
    ```bash
    adduser dev
    # desde Termux:
    ./gui/termux/launch-x11.sh ubuntu xfce -u dev
    ```

- **El proceso muere en Android (signal 9)**
  - Es el "phantom process killer". Desactiva restricciones de procesos hijos
    en Opciones de desarrollador y evita escritorios pesados.
