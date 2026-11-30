#!/bin/bash
# Reinicia hyprlock si se quedó congelado (no muestra lo que escribes).
# Es seguro: al matar hyprlock la sesión sigue bloqueada por Hyprland y el nuevo
# hyprlock la vuelve a tomar (requiere misc.allow_session_lock_restore = true).
# Atajo: SUPER+SHIFT+ESCAPE (funciona con la pantalla bloqueada).

pgrep -x hyprlock >/dev/null || exit 0   # sin bloqueo activo no hace nada
pkill -9 -x hyprlock
sleep 0.5
hyprctl dispatch 'hl.dsp.exec_cmd("hyprlock")' >/dev/null
