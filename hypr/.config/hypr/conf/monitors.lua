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
hl.monitor({
	output = "HDMI-A-1",
	mode = "1920x1080@179.96",
	position = "1920x0",
	scale = 1,
})

-- Cualquier otro monitor que conectes (proyector, TV...)
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
