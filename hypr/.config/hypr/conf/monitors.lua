-- Monitores. Ver: hyprctl monitors
-- https://wiki.hypr.land/configuring/core/monitors/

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

-- Cualquier otro monitor que conectes (proyector, TV...)
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
