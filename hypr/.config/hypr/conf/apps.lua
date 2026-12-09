-- Cada app en su escritorio (conf/workspaces.lua: 1-3 en HDMI-A-1, 4-6 en eDP-1;
-- con la laptop sola, ws.real() lleva lo del 4-6 al 1-3)
--   1 editor · 2 navegador · 3 juegos (Steam y juegos) · 4 chat · 5 música · 6 libre
-- Al abrir la app te lleva a su escritorio (sin "silent": si la lanzas es para usarla).
-- Solo apps instaladas; para añadir una, su clase sale en `hyprctl clients` o en el
-- StartupWMClass de su .desktop. Las terminales no se asignan: se abren donde estés.
-- Solo afecta a ventanas nuevas; las ya abiertas no se mueven al recargar.

local ws = require("conf.workspaces")

local apps = {
	-- Code - OSS (paquete code): code-oss en Wayland
	{ "editor", "^(code-oss|[Cc]ode)$", 1 },
	-- Navegadores (Brave, Firefox, Chrome: google-chrome en Wayland, Google-chrome en X)
	{ "navegador", "^(brave-browser|firefox|[Gg]oogle-chrome)$", 2 },
	-- Juegos de Steam y gamescope
	{ "juegos", "^(steam_app_\\d+|gamescope)$", 3 },
	-- Chat
	{ "chat", "^discord$", 4 },
}

-- Ventanas que no deben llevarte a otro escritorio aunque sean de esas apps:
-- el picture-in-picture del navegador (fijo en todos, ver rules.lua)
local excluir = "negative:^(Picture.in.[Pp]icture|Imagen en imagen)$"

for _, a in ipairs(apps) do
	hl.window_rule({
		name = "app-" .. a[1],
		match = { class = a[2], title = excluir },
		workspace = tostring(ws.real(a[3])),
	})
end

-- Steam: solo la ventana principal. Sus avisos ("amigo conectado") son ventanas aparte
-- con la misma clase y te arrastrarían al 3 desde cualquier escritorio.
hl.window_rule({
	name = "app-steam",
	match = { class = "^steam$", title = "^Steam$" },
	workspace = "3",
})

-- Spotify no está instalado. Si lo instalas: pone su clase después de abrir la ventana y
-- una regla por clase no le llega; se mueve en el evento window.class:
-- hl.on("window.class", function(w)
-- 	if w and w.class == "Spotify" then
-- 		hl.dispatch(hl.dsp.window.move({ workspace = ws.real(5), window = w }))
-- 	end
-- end)
