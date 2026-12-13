# Dotfiles de Sebastián

Configuración del escritorio Linux: Hyprland + Waybar + Rofi + Kitty + pywal, conviviendo con KDE Plasma.
El repo se gestiona con **GNU Stow**. Vive en `~/Dotfiles` y se enlaza en `~/.config`. El README explica qué hay y cómo instalarlo; aquí solo van las reglas de trabajo.

## Stack de este proyecto

- Configs de Hyprland en **Lua** (0.57), hyprlock/hypridle en `.conf`, Waybar en JSONC + CSS, Rofi en `.rasi`, scripts en **bash**, plantillas de **pywal16**.
- Gestión: **GNU Stow** + `install.sh`. Paquetes del sistema: pacman/yay (listas en `paquetes/`).
- El stack por defecto del CLAUDE.md global (TypeScript, Hono, Postgres, React, pnpm, Docker…) **no aplica aquí; no migrar**.

## Sistema

- **Distro**: CachyOS (Arch). Disco raíz **ext4**, sin snapshots de btrfs: un error no se deshace solo, así que siempre se respalda.
- **Sesiones**: Hyprland 0.57 y KDE Plasma 6.8 (Wayland), elegidas en Plasma Login. Plasma es la sesión de respaldo: nada de este repo debe romperla.
- **Hyprland usa config en Lua** (`hyprland.lua` con la API `hl.*`), no el formato `.conf` antiguo.
  - API: `/usr/share/hypr/stubs/hl.meta.lua`. Ejemplo oficial: `/usr/share/hypr/hyprland.lua`.
  - Validar: `Hyprland --verify-config -c <archivo>` → debe decir `config ok`.
  - `hyprctl dispatch` recibe expresiones Lua: `hyprctl dispatch 'hl.dsp.exit()'`.
  - Los otros programas del ecosistema (hyprlock, hypridle) siguen usando `.conf`.
- **Monitores** (`hypr/.config/hypr/conf/monitors.lua`): `eDP-1` (laptop) 1920x1080@60 a la izquierda (0x0) y `HDMI-A-1` 1920x1080@180 a la derecha (1920x0). El TV LG 4K (rack) entra también por `HDMI-A-1`: se reconoce por la descripción («LG TV») y va a 3840x2160@60 con escala 2 arriba (0x0), con la laptop debajo (0x1080). Al conectarlo o quitarlo, `monitors.lua` hace un `hyprctl reload` completo (config-only no aplica reglas de monitor).
- **Escritorios** (`hypr/.config/hypr/conf/workspaces.lua`): exactamente 6, persistentes y fijos por monitor: 1-3 en `HDMI-A-1` (principal, arranca en el 1) y 4-6 en `eDP-1` (arranca en el 4). Con la laptop sola hay solo 3 (1-3 en `eDP-1`): al desconectar el monitor, `workspaces.lua` recarga (`monitor.added/removed` → `hyprctl reload config-only`), junta las ventanas 4→1, 5→2, 6→3 y `M.real()` (usado por keybinds.lua y apps.lua) convierte 4-6 en 1-3; al reconectar devuelve el 1-3 al monitor, pero las ventanas juntadas no vuelven solas. Probado con un HDMI virtual (`hyprctl output create headless HDMI-A-1`). Sebastián no quiere más de 6: nada debe crear escritorios nuevos (atajos solo 1-6, rueda `m±1`, gesto con `workspace_swipe_create_new = false`).
- **Apps por escritorio** (`hypr/.config/hypr/conf/apps.lua`): 1 editor (Code - OSS), 2 navegador, 3 Steam y juegos (`steam_app_*`, gamescope; de Steam solo la ventana titulada `Steam`, sus avisos no), 4 chat (Discord), 5 música, 6 libre. Sin "silent". Las terminales no se asignan.
- **Modo juego**: Super+Shift+G → `scripts/gamemode.sh` (on/off/toggle/status). Valores en `conf/gamemode.lua`: ON los aplica con `hyprctl eval`, OFF hace `hyprctl reload config-only`. Estado en `$XDG_RUNTIME_DIR/hypr-gamemode`; look.lua lo reaplica si Hyprland recarga con el modo activo. Indicador `custom/gamemode` en waybar. `hyprctl keyword` no existe con config Lua: usar `hyprctl eval`.
- **GPU**: APU AMD Raven (las dos pantallas, card2) + NVIDIA GTX 1650 Mobile (dGPU). HDMI-A-1 sin `vrr`: amdgpu (DCN 1.0) da `vrr_capable = 0` por HDMI, no hay FreeSync aunque el monitor lo anuncie, y `vrr = 2` forzaba un modeset (pantalla en negro) en cada pantalla completa. Sin HDR automático (`render.cm_auto_hdr = 0` en `look.lua`): el monitor anuncia HDR y los videos HDR en pantalla completa lo pasaban a HDR10, otro modeset con pantallazo negro (se ve con `journalctl -k | grep 'HDR SB'`). Tearing activado (`allow_tearing` + regla `immediate` para juegos).
- **Bloqueo y suspensión** (`hypr/.config/hypr/hypridle.conf`): brillo 10 % a los 2,5 min, bloqueo (hyprlock) a los 5 y suspensión (S3 `deep`) a los 15. Problema conocido: al despertar, hyprlock podía quedar congelado (recibe el teclado y comprueba la contraseña, pero la imagen no cambia; amdgpu: `Cannot commit when a page-flip is awaiting`). No es un cuelgue del sistema: el botón de encendido apaga limpio.
  - `after_sleep_cmd` → `scripts/wake-displays.sh`: dpms off, 1 s, dpms on (modeset real; un `dpms on` solo no basta si Hyprland cree que ya está encendida).
  - **Atajos de rescate** (`locked = true`, funcionan con la sesión bloqueada): **Super+Ctrl+Esc** → `wake-displays.sh` (redibujar pantallas); **Super+Shift+Esc** → `scripts/restart-lock.sh` (mata y relanza hyprlock; la sesión sigue bloqueada gracias a `misc.allow_session_lock_restore = true` en `look.lua`).
  - Último recurso: Ctrl+Alt+F3, guardar `cp -r /run/user/1000/hypr ~/hypr-logs-$(date +%F-%H%M)` (el log de Hyprland se pierde al reiniciar) y desbloquear con `pkill -USR1 hyprlock`.
  - dpms en Lua: `hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'`. Ojo: un `action` inválido **alterna** la pantalla en vez de dar error.
  - NVIDIA no interviene: Hyprland la salta (`not a KMS device`) y suspende con `UseKernelSuspendNotifiers=1`, por eso `nvidia-suspend/resume.service` están desactivados a propósito.
  - Waybar `idle_inhibitor` (taza) desactiva el bloqueo y la suspensión automáticos mientras está activo.
  - Diseño de hyprlock: fondo = wallpaper de pywal (`$wal_wallpaper` en la plantilla), avatar `~/.face` (local, fuera del repo; copia de `~/Imágenes/avatar.PNG`), saludo con `$DESC`, música y batería vía `scripts/lock-info.sh` (en hyprlock.conf `$` y `#` son sintaxis propia, por eso el script).
- **Señales de waybar en uso**: 8 (updates), 9 (gamemode).
- **Wallpaper y colores**: el fondo lo pone **awww** (`awww-daemon` arranca con Hyprland y restaura el último fondo; ya no se usa hyprpaper). Super+W → `scripts/rofi-wallpaper.sh` → `wallchange.sh` (`awww img` + `wal -i <img> -n -e -q`) → `reload-theme.sh` (recarga Hyprland, waybar con SIGUSR2, swaync y kitty, y relanza swayosd si está corriendo). rofi y hyprlock leen los colores al abrirse; wlogout también, vía `scripts/wlogout.sh` (botón de apagado de waybar), que colorea los iconos SVG de `wlogout/icons` (`currentColor` → foreground y `@accent`) en `~/.cache/wal/wlogout/`. Las plantillas de pywal están en `wal/.config/wal/templates/` y generan `~/.cache/wal/colors-*` (hyprland.lua, hyprlock.conf, swaync.css, waybar.css); kitty y rofi usan las plantillas que trae pywal16. Las apps Qt/KDE (Dolphin, Ajustes, popups de Plasma) siguen la paleta con `scripts/wal-kde.sh` (lo llama `reload-theme.sh` en segundo plano tras `wal-accent.sh`): genera `~/.local/share/color-schemes/PywalA|PywalB.colors` (alterna el nombre porque `plasma-apply-colorscheme` ignora un esquema ya activo), quita el `AccentColor` de kdeglobals y lo aplica; las ventanas abiertas cambian en vivo. fastfetch (minimalista) usa los colores ANSI de kitty y, como logo, `~/Imágenes/slug-fastfetch.png` (local, fuera del repo: copia de `slug.png` sin el fondo a cuadros). `~/.config/kdeglobals` es compartido: la sesión de Plasma también usa este esquema. Esquema anterior de Sebastián: SweetMars con acento #e9643a (`plasma-apply-colorscheme SweetMars && plasma-apply-colorscheme --accent-color '#e9643a'`).
- **Teclado**: `latam`. Carpetas de usuario en español (`~/Imágenes`); usar `xdg-user-dir`, no rutas fijas.
- **Integración con KDE**: KWallet guarda las claves de Chrome/Brave (`~/.config/chrome-flags.conf` y `brave-flags.conf` fuerzan `--password-store=kwallet6`; Hyprland arranca `/usr/lib/pam_kwallet_init`). Las web apps de Brave (`~/.local/share/applications/brave-*.desktop`) llaman a `/opt/brave-bin/brave` y se saltan `brave-flags.conf`: arrancan con libsecret (`Secret Service/Brave Safe Storage`). Esa entrada debe guardar la misma clave que `Brave Keys/Brave Safe Storage`; si difieren, Brave no descifra las cookies y cierra todas las sesiones (comparar con `sha256sum`, nunca imprimir la clave). Apps Qt con `QT_QPA_PLATFORMTHEME=kde`. Diálogos de archivos vía portal KDE (`~/.config/xdg-desktop-portal/hyprland-portals.conf`). Polkit: `polkit-kde-agent`.
- **Shell**: fish (login), zsh en kitty.
- **Respaldo**: `scripts/respaldo.sh` + `systemd/.config/systemd/user/respaldo.timer` (diario, rsync). Destino en `~/.config/respaldo/destino` (local): la partición ext4 de datos del disco SATA (`/dev/sda3`, montada en `/run/media/sebastian/<UUID>`; también tiene SteamLibrary). Los paquetes nuevos se añaden a las listas con `paquetes/actualizar.sh`. `~/.config/systemd/user` es carpeta real (en `SHARED_DIRS`): si stow la enlazara entera, los `.wants/` de `systemctl --user enable` caerían en el repo.

## Estructura

Un paquete de Stow por programa (los 13 de `STOW_PACKAGES` en `install.sh`):

```
~/Dotfiles/
├── CLAUDE.md, README.md, install.sh, .gitignore
├── RESTAURAR.md                # guía para reinstalar desde cero (repo + disco de respaldo)
├── .claude/agents/             # equipo: explorer, developer
├── hypr/.config/hypr/          # hyprland.lua + conf/*.lua, hyprlock.conf, hypridle.conf
├── waybar/.config/waybar/      # config.jsonc, style.css, mediaplayer.py, scripts/ (updates, weather)
├── rofi/.config/rofi/          # config.rasi
├── kitty/.config/kitty/        # kitty.conf (kitty-themes/ es un clon ignorado por git, sin uso)
├── scripts/.config/scripts/    # todos los scripts del escritorio (~/.config/scripts)
├── wal/.config/wal/templates/  # plantillas de pywal → ~/.cache/wal/colors-*
├── swaync/, swayosd/, wlogout/, btop/, fastfetch/
├── systemd/.config/systemd/user/   # respaldo.service/.timer (carpeta compartida)
├── desktop-integration/        # chrome/brave-flags.conf, xdg-desktop-portal/
├── paquetes/                   # NO es de stow: pacman.txt, aur.txt, ignorar.txt, actualizar.sh
└── sistema/nbfc/               # NO es de stow: perfil de ventiladores; install.sh lo copia con sudo a /var/lib y /etc
```

`stow -t ~ <paquete>` crea los enlaces `~/.config/<x> → ~/Dotfiles/<paquete>/.config/<x>`. Las carpetas de `SHARED_DIRS` (`systemd`, `xdg-desktop-portal`) son reales y solo llevan enlaces de archivo.

**Flujo**: `hyprland.lua` carga `conf/` en orden monitors → workspaces → env → autostart → look → input → keybinds (que hace `require("conf.programs")`) → rules → apps. Los atajos llaman a `$HOME/.config/scripts/*.sh`. Los colores salen de pywal: plantilla en `wal/` → `~/.cache/wal/colors-*` → lo incluye cada config (`look.lua`, `hyprlock.conf`, CSS de waybar/swaync/swayosd, kitty, rofi).

**Repo nuevo desde el 2026-11-29**, publicado en GitHub como `.files` (**público**). El anterior está en `~/Dotfiles-old` (local) y en GitHub como `.files-old` (privado). De ahí solo se copian archivos concretos revisados, nunca historial ni carpetas enteras.

**Fuera del repo a propósito:** `~/.config/nvim` (tiene su propio repo git), wallpapers e imágenes (`~/Imágenes`, 121 MB), datos de ejecución (logs, sockets, historiales), perfiles de navegador y cualquier `*.bak`.

## Reglas del proyecto

- Sin dependencias nuevas, commits, despliegues ni migraciones remotas sin aprobación del usuario. Aquí eso significa: no instalar paquetes ni hacer `git commit`/`push`.
- **Respaldo antes de tocar**: `~/.config-backup/<AAAAMMDD-HHMM>/`. Nunca borrar respaldos.
- **Nada de `sudo` ni instalar/desinstalar paquetes** sin aprobación de Sebastián. Se le da el comando exacto para que lo corra con `! sudo pacman -S --needed ...`.
- **Git**: no hacer `commit`, `push`, `checkout`, `reset` ni tocar ramas sin que Sebastián lo pida. El repo es **público**: nunca guardar tokens, claves, `.env`, cookies, perfiles de apps ni datos personales (correo, ubicación, redes). Los datos personales que un script necesite van en archivos locales fuera del repo (p. ej. `~/.config/weather/location`). Antes de añadir una carpeta entera, lista lo que contiene. Los commits usan el correo noreply de GitHub (configurado en el repo), nunca el personal.
- **No inventar sintaxis**: comprobar contra la versión instalada. Lo que no se pueda verificar se reporta como no verificado.
- **No romper la sesión en vivo**: validar antes de poner un archivo en su ruta real (Hyprland recarga al guardar).
- **No tocar** `/etc`, PAM, Plasma Login ni la config de KDE Plasma sin aprobación.
- Comentarios en los archivos de config: en español, breves, explicando el porqué.
- Scripts nuevos: `#!/bin/bash` en `scripts/.config/scripts/`, con permiso de ejecución, y se llaman por `$HOME/.config/scripts/...` (nunca la ruta del repo).
- Un programa que se use directamente (no solo como dependencia) se añade a `paquetes/pacman.txt` o `aur.txt`: `actualizar.sh` solo recoge los explícitos. Se pueden añadir a mano a la lista: `actualizar.sh` nunca quita nada.
- Fuente: **JetBrainsMono Nerd Font**, que a Sebastián le gusta mucho en la terminal (kitty): no cambiarla ahí. También la usan waybar, rofi y hyprlock.
- `paquetes/` y `sistema/` **no** se stowean (enlazarían basura en `~`).
- Las CSS de waybar y swayosd tienen la ruta absoluta `/home/sebastian/.cache/wal/...` (no aceptan `~`). `install.sh` la reescribe con `sed` si cambia el HOME.
- Señales nuevas de waybar: usar una libre (8 y 9 están ocupadas) y anotarla en «Sistema».

## Verificación

Comprobado que funcionan:

- Hyprland: `Hyprland --verify-config -c hypr/.config/hypr/hyprland.lua` → `config ok`.
- Sintaxis de scripts (uno): `bash -n scripts/.config/scripts/<script>.sh`. Todos: `for f in scripts/.config/scripts/*.sh install.sh paquetes/*.sh waybar/.config/waybar/scripts/*.sh; do bash -n "$f" || echo "FALLA $f"; done`.
- Lint de scripts: `shellcheck <script>.sh`. Todos: `shellcheck scripts/.config/scripts/*.sh install.sh paquetes/*.sh waybar/.config/waybar/scripts/*.sh`. Hoy no da errores ni advertencias, solo notas de estilo aceptadas: SC2024 en `install.sh:57` (falso positivo: la redirección la lee el usuario, a propósito) y SC2001 en `actualizar.sh`. Un script nuevo debe salir sin avisos.
- Stow, en simulación: `stow -n -v -t ~ <paquete>` (sin salida = sin conflictos).

Sin herramienta (se prueba en vivo y se reporta como no verificado):

- waybar, hyprlock y hypridle no tienen modo de validar config. El JSONC de waybar no se puede pasar por `jq`.
- No hay pruebas automáticas ni build.

## Equipo

El orquestador (la sesión principal de Claude) recibe el encargo de Sebastián y lo reparte:

1. **explorer** (solo lectura): investiga y entrega un informe con `ruta:línea`, paquetes y riesgos.
2. **developer**: implementa a partir de ese informe, valida y reporta qué debe probar Sebastián.
3. El orquestador revisa el resultado y se lo resume a Sebastián.

Cambios triviales (una línea, un valor) los puede hacer el orquestador directamente.
