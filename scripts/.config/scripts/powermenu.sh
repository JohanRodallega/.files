#!/bin/bash
# Menú de apagado con rofi (Super+M)

options="  Bloquear
󰍃  Cerrar sesión
󰤄  Suspender
  Reiniciar
  Apagar"

chosen=$(echo -e "$options" | rofi -dmenu -i -p "Sesión" -theme-str 'window { width: 300px; }')

case "$chosen" in
  *Bloquear) loginctl lock-session ;;
  *"Cerrar sesión") hyprctl dispatch 'hl.dsp.exit()' ;;
  *Suspender) systemctl suspend ;;
  *Reiniciar) systemctl reboot ;;
  *Apagar) systemctl poweroff ;;
esac
