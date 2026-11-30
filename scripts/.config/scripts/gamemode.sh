#!/bin/bash
# Modo juego de Hyprland: sin animaciones, blur, sombras, redondeo ni huecos (borde mínimo).
#   gamemode.sh on | off | toggle | status | waybar
# Super+Shift+G lo alterna; el módulo custom/gamemode de waybar lo muestra (clic: apagar).
# Los valores están en ~/.config/hypr/conf/gamemode.lua: ON los aplica en caliente con
# hyprctl eval y OFF recarga la config (vuelven los de look.lua). Si Hyprland recarga con el
# modo activo (p. ej. al cambiar el wallpaper), look.lua lo vuelve a aplicar.
# Estado: $XDG_RUNTIME_DIR/hypr-gamemode (se borra solo al cerrar la sesión).

estado="${XDG_RUNTIME_DIR:-/tmp}/hypr-gamemode"
valores="$HOME/.config/hypr/conf/gamemode.lua"
SENAL=9 # "signal" de custom/gamemode en waybar/config.jsonc

activo() { [[ -e $estado ]]; }

# Fuera de Hyprland (p. ej. gamemoderun en la sesión de Plasma) no hay nada que cambiar
hay_hyprland() { hyprctl -j version >/dev/null 2>&1; }

avisar() {
	pkill -RTMIN+$SENAL -x waybar
	notify-send -e -a "Modo juego" -i input-gaming -t 2500 "$1" "$2"
}

encender() {
	hay_hyprland || exit 0
	activo && return
	touch "$estado"
	if ! hyprctl eval "hl.config(dofile('$valores'))" >/dev/null; then
		rm -f "$estado"
		notify-send -a "Modo juego" -u critical "Modo juego" "No se pudo aplicar (ver hyprctl eval)"
		exit 1
	fi
	avisar "Modo juego activado" "Sin animaciones, blur, sombras ni huecos"
}

apagar() {
	hay_hyprland || exit 0
	activo || return
	rm -f "$estado"
	# config-only: recarga las opciones sin reconfigurar los monitores (evita un parpadeo)
	hyprctl reload config-only >/dev/null
	avisar "Modo juego desactivado" "Vuelve la apariencia normal"
}

case "${1:-toggle}" in
on) encender ;;
off) apagar ;;
toggle) if activo; then apagar; else encender; fi ;;
status) if activo; then echo on; else echo off; fi ;;
# Salida JSON para waybar: texto vacío (módulo oculto) con el modo apagado
waybar)
	if activo; then
		printf '{"text": "󰊴", "tooltip": "Modo juego activado\\nClic: desactivarlo", "class": "activo"}\n'
	else
		printf '{"text": ""}\n'
	fi
	;;
*)
	echo "Uso: ${0##*/} on|off|toggle|status|waybar" >&2
	exit 2
	;;
esac
