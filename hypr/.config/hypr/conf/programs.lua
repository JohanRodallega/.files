-- Programas por defecto. Cámbialos aquí y se actualizan en todos los atajos.
return {
	terminal = "kitty",
	fileManager = "dolphin",
	browser = "brave",
	-- Lanzador con pestañas Apps y Atajos (modi y pestañas en rofi/config.rasi)
	menu = "rofi -show drun",
	-- El mismo lanzador, abierto directamente en la pestaña Atajos (scripts/rofi-atajos.sh),
	-- más ancho que el de apps para que quepan sus tres columnas
	keys = "rofi -show Atajos -theme-str 'window { width: 820px; }'",
	scripts = os.getenv("HOME") .. "/.config/scripts",
}
