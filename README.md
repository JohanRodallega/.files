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
| `waybar` | `~/.config/waybar` | Barra con píldoras; los clics abren los applets de KDE Plasma (`scripts/plasma-popup.sh`) |
| `swayosd` | `~/.config/swayosd` | Estilo del OSD de volumen y brillo (colores de pywal) |
| `rofi` | `~/.config/rofi` | Lanzador de apps |
| `kitty` | `~/.config/kitty` | Terminal |
| `scripts` | `~/.config/scripts` | Capturas, portapapeles, menú de apagado, wallpapers, visor de atajos, popups de Plasma, OSD, visualizador cava |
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
| `SUPER + D` | Lanzador (rofi) con dos pestañas: **Apps** y **Atajos** (cambia con clic, `SHIFT + ←/→` o `CTRL + TAB`) |
| `SUPER + F1` | Ver todos los atajos, con buscador (el lanzador abierto en la pestaña Atajos) |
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
| `SUPER + 1…6` | Ir al workspace (`+ SHIFT` envía la ventana) |
| `SUPER + rueda` | Workspace siguiente / anterior del monitor actual |
| `SUPER + TAB` | Workspace anterior |
| `SUPER + A` / `SUPER + SHIFT + A` | Mostrar scratchpad / enviar al scratchpad |
| `Print` / `SHIFT + Print` | Captura de un área / pantalla completa |
| `SUPER + SHIFT + S` | Captura de un área y editarla |
| `SUPER + ESC` | Bloquear pantalla |
| `SUPER + M` | Menú de apagado |
| `SUPER + SHIFT + R` | Recargar config |
| `SUPER + SHIFT + M` | Cerrar sesión de golpe |
| `SUPER + SHIFT + G` | Modo juego (activar / desactivar) |

Cada app abre en su workspace (`hypr/.config/hypr/conf/apps.lua`): **1** editor (Code - OSS), **2** navegador, **3** Steam y juegos, **4** chat (Discord), **5** música, **6** libre. Al abrirla te lleva a su workspace; las terminales se abren donde estés.

Hay exactamente 6 workspaces, fijos por monitor (`hypr/.config/hypr/conf/workspaces.lua`): **1-3 en `HDMI-A-1`** (monitor principal, arranca en el 1) y **4-6 en `eDP-1`** (laptop, arranca en el 4). No se crean más: ni la rueda, ni el gesto de 3 dedos ni Waybar pasan del último.

La lista completa está en `hypr/.config/hypr/conf/keybinds.lua` y se ve con `SUPER + F1`: `scripts/rofi-atajos.sh` la lee en vivo de `hyprctl binds -j`, así que un atajo nuevo aparece solo. Cada atajo lleva `desc = "Categoría: Descripción"` (la categoría agrupa en el visor).

## Colores (pywal)

`SUPER + W` abre un selector de wallpapers (rofi, carpeta `$(xdg-user-dir PICTURES)/wallpapers`). Al elegir uno, `wallchange.sh` lo pone con `awww`, genera la paleta con pywal (`wal -n`) y `reload-theme.sh` repinta todo: bordes de Hyprland, Waybar, swaync y kitty (antes, `wal-accent.sh` elige el acento de la barra: el color de la paleta con mejor contraste sobre el fondo, mínimo 4.5:1); rofi y hyprlock toman los colores la próxima vez que se abren. Las plantillas están en `wal/.config/wal/templates/`.

- **KDE/Qt**: `scripts/wal-kde.sh` crea un esquema de color de KDE (PywalA/PywalB, alterna el nombre porque `plasma-apply-colorscheme` no reaplica el activo) desde la paleta, con contraste mínimo 4.5:1, y lo aplica: Dolphin, Ajustes y los popups de Plasma cambian en vivo. Afecta también a la sesión de Plasma (comparten `~/.config/kdeglobals`). Para dejar de usarlo: quitar la llamada a `wal-kde.sh` de `reload-theme.sh` y elegir otro esquema en Ajustes → Colores.

## Juegos

- **`SUPER + SHIFT + G`**: modo juego (sin animaciones, blur, sombras, redondeo ni huecos). Mientras está activo aparece un mando 󰊴 en la barra; clic para desactivarlo. Los valores están en `hypr/.config/hypr/conf/gamemode.lua`.
- Steam y sus juegos se abren en el workspace 3; las ventanas auxiliares de Steam (amigos, ajustes…) flotan.
- *Tearing* activado para juegos en pantalla completa (menos latencia).
- FreeSync configurado en el monitor externo (solo en pantalla completa), pero con esta APU (AMD Raven) el driver no permite VRR por HDMI: hoy no tiene efecto.
- Opcional: con Feral GameMode (`gamemode`, `lib32-gamemode`) y `gamemoderun %command%` en las opciones de lanzamiento de Steam, el modo juego podría activarse solo al abrir el juego (no configurado).
