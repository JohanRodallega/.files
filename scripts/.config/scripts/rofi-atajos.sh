#!/bin/bash
# Visor de atajos de Hyprland: modo script de rofi (man rofi-script).
# Es la pestaña «Atajos» del lanzador (Super+D) y lo abre directo Super+F1.
#
# Lee `hyprctl binds -j` en vivo, así que nunca se desactualiza: cada atajo sale con su
# combinación y la desc de conf/keybinds.lua, que sigue la forma "Categoría: Descripción".
# Agrupa por categoría (en el orden en que aparecen en keybinds.lua) y, dentro, en el
# orden del archivo.
#
# Al elegir una fila no se ejecuta nada y rofi se cierra: es una chuleta, y Enter/Esc
# para salir es lo esperable (quedarse abierto obligaría a pulsar Esc siempre).

# rofi vuelve a llamar al script con la fila elegida (ROFI_RETV 1) o el texto escrito (2):
# no imprimir nada hace que se cierre.
[[ "${ROFI_RETV:-0}" != 0 ]] && exit 0

printf '\0prompt\x1fAtajos\n'
printf '\0message\x1fAtajos de teclado · escribe para buscar\n'
printf '\0markup-rows\x1ftrue\n'
printf '\0no-custom\x1ftrue\n'

if ! binds=$(timeout 2 hyprctl binds -j 2>/dev/null) || ! jq -e 'length > 0' <<<"$binds" >/dev/null 2>&1; then
	printf 'No se pudo leer hyprctl binds (¿está corriendo Hyprland?)\0nonselectable\x1ftrue\n'
	exit 0
fi

# Cada fila: el texto plano (es lo que filtra rofi: combinación, descripción y categoría),
# «display» con el markup de Pango y «meta» con los nombres crudos (SUPER, RETURN...) para
# que también encuentre "return" o "XF86". La combinación va en negrita y la categoría
# tenue, sin color fijo: así se leen igual sobre la fila seleccionada (color de pywal).
# Las columnas se alinean con espacios: el tema de rofi usa una fuente monoespaciada.
jq -r '
	def modnames: . as $m
		| [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"],
		   [2, "Caps"], [16, "Mod2"], [32, "Mod3"], [128, "Mod5"]]
		| map(select(($m / .[0] | floor) % 2 == 1) | .[1]);
	def keyname: {
		"RETURN": "Enter", "ESCAPE": "Esc", "TAB": "Tab", "SPACE": "Espacio",
		"Print": "Impr", "LEFT": "←", "RIGHT": "→", "UP": "↑", "DOWN": "↓",
		"mouse:272": "Clic izq.", "mouse:273": "Clic der.", "mouse:274": "Clic central",
		"mouse_down": "Rueda ↓", "mouse_up": "Rueda ↑",
		"XF86AudioRaiseVolume": "Subir volumen", "XF86AudioLowerVolume": "Bajar volumen",
		"XF86AudioMute": "Silenciar", "XF86AudioMicMute": "Silenciar mic",
		"XF86MonBrightnessUp": "Subir brillo", "XF86MonBrightnessDown": "Bajar brillo",
		"XF86AudioNext": "Siguiente", "XF86AudioPrev": "Anterior",
		"XF86AudioPlay": "Play", "XF86AudioPause": "Pausa"
	}[.] // (if length == 1 then ascii_upcase else . end);
	def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
	def pad($n): . + (" " * ([$n - length, 0] | max));

	[ to_entries[] | .key as $i | .value
		| (if .has_description then .description else "" end) as $d
		| ($d | capture("^(?<c>[^:]+): (?<t>.*)$") // {c: "Sin categoría", t: (if $d == "" then "(sin descripción)" else $d end)}) as $p
		| { i: $i, cat: $p.c, desc: $p.t,
		    combo: ((.modmask | modnames) + [.key | keyname] | join(" + ")),
		    raw: ((.modmask | modnames | map(ascii_upcase)) + [.key] | join(" ")) } ]
	| (map(.combo | length) | max) as $wc
	| (map(.desc | length) | max) as $wd
	# Orden de las categorías: la primera aparición en keybinds.lua; "Sin categoría" al final
	| (reduce .[] as $r ({}; if has($r.cat) then . else .[$r.cat] = length end)) as $orden
	| sort_by(if .cat == "Sin categoría" then 1e9 else $orden[.cat] end, .i)[]
	| "\(.combo | pad($wc + 2))\(.desc | pad($wd + 2))\(.cat)"
	  + "\u0000display\u001f"
	  + "<b>\(.combo | esc)</b>" + (" " * ($wc + 2 - (.combo | length)))
	  + (.desc | esc) + (" " * ($wd + 2 - (.desc | length)))
	  + "<span alpha=\"50%\">\(.cat | esc)</span>"
	  + "\u001fmeta\u001f\(.raw)"
' <<<"$binds"
