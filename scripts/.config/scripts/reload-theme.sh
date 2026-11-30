#!/bin/bash
# Recarga los programas que leen los colores de pywal (~/.cache/wal).
# rofi y hyprlock leen los colores al arrancar: no necesitan recarga.

# Acento legible de waybar/swayosd (colors-waybar-accent.css): se recalcula con cada paleta
"$HOME/.config/scripts/wal-accent.sh"

# Apps Qt/KDE (Dolphin, Ajustes, popups de Plasma): esquema de color desde pywal, usa el acento
# anterior. En segundo plano: si falla o tarda no frena el resto (las apps abiertas cambian en vivo)
"$HOME/.config/scripts/wal-kde.sh" >/dev/null 2>&1 &

# Hyprland: vuelve a leer conf/look.lua -> bordes con colors-hyprland.lua
hyprctl reload >/dev/null

# Waybar: SIGUSR2 recarga config y CSS sin cerrar la barra
pkill -SIGUSR2 -x waybar

# swaync: recarga el CSS (importa colors-swaync.css)
swaync-client -rs >/dev/null 2>&1

# kitty: SIGUSR1 vuelve a leer kitty.conf (que incluye colors-kitty.conf)
pkill -SIGUSR1 -x kitty

# swayosd: solo lee su CSS al arrancar; se reinicia (vía Hyprland, para que no dependa
# de esta terminal) esperando a que el anterior suelte su nombre en D-Bus
if pgrep -x swayosd-server >/dev/null; then
	pkill -x swayosd-server
	for _ in {1..20}; do
		pgrep -x swayosd-server >/dev/null || break
		sleep 0.1
	done
	hyprctl dispatch 'hl.dsp.exec_cmd("swayosd-server")' >/dev/null
fi

exit 0
