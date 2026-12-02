#!/bin/bash
# Menú de apagado con rofi (Super+M)

options="  Bloquear
󰍃  Cerrar sesión
󰤄  Suspender
  Reiniciar
  Apagar"

rofi_menu() {
  rofi -dmenu -i -p "$1" -theme-str 'window { width: 300px; }'
}

# Lo que cierra las apps abiertas pide confirmación: un clic equivocado no debe apagar
confirm() {
  [ "$(printf 'No\nSí' | rofi_menu "¿$1?")" = "Sí" ]
}

chosen=$(echo -e "$options" | rofi_menu "Sesión")

case "$chosen" in
  *Bloquear) loginctl lock-session ;;
  *"Cerrar sesión") confirm "Cerrar sesión" && hyprctl dispatch 'hl.dsp.exit()' ;;
  *Suspender) systemctl suspend ;;
  *Reiniciar) confirm "Reiniciar" && systemctl reboot ;;
  *Apagar) confirm "Apagar" && systemctl poweroff ;;
esac
