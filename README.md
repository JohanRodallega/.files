# Dotfiles

Configuración de mi escritorio en CachyOS (Arch): **Hyprland** (config en Lua) + Waybar + Rofi + Kitty + pywal, conviviendo con KDE Plasma. Se gestiona con **GNU Stow**: cada carpeta del repo es un paquete que se enlaza en `~/.config`.

## Requisitos

- Arch o derivada (`pacman`), con `git` y `stow`.
- Opcional: `paru` o `yay` para los paquetes de AUR.
- Hyprland 0.57 o superior (usa `hyprland.lua`, no el formato `.conf`).

## Instalación

```bash
git clone https://github.com/JohanRodallega/.files.git ~/Dotfiles
cd ~/Dotfiles
./install.sh
```

`install.sh` pregunta antes de instalar los paquetes de `paquetes/pacman.txt` y `paquetes/aur.txt`. Después, para cada paquete, mueve lo que ya exista en `~/.config` a `~/.config-backup/<fecha>-install/` y crea los enlaces con `stow`.

Al final, si no existe `~/.cache/wal/colors.json`, genera la paleta de pywal con el primer wallpaper de `$(xdg-user-dir PICTURES)/wallpapers` (waybar, swaync, rofi, kitty y hyprlock importan esos archivos).

Para enlazar un solo paquete a mano: `stow -d ~/Dotfiles -t ~ <paquete>`.

## Paquetes

| Paquete | Enlaza | Contenido |
|---|---|---|
| `hypr` | `~/.config/hypr` | Hyprland (`hyprland.lua` + `conf/*.lua`), hyprlock, hypridle (el wallpaper lo pone `awww`) |
| `waybar` | `~/.config/waybar` | Barra, estilos y scripts (clima, actualizaciones, reproductor) |
| `rofi` | `~/.config/rofi` | Lanzador de apps |
| `kitty` | `~/.config/kitty` | Terminal |
| `scripts` | `~/.config/scripts` | Capturas, portapapeles, menú de apagado, wallpapers |
| `wal` | `~/.config/wal` | Plantillas de pywal |
| `swaync` | `~/.config/swaync` | Centro de notificaciones |
| `wlogout` | `~/.config/wlogout` | Menú de salida |
| `fastfetch` | `~/.config/fastfetch` | Info del sistema |
| `btop` | `~/.config/btop` | Monitor del sistema |
| `desktop-integration` | archivos sueltos en `~/.config` | Portal de archivos de KDE y flags de Chrome/Brave (KWallet) |

## Atajos principales

`SUPER` es la tecla Windows.

| Atajo | Acción |
|---|---|
| `SUPER + Enter` | Terminal (kitty) |
| `SUPER + D` | Lanzador de apps (rofi) |
| `SUPER + E` | Archivos (Dolphin) |
| `SUPER + B` | Navegador (Brave) |
| `SUPER + ALT + B` | Bluetooth (`bluetuith` en kitty) |
| `SUPER + ALT + N` | Brave |
| `SUPER + ALT + F` | Firefox |
| `SUPER + ALT + C` | Música (`cliamp` en kitty) |
| `SUPER + W` | Cambiar wallpaper (y los colores) |
| `SUPER + SHIFT + V` | Historial del portapapeles |
| `SUPER + N` | Centro de notificaciones |
| `SUPER + Q` | Cerrar ventana |
| `SUPER + V` | Flotante / tile |
| `SUPER + F` / `SUPER + SHIFT + F` | Pantalla completa / maximizar |
| `SUPER + H J K L` o flechas | Mover el foco (`+ SHIFT` mueve la ventana, `+ CTRL` la redimensiona) |
| `SUPER + 1…0` | Ir al workspace (`+ SHIFT` envía la ventana) |
| `SUPER + TAB` | Workspace anterior |
| `SUPER + A` / `SUPER + SHIFT + A` | Mostrar scratchpad / enviar al scratchpad |
| `Print` / `SHIFT + Print` | Captura de un área / pantalla completa |
| `SUPER + SHIFT + S` | Captura de un área y editarla |
| `SUPER + ESC` | Bloquear pantalla |
| `SUPER + M` | Menú de apagado |
| `SUPER + SHIFT + R` | Recargar config |
| `SUPER + SHIFT + M` | Cerrar sesión de golpe |

La lista completa está en `hypr/.config/hypr/conf/keybinds.lua`.

## Colores (pywal)

`SUPER + W` abre un selector de wallpapers (rofi, carpeta `$(xdg-user-dir PICTURES)/wallpapers`). Al elegir uno, `wallchange.sh` lo pone con `awww`, genera la paleta con pywal (`wal -n`) y `reload-theme.sh` repinta todo: bordes de Hyprland, Waybar, swaync y kitty; rofi y hyprlock toman los colores la próxima vez que se abren. Las plantillas están en `wal/.config/wal/templates/`.
