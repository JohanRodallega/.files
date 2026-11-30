#!/bin/bash
# Recarga los programas que leen los colores de pywal (~/.cache/wal).
# rofi y hyprlock leen los colores al arrancar: no necesitan recarga.

# Hyprland: vuelve a leer conf/look.lua -> bordes con colors-hyprland.lua
hyprctl reload >/dev/null

# Waybar: SIGUSR2 recarga config y CSS sin cerrar la barra
pkill -SIGUSR2 -x waybar

# swaync: recarga el CSS (importa colors-swaync.css)
swaync-client -rs >/dev/null 2>&1

# kitty: SIGUSR1 vuelve a leer kitty.conf (que incluye colors-kitty.conf)
pkill -SIGUSR1 -x kitty

exit 0
