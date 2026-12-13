-- Monitores. Ver: hyprctl monitors
-- https://wiki.hypr.land/configuring/core/monitors/

-- El TV LG 4K entra por la misma salida que el monitor de 180 Hz (HDMI-A-1), así que se
-- reconoce por su descripción. Devuelve su salida o nil.
local function salida_tv()
	for _, m in ipairs(hl.get_monitors()) do
		if m.description and m.description:find("LG TV", 1, true) then
			return m.name
		end
	end
	return nil
end

-- Al arrancar la config se lee antes que las salidas (lista vacía): lo corrige la recarga
-- de abajo en cuanto aparece el TV.
local TV = salida_tv()

if TV then
	-- TV arriba y laptop debajo (rack). 4K con escala 2: se ve nítido y todo conserva el
	-- tamaño de 1920x1080, así la laptop (1920 de ancho) queda alineada justo debajo.
	hl.monitor({
		output = TV,
		mode = "3840x2160@60",
		position = "0x0",
		scale = 2,
		vrr = 0,
	})
	hl.monitor({
		output = "eDP-1",
		mode = "1920x1080@59.98",
		position = "0x1080",
		scale = 1,
	})
else
	-- Pantalla del laptop, a la izquierda
	hl.monitor({
		output = "eDP-1",
		mode = "1920x1080@59.98",
		position = "0x0",
		scale = 1,
	})

	-- Monitor externo a 180 Hz, a la derecha
	-- vrr = 0 explícito: si solo se quita la línea, una recarga conserva el valor anterior.
	-- Sin vrr: el EDID anuncia FreeSync por HDMI (60-180 Hz), pero el driver (amdgpu, DCN 1.0)
	-- marca la salida como vrr_capable = 0. Con vrr = 2, cada pantalla completa intentaba
	-- activarlo, fallaba ("No Adaptive sync support for output") y forzaba un modeset que
	-- apagaba el monitor un segundo. Comprobar soporte: en el log de Hyprland
	-- (/run/user/1000/hypr/*/hyprland.log) buscar "incapable of vrr"; hyprctl monitors -j
	-- solo trae "vrr" (si está activo ahora), no si la salida lo admite.
	-- eDP-1 tampoco lleva vrr: el panel del laptop no lo soporta.
	hl.monitor({
		output = "HDMI-A-1",
		mode = "1920x1080@179.96",
		position = "1920x0",
		scale = 1,
		vrr = 0,
	})
end

-- Cualquier otro monitor que conectes (proyector, TV...)
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

-- Conectar o desconectar el TV cambia la disposición: recarga completa (config-only no
-- vuelve a aplicar las reglas de monitor). Con espera: en monitor.removed la salida aún
-- puede figurar en la lista.
local function revisar()
	hl.timer(function()
		if (salida_tv() ~= nil) ~= (TV ~= nil) then
			hl.dispatch(hl.dsp.exec_cmd("hyprctl reload"))
		end
	end, { timeout = 500, type = "oneshot" })
end
hl.on("monitor.added", revisar)
hl.on("monitor.removed", revisar)
