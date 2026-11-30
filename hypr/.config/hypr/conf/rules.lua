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

---- Popups de KDE Plasma (scripts/plasma-popup.sh abre los applets con plasmawindowed) ----
-- Flotantes bajo la barra (34 px + hueco), arriba a la derecha del monitor con foco, como
-- los popups del panel de KDE. Las reglas más específicas van después y ganan.
hl.window_rule({
	name = "plasma-popup",
	match = { class = "^org\\.kde\\.plasmawindowed$" },
	float = true,
	size = "400 500",
	move = "monitor_w-410 42",
	animation = "slide top",
})

-- Calendario del reloj: más ancho para que quepa el mes entero
hl.window_rule({
	name = "plasma-popup-reloj",
	match = { class = "^org\\.kde\\.plasmawindowed$", title = "^(Reloj digital|Digital Clock)$" },
	size = "460 440",
	move = "monitor_w-470 42",
})

-- Reproductor: arriba a la izquierda, bajo el visualizador de audio
hl.window_rule({
	name = "plasma-popup-media",
	match = { class = "^org\\.kde\\.plasmawindowed$", title = "^(Reproductor multimedia|Media Player)$" },
	size = "420 300",
	move = "10 42",
})

-- Como en KDE: el popup se cierra cuando otra ventana toma el foco.
-- (Clicar en la barra no mueve el foco; ahí manda el interruptor de plasma-popup.sh.)
hl.on("window.active", function(w)
	if not w or w.class == "org.kde.plasmawindowed" then
		return
	end
	for _, popup in ipairs(hl.get_windows({ class = "org.kde.plasmawindowed" })) do
		hl.dispatch(hl.dsp.window.close({ window = popup }))
	end
end)

---- Capas ----
-- Efecto vidrio en la barra: desenfoca lo que hay detrás (el fondo es semitransparente).
-- ignore_alpha: no desenfocar los píxeles casi transparentes (bordes redondeados, sombras).
hl.layer_rule({
	name = "waybar-blur",
	match = { namespace = "^waybar$" },
	blur = true,
	blur_popups = true,
	ignore_alpha = 0.3,
})
