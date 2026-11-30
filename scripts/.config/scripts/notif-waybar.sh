#!/bin/bash
# Estado de las notificaciones (swaync) para waybar: módulo custom/notifications.
# swaync-client -swb emite un JSON por cada cambio; jq oculta el contador cuando es 0.
#
# Sin huérfanos: waybar mata a este proceso (que con exec pasa a ser jq) al salir o recargar.
# setpriv --pdeathsig hace que el kernel termine a jq si muere waybar, y a swaync-client si muere jq.
exec setpriv --pdeathsig TERM jq --unbuffered -c 'if .text == "0" then .text = "" else . end' \
	< <(exec setpriv --pdeathsig KILL swaync-client -swb)
