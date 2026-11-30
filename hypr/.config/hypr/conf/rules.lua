-- Reglas de ventanas
-- https://wiki.hypr.land/configuring/core/rules/

-- Ignorar a las apps que intentan maximizarse solas
hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Arregla problemas al arrastrar en apps XWayland
hl.window_rule({
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},
	no_focus = true,
})

-- Ventanas que deben ser flotantes y centradas
hl.window_rule({
	name = "float-utilities",
	match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol|org.kde.polkit-kde-authentication-agent-1|com.gabm.satty|org.kde.kcalc)$" },
	float = true,
	center = true,
})

-- Diálogos de abrir/guardar archivos
hl.window_rule({
	name = "float-file-dialogs",
	match = { title = "^(Abrir|Guardar|Open|Save|Seleccionar|Select).*" },
	float = true,
	center = true,
})

-- Picture-in-picture del navegador: flotante y fijo en todos los workspaces
hl.window_rule({
	name = "pip",
	match = { title = "^(Picture.in.[Pp]icture|Imagen en imagen)$" },
	float = true,
	pin = true,
})

-- No bloquear la pantalla mientras ves algo en pantalla completa
hl.window_rule({
	name = "idle-inhibit-fullscreen",
	match = { class = ".*" },
	idle_inhibit = "fullscreen",
})

hl.window_rule({
	name = "move-hyprland-run",
	match = { class = "hyprland-run" },
	move = "20 monitor_h-120",
	float = true,
})
