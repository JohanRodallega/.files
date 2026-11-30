#!/bin/bash
# Cambia el wallpaper (awww), genera la paleta con pywal y recarga el tema.
# Uso: wallchange.sh <imagen>   (lo llama rofi-wallpaper.sh con Super+W)

WALL="$1"

if [ ! -f "$WALL" ]; then
  echo "Wallpaper no encontrado: $WALL" >&2
  exit 1
fi

# Si el daemon no está (p. ej. se cerró), que lo arranque Hyprland y esperar a que responda
if ! awww query >/dev/null 2>&1; then
  hyprctl dispatch 'hl.dsp.exec_cmd("awww-daemon")' >/dev/null
  for _ in $(seq 30); do
    awww query >/dev/null 2>&1 && break
    sleep 0.1
  done
fi

# Sin -o: la misma imagen en todos los monitores, con un círculo que crece desde el centro
awww img "$WALL" --transition-type grow --transition-pos center \
  --transition-duration 1.2 --transition-fps 60

# Paleta: -n para que wal no ponga el fondo (lo hace awww) y -e para que no recargue nada
# por su cuenta (de eso se encarga reload-theme.sh, una sola vez)
wal -i "$WALL" -n -e -q

"$HOME/.config/scripts/reload-theme.sh"
