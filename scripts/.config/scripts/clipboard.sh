#!/bin/bash
# Historial del portapapeles (Super+Shift+V): elige una entrada y queda copiada

cliphist list | rofi -dmenu -i -p "Portapapeles" -display-columns 2 | cliphist decode | wl-copy
