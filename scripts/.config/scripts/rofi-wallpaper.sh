#!/bin/bash

# Carpeta de imágenes según xdg-user-dirs (en español es ~/Imágenes), sin barra final
WALLDIR="$(xdg-user-dir PICTURES)/wallpapers"

chosen=$(find "$WALLDIR" -type f | while read -r file; do
  echo -en "$(basename "$file")\x00icon\x1f$file\n"
done | rofi -dmenu -show-icons -p "Wallpapers")

[ -z "$chosen" ] && exit

wallpaper="$WALLDIR/$chosen"

# Ejecutar script principal
~/.config/scripts/wallchange.sh "$wallpaper"
