-- Modo juego (Super+Shift+G, scripts/gamemode.sh): opciones que se ponen encima de look.lua.
-- Solo datos. Lo aplican gamemode.sh en caliente (hyprctl eval) y look.lua al recargar la
-- config con el modo activo. Al desactivarlo, hyprctl reload vuelve a los valores de look.lua.
return {
	animations = { enabled = false },
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 1, -- borde mínimo: sigue viéndose qué ventana tiene el foco
	},
	decoration = {
		rounding = 0,
		shadow = { enabled = false },
		blur = { enabled = false },
	},
}
