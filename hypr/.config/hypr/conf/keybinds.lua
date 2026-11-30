-- Atajos de teclado
-- https://wiki.hypr.land/configuring/core/binds/

local P = require("conf.programs")
local mod = "SUPER"
local S = P.scripts

---- Aplicaciones ----
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(P.terminal), { desc = "Terminal" })
hl.bind(mod .. " + E", hl.dsp.exec_cmd(P.fileManager), { desc = "Archivos" })
hl.bind(mod .. " + B", hl.dsp.exec_cmd(P.browser), { desc = "Navegador" })
hl.bind(mod .. " + D", hl.dsp.exec_cmd(P.menu), { desc = "Lanzador de apps" })
hl.bind(mod .. " + W", hl.dsp.exec_cmd(S .. "/rofi-wallpaper.sh"), { desc = "Cambiar wallpaper" })
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(S .. "/clipboard.sh"), { desc = "Historial del portapapeles" })
hl.bind(mod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { desc = "Centro de notificaciones" })

-- Super + Alt: apps de uso frecuente (atajos de la config anterior)
hl.bind(mod .. " + ALT + B", hl.dsp.exec_cmd("kitty bluetuith"), { desc = "Bluetooth (bluetuith)" })
hl.bind(mod .. " + ALT + N", hl.dsp.exec_cmd("brave"), { desc = "Brave" })
hl.bind(mod .. " + ALT + F", hl.dsp.exec_cmd("firefox"), { desc = "Firefox" })
hl.bind(mod .. " + ALT + C", hl.dsp.exec_cmd("kitty cliamp"), { desc = "cliamp (música)" })

---- Sesión ----
hl.bind(mod .. " + M", hl.dsp.exec_cmd(S .. "/powermenu.sh"), { desc = "Menú de apagado" })
hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("loginctl lock-session"), { desc = "Bloquear pantalla" })
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit(), { desc = "Cerrar sesión de golpe" })
hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config(), { desc = "Recargar config" })

---- Capturas de pantalla (se guardan en ~/Imágenes/Capturas y se copian) ----
hl.bind("Print", hl.dsp.exec_cmd(S .. "/screenshot.sh area"), { desc = "Captura de un área" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(S .. "/screenshot.sh full"), { desc = "Captura de pantalla completa" })
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(S .. "/screenshot.sh edit"), { desc = "Captura de un área y editarla" })

---- Ventanas ----
hl.bind(mod .. " + Q", hl.dsp.window.close(), { desc = "Cerrar ventana" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { desc = "Flotante / tile" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { desc = "Pantalla completa" })
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { desc = "Maximizar" })
hl.bind(mod .. " + P", hl.dsp.window.pseudo(), { desc = "Pseudo-tile" })
hl.bind(mod .. " + S", hl.dsp.layout("togglesplit"), { desc = "Cambiar división horizontal/vertical" })

-- Vim (H J K L) y flechas: mover el foco, mover la ventana, redimensionar
local dirs = {
	{ "H", "LEFT", "left", -40, 0 },
	{ "J", "DOWN", "down", 0, 40 },
	{ "K", "UP", "up", 0, -40 },
	{ "L", "RIGHT", "right", 40, 0 },
}
for _, d in ipairs(dirs) do
	local vim, arrow, dir, dx, dy = d[1], d[2], d[3], d[4], d[5]
	for _, key in ipairs({ vim, arrow }) do
		hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
		hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
		hl.bind(
			mod .. " + CTRL + " .. key,
			hl.dsp.window.resize({ x = dx, y = dy, relative = true }),
			{ repeating = true }
		)
	end
end

-- Mover y redimensionar con el mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---- Workspaces ----
for i = 1, 10 do
	local key = i % 10 -- el 10 es la tecla 0
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }), { desc = "Workspace anterior" })
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad: un workspace oculto que aparece encima de todo
hl.bind(mod .. " + A", hl.dsp.workspace.toggle_special("magic"), { desc = "Mostrar/ocultar scratchpad" })
hl.bind(mod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }), { desc = "Enviar al scratchpad" })

---- Teclas multimedia ----
local media = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), media)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), media)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), media)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), media)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
