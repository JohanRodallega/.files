#!/bin/bash
# Despierta y redibuja las pantallas apagándolas y encendiéndolas de verdad (modeset).
# Tras suspender, la pantalla de bloqueo podía quedarse congelada: hyprlock recibía el
# teclado pero la imagen no cambiaba (en el log de Hyprland: "Cannot commit when a
# page-flip is awaiting"). Un "dpms on" solo no basta si Hyprland cree que ya está
# encendida; apagar y encender obliga al driver a reiniciar la salida.
# Lo usan hypridle (after_sleep_cmd) y el atajo SUPER+CTRL+ESCAPE (funciona bloqueado).
# Sintaxis Lua de Hyprland 0.57 (ojo: un action inválido ALTERNA en vez de dar error).

hyprctl dispatch 'hl.dsp.dpms({ action = "off" })' >/dev/null
sleep 1
hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' >/dev/null

# Al reencender, XWayland puede perder el monitor primario (Wine/juegos dejan de recibir clics)
sleep 1
~/.config/scripts/xwayland-primary.sh
