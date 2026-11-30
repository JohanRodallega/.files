#!/bin/bash
# Capturas de pantalla
#   area  -> seleccionas un área, se guarda y se copia
#   full  -> pantalla del monitor activo, se guarda y se copia
#   edit  -> seleccionas un área y se abre en satty para anotarla

DIR="$(xdg-user-dir PICTURES)/Capturas"
mkdir -p "$DIR"
FILE="$DIR/$(date +%Y-%m-%d_%H-%M-%S).png"

case "$1" in
  area)
    geom=$(slurp) || exit 0
    grim -g "$geom" "$FILE"
    ;;
  full)
    output=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
    grim -o "$output" "$FILE"
    ;;
  edit)
    geom=$(slurp) || exit 0
    grim -g "$geom" - | satty --filename - --output-filename "$FILE" --copy-command wl-copy --early-exit
    exit 0
    ;;
  *)
    echo "Uso: $0 area|full|edit" >&2
    exit 1
    ;;
esac

wl-copy < "$FILE"
notify-send -i "$FILE" "Captura guardada" "$FILE"
