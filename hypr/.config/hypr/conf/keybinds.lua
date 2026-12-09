-- Atajos de teclado
-- https://wiki.hypr.land/configuring/core/binds/
--
-- Todos los atajos llevan desc = "Categoría: Descripción". El visor de atajos
-- (Super+F1 o la pestaña Atajos de Super+D, scripts/rofi-atajos.sh) lee
-- `hyprctl binds -j`, agrupa por lo que va antes de ": " y muestra el resto.
-- Categorías: Aplicaciones, Sesión, Capturas, Ventanas, Foco, Mover, Tamaño,
-- Ratón, Escritorios, Scratchpad, Juegos, Multimedia. Un atajo nuevo sin desc sale en
-- el visor como "Sin categoría".

local P = require("conf.programs")
local mod = "SUPER"
local S = P.scripts

---- Aplicaciones ----
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(P.terminal), { desc = "Aplicaciones: Terminal" })
hl.bind(mod .. " + E", hl.dsp.exec_cmd(P.fileManager), { desc = "Aplicaciones: Archivos" })
hl.bind(mod .. " + B", hl.dsp.exec_cmd(P.browser), { desc = "Aplicaciones: Navegador" })
hl.bind(mod .. " + D", hl.dsp.exec_cmd(P.menu), { desc = "Aplicaciones: Lanzador de apps y atajos" })
hl.bind(mod .. " + F1", hl.dsp.exec_cmd(P.keys), { desc = "Aplicaciones: Ver todos los atajos" })
hl.bind(mod .. " + W", hl.dsp.exec_cmd(S .. "/rofi-wallpaper.sh"), { desc = "Aplicaciones: Cambiar wallpaper" })
hl.bind(mod .. " + SHIFT + V", hl.dsp.exec_cmd(S .. "/clipboard.sh"), { desc = "Aplicaciones: Historial del portapapeles" })
hl.bind(mod .. " + N", hl.dsp.exec_cmd("swaync-client -t -sw"), { desc = "Aplicaciones: Centro de notificaciones" })

-- Super + Alt: apps de uso frecuente (atajos de la config anterior)
hl.bind(mod .. " + ALT + B", hl.dsp.exec_cmd("kitty bluetuith"), { desc = "Aplicaciones: Bluetooth (bluetuith)" })
hl.bind(mod .. " + ALT + N", hl.dsp.exec_cmd("brave"), { desc = "Aplicaciones: Brave" })
hl.bind(mod .. " + ALT + F", hl.dsp.exec_cmd("firefox"), { desc = "Aplicaciones: Firefox" })
hl.bind(mod .. " + ALT + C", hl.dsp.exec_cmd("kitty cliamp"), { desc = "Aplicaciones: cliamp (música)" })

---- Sesión ----
hl.bind(mod .. " + M", hl.dsp.exec_cmd(S .. "/powermenu.sh"), { desc = "Sesión: Menú de apagado" })
hl.bind(mod .. " + ESCAPE", hl.dsp.exec_cmd("loginctl lock-session"), { desc = "Sesión: Bloquear pantalla" })
-- Rescate si la pantalla de bloqueo se congela (locked = funcionan aun con la sesión bloqueada)
hl.bind(mod .. " + CTRL + ESCAPE", hl.dsp.exec_cmd(S .. "/wake-displays.sh"), { locked = true, desc = "Sesión: Redibujar pantallas (si se congelan)" })
hl.bind(mod .. " + SHIFT + ESCAPE", hl.dsp.exec_cmd(S .. "/restart-lock.sh"), { locked = true, desc = "Sesión: Reiniciar pantalla de bloqueo" })
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit(), { desc = "Sesión: Cerrar sesión de golpe" })
hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config(), { desc = "Sesión: Recargar config" })

---- Capturas de pantalla (se guardan en ~/Imágenes/Capturas y se copian) ----
hl.bind("Print", hl.dsp.exec_cmd(S .. "/screenshot.sh area"), { desc = "Capturas: Captura de un área" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(S .. "/screenshot.sh full"), { desc = "Capturas: Pantalla completa" })
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(S .. "/screenshot.sh edit"), { desc = "Capturas: Captura de un área y editarla" })

---- Ventanas ----
hl.bind(mod .. " + Q", hl.dsp.window.close(), { desc = "Ventanas: Cerrar ventana" })
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }), { desc = "Ventanas: Flotante / tile" })
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), { desc = "Ventanas: Pantalla completa" })
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { desc = "Ventanas: Maximizar" })
hl.bind(mod .. " + P", hl.dsp.window.pseudo(), { desc = "Ventanas: Pseudo-tile" })
hl.bind(mod .. " + S", hl.dsp.layout("togglesplit"), { desc = "Ventanas: Girar la división (horiz./vert.)" })

-- Vim (H J K L) y flechas: mover el foco, mover la ventana, redimensionar
-- (tecla vim, flecha, dirección, dx, dy, nombre de la dirección, efecto del redimensionado)
local dirs = {
	{ "H", "LEFT", "left", -40, 0, "a la izquierda", "Estrechar la ventana" },
	{ "J", "DOWN", "down", 0, 40, "abajo", "Alargar la ventana" },
	{ "K", "UP", "up", 0, -40, "arriba", "Acortar la ventana" },
	{ "L", "RIGHT", "right", 40, 0, "a la derecha", "Ensanchar la ventana" },
}
for _, d in ipairs(dirs) do
	local vim, arrow, dir, dx, dy, nombre, tam = d[1], d[2], d[3], d[4], d[5], d[6], d[7]
	for _, key in ipairs({ vim, arrow }) do
		hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }), { desc = "Foco: Mover el foco " .. nombre })
		hl.bind(
			mod .. " + SHIFT + " .. key,
			hl.dsp.window.move({ direction = dir }),
			{ desc = "Mover: Mover la ventana " .. nombre }
		)
		hl.bind(
			mod .. " + CTRL + " .. key,
			hl.dsp.window.resize({ x = dx, y = dy, relative = true }),
			{ repeating = true, desc = "Tamaño: " .. tam }
		)
	end
end

-- Mover y redimensionar con el mouse
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, desc = "Ratón: Arrastrar para mover la ventana" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, desc = "Ratón: Arrastrar para redimensionar" })

---- Workspaces ----
-- Solo 6, fijos por monitor (conf/workspaces.lua): 1-3 en HDMI-A-1, 4-6 en eDP-1.
-- Super+N va al escritorio N (y a su monitor); Super+Shift+N le manda la ventana.
-- Con la laptop sola solo hay 1-3: ws.real() convierte 4-6 en 1-3.
local ws = require("conf.workspaces")
for i = 1, 6 do
	hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = ws.real(i) }), { desc = "Escritorios: Ir al escritorio " .. i })
	hl.bind(
		mod .. " + SHIFT + " .. i,
		hl.dsp.window.move({ workspace = ws.real(i) }),
		{ desc = "Escritorios: Mover la ventana al escritorio " .. i }
	)
end
hl.bind(mod .. " + TAB", hl.dsp.focus({ workspace = "previous" }), { desc = "Escritorios: Volver al escritorio anterior" })
-- m+1/m-1: solo los escritorios que existen en el monitor actual (nunca crea uno nuevo
-- ni salta al otro monitor, como haría e+1, que recorre los de todos los monitores)
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "m+1" }), { desc = "Escritorios: Siguiente del monitor" })
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "m-1" }), { desc = "Escritorios: Anterior del monitor" })

-- Scratchpad: un workspace oculto que aparece encima de todo
hl.bind(mod .. " + A", hl.dsp.workspace.toggle_special("magic"), { desc = "Scratchpad: Mostrar/ocultar" })
hl.bind(mod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:magic" }), { desc = "Scratchpad: Enviar la ventana" })

---- Juegos ----
-- Modo juego: sin animaciones, blur, sombras, redondeo ni huecos (scripts/gamemode.sh)
hl.bind(mod .. " + SHIFT + G", hl.dsp.exec_cmd(S .. "/gamemode.sh toggle"), { desc = "Juegos: Activar/desactivar el modo juego" })

---- Teclas multimedia ----
-- Las opciones van en una función para poder añadir la desc a cada atajo
local function media(desc, rep)
	return { locked = true, repeating = rep or false, desc = "Multimedia: " .. desc }
end
-- Volumen y brillo con osd.sh: OSD de swayosd si está instalado, si no wpctl/brightnessctl
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(S .. "/osd.sh vol-up"), media("Subir el volumen", true))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(S .. "/osd.sh vol-down"), media("Bajar el volumen", true))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(S .. "/osd.sh mute"), media("Silenciar el audio"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(S .. "/osd.sh mic-mute"), media("Silenciar el micrófono"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(S .. "/osd.sh bright-up"), media("Subir el brillo", true))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(S .. "/osd.sh bright-down"), media("Bajar el brillo", true))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), media("Siguiente pista"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), media("Reproducir / pausar"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), media("Reproducir / pausar"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), media("Pista anterior"))
