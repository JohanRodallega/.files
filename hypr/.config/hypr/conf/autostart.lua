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
end)
