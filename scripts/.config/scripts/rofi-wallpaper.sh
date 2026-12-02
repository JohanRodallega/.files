#!/bin/bash
# Selector de wallpapers en cuadrícula con miniaturas (Super+W)

# Carpeta de imágenes según xdg-user-dirs (en español es ~/Imágenes), sin barra final
WALLDIR="$(xdg-user-dir PICTURES)/wallpapers"

# Solo imágenes, ordenadas; acepta subcarpetas y espacios en el nombre
mapfile -d '' files < <(find "$WALLDIR" -type f -iregex '.*\.\(png\|jpe?g\|webp\|gif\)' -print0 | sort -z)
[ ${#files[@]} -eq 0 ] && exit

# rofi devuelve el índice (-format i): la ruta sale del array, no se reconstruye
# a partir del nombre (así funciona con subcarpetas o nombres repetidos)
idx=$(for file in "${files[@]}"; do
  printf '%s\0icon\x1f%s\n' "$(basename "${file%.*}")" "$file"
done | rofi -dmenu -i -show-icons -format i -p "Wallpapers" \
  -theme-str 'window { width: 1000px; }
              listview { columns: 4; lines: 3; }
              element { orientation: vertical; }
              element-icon { size: 180px; }
              element-text { horizontal-align: 0.5; }')

[ -z "$idx" ] && exit

# Ejecutar script principal
~/.config/scripts/wallchange.sh "${files[$idx]}"
