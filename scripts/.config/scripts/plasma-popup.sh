#!/bin/bash
# Abre un applet real de KDE Plasma (plasmawindowed) como si fuera el popup del panel.
# Uso: plasma-popup.sh <applet>   p. ej. plasma-popup.sh org.kde.plasma.volume
#
# Funciona como un interruptor:
#   - si ese applet ya está abierto, lo cierra;
#   - si hay otro applet abierto, lo cierra y abre el pedido;
#   - si no hay ninguno, lo abre.
# plasmawindowed es de instancia única (D-Bus): un segundo lanzamiento reutiliza la ventana
# abierta y cambia el applet sin volver a aplicar las reglas de Hyprland (tamaño por título).
# Por eso siempre se cierra antes de abrir otro. Las reglas están en hypr/conf/rules.lua.

applet="${1:?uso: plasma-popup.sh <applet>}"
clase="org.kde.plasmawindowed"
estado="${XDG_RUNTIME_DIR:-/tmp}/plasma-popup.applet"

# Dirección de la ventana del popup en Hyprland (vacío si no hay)
ventana() {
	hyprctl clients -j | jq -r --arg c "$clase" '[.[] | select(.class == $c)][0].address // empty'
}

# Cierra el popup como el botón X (el proceso termina al cerrar su última ventana).
# Si no termina en ~1 s, lo mata para no dejar procesos huérfanos.
cerrar() {
	local addr
	addr="$(ventana)"
	[[ -n "$addr" ]] && hyprctl dispatch "hl.dsp.window.close({ window = 'address:$addr' })" >/dev/null
	for _ in {1..10}; do
		pgrep -x plasmawindowed >/dev/null || break
		sleep 0.1
	done
	pkill -x plasmawindowed 2>/dev/null
	rm -f "$estado"
}

if [[ -n "$(ventana)" ]]; then
	anterior="$(cat "$estado" 2>/dev/null)"
	cerrar
	# Mismo applet: era un clic para cerrar
	[[ "$anterior" == "$applet" ]] && exit 0
elif pgrep -x plasmawindowed >/dev/null; then
	# Proceso sin ventana (arrancando o colgado): empezar de cero
	cerrar
fi

echo "$applet" >"$estado"
setsid -f plasmawindowed "$applet" >/dev/null 2>&1
