-- Escritorios fijos por monitor
-- https://wiki.hypr.land/configuring/basics/workspace-rules/
--   Con el monitor: 6. HDMI-A-1 (principal, derecha): 1, 2, 3 — arranca en el 1
--                      eDP-1    (laptop, izquierda):  4, 5, 6 — arranca en el 4
--   Laptop sola:    3. eDP-1: 1, 2, 3. Lo que había en el 4/5/6 se junta en el 1/2/3
--                   (al reconectar no vuelve solo) y Super+4-6 llevan al 1-3.
-- persistent: existen siempre aunque estén vacíos, así waybar muestra siempre
-- 3 puntos por monitor y Super+rueda / el gesto (que solo recorren los existentes
-- del monitor) pasan también por los vacíos.
-- keybinds.lua y apps.lua usan M.real() vía require("conf.workspaces").

local M = {}

local EXTERNO, LAPTOP = "HDMI-A-1", "eDP-1"

-- nil si aún no hay monitores (primer arranque: la config se lee antes que las salidas)
local function laptop_sola()
	local mons = hl.get_monitors()
	if #mons == 0 then
		return nil
	end
	for _, m in ipairs(mons) do
		if m.name == EXTERNO then
			return false
		end
	end
	return true
end

-- Sin monitores todavía se asume el monitor conectado; si no lo está, monitor.added recarga
M.solo = laptop_sola() == true

-- Escritorio real del número N: con la laptop sola 4→1, 5→2, 6→3
function M.real(n)
	if M.solo and n > 3 then
		return n - 3
	end
	return n
end

local monitores = M.solo and { { salida = LAPTOP, escritorios = { 1, 2, 3 } } }
	or {
		{ salida = EXTERNO, escritorios = { 1, 2, 3 } },
		{ salida = LAPTOP, escritorios = { 4, 5, 6 } },
	}

for _, m in ipairs(monitores) do
	for i, ws in ipairs(m.escritorios) do
		hl.workspace_rule({
			workspace = tostring(ws),
			monitor = m.salida,
			default = (i == 1), -- el primero de cada monitor es el de inicio
			persistent = true,
		})
	end
end

-- Tras cargar (con los persistentes ya creados), poner cada escritorio en su sitio
local function ordenar()
	if M.solo then
		-- Juntar 4→1, 5→2, 6→3 y no quedarse en un escritorio que va a desaparecer
		for _, w in ipairs(hl.get_workspaces()) do
			if w.id and w.id >= 4 and w.id <= 6 then
				for _, win in ipairs(w:get_windows()) do
					hl.dispatch(hl.dsp.window.move({ workspace = w.id - 3, window = win, follow = false }))
				end
			end
		end
		local activo = hl.get_active_workspace(LAPTOP)
		if activo and activo.id and activo.id >= 4 and activo.id <= 6 then
			hl.dispatch(hl.dsp.focus({ workspace = activo.id - 3 }))
		end
	else
		-- Al reconectar, el 1-3 sigue en la laptop: devolverlo al monitor. Del 6 al 1, para
		-- que la laptop ya tenga el 4-6 al soltar el 1-3 y no cree un escritorio nuevo.
		for id = 6, 1, -1 do
			local w = hl.get_workspace(id)
			local dueno = id <= 3 and EXTERNO or LAPTOP
			if w and w.monitor and w.monitor.name ~= dueno and hl.get_monitor(dueno) then
				hl.dispatch(hl.dsp.workspace.move({ workspace = id, monitor = dueno }))
			end
		end
	end
end
-- En config.reloaded y no al cargar: al cargar aún no existen los escritorios persistentes
-- (y un hl.timer tumba `Hyprland --verify-config`)
hl.on("config.reloaded", ordenar)

-- Conectar o desconectar el monitor cambia de modo: recargar (config-only no toca los
-- monitores). Con espera: en monitor.removed la salida aún puede figurar en la lista.
local function revisar()
	hl.timer(function()
		local sola = laptop_sola()
		if sola ~= nil and sola ~= M.solo then
			hl.dispatch(hl.dsp.exec_cmd("hyprctl reload config-only"))
		end
	end, { timeout = 500, type = "oneshot" })
end
hl.on("monitor.added", revisar)
hl.on("monitor.removed", revisar)

return M
