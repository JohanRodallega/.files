#!/bin/bash
# Historial del portapapeles (Super+Shift+V): elige una entrada y queda copiada.
# Alt+D borra la entrada seleccionada (p. ej. una contraseña) y vuelve a abrir el menú.

while true; do
  chosen=$(cliphist list | rofi -dmenu -i -p "Portapapeles" -display-columns 2 \
    -kb-custom-1 "Alt+d" -mesg "Alt+D: borrar entrada")
  status=$?

  case $status in
    0) printf '%s' "$chosen" | cliphist decode | wl-copy; exit ;;
    10) [ -n "$chosen" ] && printf '%s' "$chosen" | cliphist delete ;;
    *) exit ;;
  esac
done
