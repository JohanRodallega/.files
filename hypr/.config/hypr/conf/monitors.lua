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
-- vrr = 2: FreeSync solo con una ventana en pantalla completa (juegos, vídeo). En el
-- escritorio la frecuencia variable hace parpadear algunos paneles y no aporta nada.
-- El EDID anuncia FreeSync por HDMI (60-180 Hz), pero hoy el driver (amdgpu, DCN 1.0)
-- marca la salida como vrr_capable = 0: Hyprland lo ignora sin error hasta que el kernel
-- lo soporte. Comprobar: hyprctl monitors -j → hardwareDetails.vrrCapable y vrr.
-- eDP-1 no lleva vrr: el panel del laptop no lo soporta.
hl.monitor({
	output = "HDMI-A-1",
	mode = "1920x1080@179.96",
	position = "1920x0",
	scale = 1,
	vrr = 2,
})

-- Cualquier otro monitor que conectes (proyector, TV...)
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})
