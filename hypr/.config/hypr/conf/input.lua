-- Teclado, mouse y touchpad
-- https://wiki.hypr.land/configuring/core/devices/

hl.config({
	input = {
		kb_layout = "latam",
		kb_variant = "",
		kb_model = "",
		kb_options = "",
		kb_rules = "",
		numlock_by_default = true,

		follow_mouse = 1,
		sensitivity = 0,

		touchpad = {
			natural_scroll = false,
		},
	},
})

-- Deslizar 3 dedos en el touchpad para cambiar de workspace
hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
