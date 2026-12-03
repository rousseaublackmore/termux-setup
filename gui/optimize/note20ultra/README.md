# Optimización para Note 20 Ultra (Exynos 990) con root

Perfil específico para **Samsung Galaxy Note 20 Ultra 4G (Exynos 990, Mali-G77
MP11)**, **One UI 8 / Android 16** con root, usando proot-distro + Termux:X11 +
KDE Plasma.

Sirve también para otros equipos Exynos/Mali con Android 16, pero los ajustes de
One UI 8 y de GPU están pensados para este dispositivo.

## Qué se investigó (resumen)

1. **One UI 8 / Android 16 ralentiza proot-distro** (issue
   [termux/proot-distro#567](https://github.com/termux/proot-distro/issues/567)).
   Con Termux:X11 en primer plano, Android deja de usar los núcleos grandes.
   Los usuarios reportan hasta ~4x de mejora manteniendo Termux visible
   (pantalla dividida) o usando el **APK sharedUid** de Termux:X11, que hace que
   Android trate Termux y la app X11 como una sola app.
2. **La GPU Mali-G77 no usa Turnip/Zink** (eso es para Adreno). En Mali el camino
   que funciona es **VirGL**: `virglrenderer-android` en Termux +
   `GALLIUM_DRIVER=virpipe` dentro del proot. Da aceleración modesta (glmark2
   ~50-70 en Mali-G77), no rendimiento de PC.
3. **Root no acelera proot por sí solo**: proot sigue interceptando syscalls con
   ptrace. La ventaja real del root es poder usar **chroot**, que evita ese
   overhead (mucho más rápido en I/O y compilación). Ver la sección Chroot.
4. **KDE Plasma es pesado**: lo que más ayuda es desactivar el compositor de
   KWin, las animaciones/efectos, Baloo (indexado) y Akonadi, además de bajar
   resolución/DPI de Termux:X11.
5. **Sí hay paquetes extra que instalar**: APK sharedUid, `virglrenderer-android`,
   Mesa/`mesa-utils` en la distro, `tsu` para root y los ajustes de KDE.

## Ejecución rápida con setup.sh

Cada subcarpeta tiene un `setup.sh` que detecta el entorno, comprueba qué falta y
ejecuta los scripts en orden. Úsalo desde la raíz del repo.

### En Termux (host)

```bash
bash gui/optimize/note20ultra/termux/setup.sh status   # diagnóstico
bash gui/optimize/note20ultra/termux/setup.sh all      # deps + sharedUid + tweaks root
bash gui/optimize/note20ultra/termux/setup.sh launch ubuntu
```

Acciones: `all`, `install`, `tweaks`, `launch`, `status`, `help`.

- `all` instala X11/sharedUid y, si hay `tsu`/`su`, aplica los tweaks de root.
- `launch` pasa el resto de argumentos a `launch-kde-optimized.sh`.
- `status` muestra modelo, Android/One UI, si están `termux-x11`, VirGL y root,
  el APK sharedUid, y avisa si Termux viene de Play/F-Droid.

### Dentro del proot

```bash
proot-distro login ubuntu
./gui/optimize/note20ultra/distro/setup.sh status      # diagnóstico
./gui/optimize/note20ultra/distro/setup.sh all         # Mesa + optimizar KDE + verificar
./gui/optimize/note20ultra/distro/setup.sh verify      # solo GPU
```

Acciones: `all`, `mesa`, `kde`, `install-kde`, `verify`, `status`, `help`.

- `all` instala Mesa, optimiza KDE si ya existe y verifica la GPU si hay
  `DISPLAY`.
- `kde` solo optimiza; si KDE no está instalado, te indica cómo hacerlo.
- `install-kde` delega en `gui/setup.sh install kde`.

Orden recomendado:

```text
1. termux/setup.sh all
2. (en el proot) distro/setup.sh all
3. termux/setup.sh launch ubuntu
```

> `termux/setup.sh` debe ejecutarse en Termux y `distro/setup.sh` dentro del
> proot. Cada uno detecta si estás en el sitio equivocado y te avisa.

## Instalación manual (alternativa)

### 0. Requisitos

- Termux instalado desde **GitHub** (no sirve F-Droid/Play para sharedUid).
- App Termux:X11.
- Root funcionando en Termux:

```bash
pkg install tsu
tsu -c id
```

### 1. En Termux (host): X11 sharedUid

```bash
bash gui/optimize/note20ultra/termux/install-shareduid-x11.sh
```

Instala `x11-repo`, `termux-x11-nightly`, `virglrenderer-android` y descarga el
APK **sharedUid** más reciente. Si tienes root, intenta instalarlo con
`tsu`/`su`; si no, abre el instalador de Android.

### 2. En Termux (host): tweaks de root

```bash
bash gui/optimize/note20ultra/termux/root-tweaks.sh
```

Desactiva el phantom process killer, añade Termux a la whitelist de batería y
activa el wakelock. Son ajustes idempotentes.

### 3. Dentro del proot: Mesa y ajustes de KDE

```bash
proot-distro login ubuntu          # o archlinux
./gui/optimize/note20ultra/distro/install-mesa.sh
./gui/optimize/note20ultra/distro/kde-optimize.sh
exit
```

`kde-optimize.sh` desactiva compositor, animaciones, efectos, Baloo, Akonadi,
bloqueo de pantalla y splash.

### 4. Abrir KDE Plasma optimizado

```bash
bash gui/optimize/note20ultra/termux/launch-kde-optimized.sh ubuntu
bash gui/optimize/note20ultra/termux/launch-kde-optimized.sh archlinux -u dev
```

Opciones:

```text
-u, --user USUARIO     inicia como ese usuario del proot
-d, --display DISPLAY  display X (por defecto :0)
    --no-virgl         usa software (llvmpipe)
    --no-pulse         desactiva audio
    --shm              permite MIT-SHM (por defecto desactivado)
```

El lanzador arranca `termux-x11`, `virgl_test_server_android` y KDE con:

```text
KWIN_COMPOSE=N
KWIN_EFFECTS_FORCE_ANIMATIONS=0
KWIN_X11_NO_SYNC_TO_VBLANK=1
KWIN_EXPLICIT_SYNC=0
GALLIUM_DRIVER=virpipe
MESA_GL_VERSION_OVERRIDE=4.0
```

### 5. Verificar GPU

Dentro de la sesión de Plasma, en Konsole:

```bash
./gui/optimize/note20ultra/distro/verify-gpu.sh
```

Debe aparecer algo como `OpenGL renderer string: virgl (Mali-G77)`. Si aparece
`llvmpipe`, VirGL no está activo.

## Consejos para Note 20 Ultra / One UI 8

- Usa el **APK sharedUid** y, si aun así va lento, deja Termux en pantalla
  dividida o en un escritorio virtual mientras usas Termux:X11.
- Baja la resolución en Termux:X11 → Preferences (por ejemplo 1280x720 o
  1600x900). Es la mejora más grande después del compositor.
- Ajusta DPI/zoom de KDE en vez de subir resolución.
- Evita `kubuntu-desktop`/metapaquetes enormes: con `plasma-desktop` +
  `konsole` basta. Este repo instala el paquete mínimo de Plasma.
- No instales paquetes de Adreno (`mesa-zink`, `turnip`) en este equipo; no
  aplican a Mali.
- El Gobernador de CPU en `performance` calienta y hace throttling; no lo
  fuerces. One UI 8 ya limita núcleos por su cuenta.

## Chroot: la mejora real con root

Con root puedes usar **chroot** en lugar de proot. Comparte el kernel de Android
y evita ptrace, por lo que el I/O y los arranques de programas son mucho más
rápidos. En benchmarks, proot puede ser 10-60x más lento en syscalls de archivos
que chroot.

Opciones para migrar:

- `chroot-distro` (script de Termux, requiere root).
- Linux Deploy / Linux Installer.
- Montaje manual de un rootfs Debian/Ubuntu con `chroot`.

Esto no está automatizado aquí porque un montaje mal hecho puede afectar
particiones del sistema. Si quieres, se puede añadir un script aparte de chroot
con comprobaciones y montajes conservadores.

Aun en chroot, Android sigue imponiendo scheduler, térmicas y límites de
memoria; no esperes rendimiento de laptop.

## Archivos

```text
gui/optimize/note20ultra/
├── termux/
│   ├── setup.sh                   # orquesta install + tweaks + launch
│   ├── install-shareduid-x11.sh   # APK sharedUid + virglrenderer
│   ├── root-tweaks.sh             # phantom killer, whitelist, wakelock
│   └── launch-kde-optimized.sh    # lanzador KDE optimizado
└── distro/
    ├── setup.sh                   # orquesta mesa + kde + verify
    ├── install-mesa.sh            # Mesa + mesa-utils
    ├── kde-optimize.sh            # KWin/Baloo/Akonadi off
    └── verify-gpu.sh              # comprueba virgl vs llvmpipe
```

## Solución de problemas

- **Sigue lento en One UI 8**: instala el APK sharedUid y mantén Termux
  visible. El problema es del scheduler de Samsung, no de proot.
- **`llvmpipe` en vez de `virgl`**: arranca `virgl_test_server_android` en
  Termux antes de lanzar; comprueba `GALLIUM_DRIVER=virpipe` y que exista
  `$TMPDIR/.virgl_test`.
- **Pantalla negra o KWin se cae**: prueba `--no-virgl` (software) y luego
  reactiva VirGL. También puedes probar `--shm`.
- **El APK sharedUid no instala**: necesitas Termux de GitHub; desinstala la
  versión anterior de Termux:X11 e intenta de nuevo.
- **El escritorio se cierra al mover ventanas**: confirma que el compositor
  quedó desactivado (`kwinrc → [Compositing] Enabled=false`) y reinicia sesión.

## Fuentes

- proot-distro #567 (One UI 8 slowdown):
  <https://github.com/termux/proot-distro/issues/567>
- Termux:X11 (sharedUid y uso con proot):
  <https://github.com/termux/termux-x11>
- VirGL en Termux:
  <https://ivonblog.com/en-us/posts/termux-virglrenderer/>
- Rendimiento de Termux:X11 (compositor):
  <https://docs.udroid.org/udroid-landing/setting-up-gui/smooth-desktop-performance>
- Chroot vs proot:
  <https://github.com/mekhontsev/magicdesk/blob/main/docs/shroot-benchmarks.md>
