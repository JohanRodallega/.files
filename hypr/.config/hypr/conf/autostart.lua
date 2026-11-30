-- Programas que arrancan con la sesión
-- https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function()
	-- Desbloquea KWallet con la contraseña de login (sesiones de Chrome/Brave)
	hl.exec_cmd("/usr/lib/pam_kwallet_init")
	-- Ventana para pedir contraseña cuando una app necesita permisos de admin
	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

	hl.exec_cmd("waybar")
	-- Wallpaper: awww-daemon vuelve a poner solo el último fondo de cada monitor (lo guarda en
	-- ~/.cache/awww), así que no hace falta "sleep 1 && awww restore" como antes
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("swaync")
	-- OSD de volumen/brillo (scripts/osd.sh); solo si swayosd está instalado
	hl.exec_cmd("sh -c 'command -v swayosd-server >/dev/null && exec swayosd-server'")

	-- Bloqueo y suspensión por inactividad (ver hypridle.conf)
	hl.exec_cmd("hypridle")

	-- Historial del portapapeles (texto e imágenes)
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")

	-- Icono de control de ventiladores (nbfc-linux) en la bandeja de Waybar
	hl.exec_cmd("nbfc-qt-tray")

	-- Monitor primario de XWayland: HDMI-A-1. Sin primario, Wine pone la pantalla completa en
	-- 0,0 (eDP-1) y encierra el cursor ahí mientras el juego se ve en el escritorio 3 (HDMI):
	-- los clics no le llegan (pasaba con Marvel Rivals). Reintenta hasta que XWayland esté listo.
	hl.exec_cmd("sh -c 'for i in $(seq 20); do xrandr --output HDMI-A-1 --primary 2>/dev/null && exit; sleep 0.5; done'")
end)
