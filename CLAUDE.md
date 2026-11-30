# Dotfiles de Sebastián

Configuración del escritorio Linux: Hyprland + Waybar + Rofi + Kitty + pywal, conviviendo con KDE Plasma.
El repo se gestiona con **GNU Stow**.

## Sistema

- **Distro**: CachyOS (Arch). Disco raíz **ext4**, sin snapshots de btrfs: un error no se deshace solo, así que siempre se respalda.
- **Sesiones**: Hyprland 0.57 y KDE Plasma 6.8 (Wayland), elegidas en Plasma Login. Plasma es la sesión de respaldo: nada de este repo debe romperla.
- **Hyprland usa config en Lua** (`hyprland.lua` con la API `hl.*`), no el formato `.conf` antiguo.
  - API: `/usr/share/hypr/stubs/hl.meta.lua`. Ejemplo oficial: `/usr/share/hypr/hyprland.lua`.
  - Validar: `Hyprland --verify-config -c <archivo>` → debe decir `config ok`.
  - `hyprctl dispatch` recibe expresiones Lua: `hyprctl dispatch 'hl.dsp.exit()'`.
  - Los otros programas del ecosistema (hyprlock, hypridle) siguen usando `.conf`.
- **Monitores** (`hypr/.config/hypr/conf/monitors.lua`): `eDP-1` (laptop) 1920x1080@60 a la izquierda (0x0) y `HDMI-A-1` 1920x1080@180 a la derecha (1920x0).
- **Escritorios** (`hypr/.config/hypr/conf/workspaces.lua`): exactamente 6, persistentes y fijos por monitor: 1-3 en `HDMI-A-1` (principal, arranca en el 1) y 4-6 en `eDP-1` (arranca en el 4). Sebastián no quiere más de 6: nada debe crear escritorios nuevos (atajos solo 1-6, rueda `m±1`, gesto con `workspace_swipe_create_new = false`).
- **Apps por escritorio** (`hypr/.config/hypr/conf/apps.lua`): 1 editor (Code - OSS), 2 navegador, 3 Steam y juegos (`steam_app_*`, gamescope; de Steam solo la ventana titulada `Steam`, sus avisos no), 4 chat (Discord), 5 música, 6 libre. Sin "silent". Las terminales no se asignan.
- **Modo juego**: Super+Shift+G → `scripts/gamemode.sh` (on/off/toggle/status). Valores en `conf/gamemode.lua`: ON los aplica con `hyprctl eval`, OFF hace `hyprctl reload config-only`. Estado en `$XDG_RUNTIME_DIR/hypr-gamemode`; look.lua lo reaplica si Hyprland recarga con el modo activo. Indicador `custom/gamemode` en waybar. `hyprctl keyword` no existe con config Lua: usar `hyprctl eval`.
- **GPU**: APU AMD Raven (las dos pantallas, card2) + NVIDIA GTX 1650 Mobile (dGPU). HDMI-A-1 tiene `vrr = 2`, pero amdgpu (DCN 1.0) da `vrr_capable = 0` por HDMI: no hay FreeSync aunque el monitor lo anuncie. Tearing activado (`allow_tearing` + regla `immediate` para juegos).
- **Bloqueo y suspensión** (`hypr/.config/hypr/hypridle.conf`): brillo 10 % a los 2,5 min, bloqueo (hyprlock) a los 5 y suspensión (S3 `deep`) a los 15. Problema conocido: al despertar, hyprlock podía quedar congelado (recibe el teclado y comprueba la contraseña, pero la imagen no cambia; amdgpu: `Cannot commit when a page-flip is awaiting`). No es un cuelgue del sistema: el botón de encendido apaga limpio.
  - `after_sleep_cmd` → `scripts/wake-displays.sh`: dpms off, 1 s, dpms on (modeset real; un `dpms on` solo no basta si Hyprland cree que ya está encendida).
  - **Atajos de rescate** (`locked = true`, funcionan con la sesión bloqueada): **Super+Ctrl+Esc** → `wake-displays.sh` (redibujar pantallas); **Super+Shift+Esc** → `scripts/restart-lock.sh` (mata y relanza hyprlock; la sesión sigue bloqueada gracias a `misc.allow_session_lock_restore = true` en `look.lua`).
  - Último recurso: Ctrl+Alt+F3, guardar `cp -r /run/user/1000/hypr ~/hypr-logs-$(date +%F-%H%M)` (el log de Hyprland se pierde al reiniciar) y desbloquear con `pkill -USR1 hyprlock`.
  - dpms en Lua: `hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'`. Ojo: un `action` inválido **alterna** la pantalla en vez de dar error.
  - NVIDIA no interviene: Hyprland la salta (`not a KMS device`) y suspende con `UseKernelSuspendNotifiers=1`, por eso `nvidia-suspend/resume.service` están desactivados a propósito.
  - Waybar `idle_inhibitor` (taza) desactiva el bloqueo y la suspensión automáticos mientras está activo.
- **Señales de waybar en uso**: 8 (updates), 9 (gamemode).
- **Wallpaper y colores**: el fondo lo pone **awww** (`awww-daemon` arranca con Hyprland y restaura el último fondo; ya no se usa hyprpaper). Super+W → `scripts/rofi-wallpaper.sh` → `wallchange.sh` (`awww img` + `wal -i <img> -n -e -q`) → `reload-theme.sh` (recarga Hyprland, waybar con SIGUSR2, swaync y kitty). Las plantillas de pywal están en `wal/.config/wal/templates/` y generan `~/.cache/wal/colors-*` (hyprland.lua, hyprlock.conf, swaync.css, waybar.css); kitty y rofi usan las plantillas que trae pywal16. Las apps Qt/KDE (Dolphin, Ajustes, popups de Plasma) siguen la paleta con `scripts/wal-kde.sh` (lo llama `reload-theme.sh` en segundo plano tras `wal-accent.sh`): genera `~/.local/share/color-schemes/PywalA|PywalB.colors` (alterna el nombre porque `plasma-apply-colorscheme` ignora un esquema ya activo), quita el `AccentColor` de kdeglobals y lo aplica; las ventanas abiertas cambian en vivo. `~/.config/kdeglobals` es compartido: la sesión de Plasma también usa este esquema. Esquema anterior de Sebastián: SweetMars con acento #e9643a (`plasma-apply-colorscheme SweetMars && plasma-apply-colorscheme --accent-color '#e9643a'`).
- **Teclado**: `latam`. Carpetas de usuario en español (`~/Imágenes`); usar `xdg-user-dir`, no rutas fijas.
- **Integración con KDE**: KWallet guarda las claves de Chrome/Brave (`~/.config/chrome-flags.conf` y `brave-flags.conf` fuerzan `--password-store=kwallet6`; Hyprland arranca `/usr/lib/pam_kwallet_init`). Apps Qt con `QT_QPA_PLATFORMTHEME=kde`. Diálogos de archivos vía portal KDE (`~/.config/xdg-desktop-portal/hyprland-portals.conf`). Polkit: `polkit-kde-agent`.
- **Shell**: fish (login), zsh en kitty.
- **Respaldo**: `scripts/respaldo.sh` + `systemd/.config/systemd/user/respaldo.timer` (diario, rsync). Destino en `~/.config/respaldo/destino` (local): la partición ext4 de datos del disco SATA (`/dev/sda3`, también tiene SteamLibrary). Los paquetes nuevos se añaden a las listas con `paquetes/actualizar.sh`. `~/.config/systemd/user` es carpeta real (en `SHARED_DIRS`): si stow la enlazara entera, los `.wants/` de `systemctl --user enable` caerían en el repo.

## Estructura del repo

Estructura objetivo (Stow, un paquete por programa):

```
~/Dotfiles/
├── CLAUDE.md, README.md, install.sh
├── .claude/agents/          # equipo: explorer, developer
├── paquetes/                # listas de paquetes (pacman / AUR)
├── hypr/.config/hypr/       # hyprland.lua + conf/*.lua, hyprlock, hypridle
├── waybar/.config/waybar/
├── rofi/.config/rofi/
├── kitty/.config/kitty/
├── scripts/.config/scripts/ # wallchange.sh, reload-theme.sh, rofi-wallpaper.sh...
├── wal/.config/wal/         # plantillas de pywal
└── ...
```

`stow -t ~ <paquete>` crea los enlaces `~/.config/<x> → ~/Dotfiles/<paquete>/.config/<x>`.

**Repo nuevo desde el 2026-11-29**, publicado en GitHub como `.files` (**público**). El anterior está en `~/Dotfiles-old` (local) y en GitHub como `.files-old` (privado). De ahí solo se copian archivos concretos revisados, nunca historial ni carpetas enteras.

**Fuera del repo a propósito:** `~/.config/nvim` (tiene su propio repo git), wallpapers e imágenes (`~/Imágenes`, 121 MB), datos de ejecución (logs, sockets, historiales), perfiles de navegador y cualquier `*.bak`.

## Reglas

- **Respaldo antes de tocar**: `~/.config-backup/<AAAAMMDD-HHMM>/`. Nunca borrar respaldos.
- **Nada de `sudo` ni instalar/desinstalar paquetes** sin aprobación de Sebastián. Se le da el comando exacto para que lo corra con `! sudo pacman -S --needed ...`.
- **Git**: no hacer `commit`, `push`, `checkout`, `reset` ni tocar ramas sin que Sebastián lo pida. El repo es **público**: nunca guardar tokens, claves, `.env`, cookies, perfiles de apps ni datos personales (correo, ubicación, redes). Los datos personales que un script necesite van en archivos locales fuera del repo (p. ej. `~/.config/weather/location`). Antes de añadir una carpeta entera, lista lo que contiene. Los commits usan el correo noreply de GitHub (configurado en el repo), nunca el personal.
- **No inventar sintaxis**: comprobar contra la versión instalada. Lo que no se pueda verificar se reporta como no verificado.
- **No romper la sesión en vivo**: validar antes de poner un archivo en su ruta real (Hyprland recarga al guardar).
- **No tocar** `/etc`, PAM, Plasma Login ni la config de KDE Plasma sin aprobación.
- Comentarios en los archivos de config: en español, breves, explicando el porqué.

## Equipo

El orquestador (la sesión principal de Claude) recibe el encargo de Sebastián y lo reparte:

1. **explorer** (solo lectura): investiga y entrega un informe con `ruta:línea`, paquetes y riesgos.
2. **developer**: implementa a partir de ese informe, valida y reporta qué debe probar Sebastián.
3. El orquestador revisa el resultado y se lo resume a Sebastián.

Cambios triviales (una línea, un valor) los puede hacer el orquestador directamente.
