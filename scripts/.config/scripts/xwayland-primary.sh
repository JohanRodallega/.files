#!/bin/bash
# Pone HDMI-A-1 como monitor primario de XWayland. Sin primario, Wine pone la pantalla
# completa en 0,0 (eDP-1) y encierra el cursor ahí mientras el juego se ve en el HDMI:
# los clics no le llegan (pasaba con Marvel Rivals).
# El primario se pierde cuando XWayland vuelve a crear las salidas (al despertar de
# suspender con wake-displays.sh, al reconectar el monitor), así que se vuelve a poner.
# Lo usan autostart.lua (al iniciar y en monitor.added) y wake-displays.sh.
# Reintenta hasta 10 s por si XWayland o la salida aún no están listos.

for _ in $(seq 20); do
	xrandr --output HDMI-A-1 --primary 2>/dev/null && exit 0
	sleep 0.5
done
exit 1
