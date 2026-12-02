-- Apariencia: gaps, bordes, blur, sombras y animaciones
-- https://wiki.hypr.land/configuring/core/config-options/

-- Colores de pywal (los genera wal desde ~/.config/wal/templates/colors-hyprland.lua).
-- pcall: si wal aún no se ha ejecutado (clon nuevo) el archivo no existe y se usan los de respaldo.
local ok, wal = pcall(dofile, os.getenv("HOME") .. "/.cache/wal/colors-hyprland.lua")
if not ok or type(wal) ~= "table" then
	wal = {}
end

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 10,
		border_size = 3,

		col = {
			active_border = wal.color4 or "rgba(33ccffee)",
			inactive_border = wal.color0 or "rgba(595959aa)",
		},

		resize_on_border = true,
		-- Tearing: menos latencia en juegos. Solo actúa en ventanas con la regla immediate
		-- (conf/rules.lua) y en pantalla completa; el resto del escritorio no cambia.
		allow_tearing = true,
		layout = "dwindle",
	},

	decoration = {
		rounding = 14,
		rounding_power = 2,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 50,
			render_power = 3,
			color = "rgba(00000055)",
		},

		blur = {
			enabled = true,
			size = 8,
			passes = 2,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = true,
	},

	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	scrolling = {
		fullscreen_on_one_column = true,
	},

	misc = {
		force_default_wallpaper = -1,
		disable_hyprland_logo = false,
		-- Si hyprlock se cae, permite relanzarlo desde una TTY (Ctrl+Alt+F3) en vez de
		-- quedar atrapado en la pantalla roja de "lockdead" y tener que apagar.
		allow_session_lock_restore = true,
	},

	layers = {
		allow_new_top_layers_over_existing_fullscreen = true,
	},

	render = {
		-- Sin cambio automático a HDR: el monitor HDMI anuncia HDR y, al poner en pantalla
		-- completa un video HDR (Brave), Hyprland le mandaba metadatos HDR10. En amdgpu eso
		-- fuerza un modeset y la pantalla se iba a negro un momento al entrar y al salir.
		-- Se ve en el kernel: journalctl -k | grep 'HDR SB' (sb[1] = 02 es PQ/HDR, 00 es SDR).
		cm_auto_hdr = 0,
	},
})

-- Curva y animaciones de la config anterior (formato viejo: animation = nombre,on,velocidad,curva[,estilo])
hl.curve("smooth", { type = "bezier", points = { { 0.25, 0.1 }, { 0.25, 1.0 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "smooth", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "smooth" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "smooth" })

-- Modo juego activo (scripts/gamemode.sh crea este archivo): si la config se recarga
-- (p. ej. al cambiar el wallpaper) se vuelve a aplicar en vez de perderse a medias.
local modo_juego = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr-gamemode", "r")
if modo_juego then
	modo_juego:close()
	hl.config(require("conf.gamemode"))
end
