#!/bin/bash
# Actualizaciones pendientes para waybar: repos oficiales (checkupdates, no toca la BD
# del sistema) + AUR (yay -Qua, si yay está instalado).
# Sin actualizaciones, o si no se pudo consultar, imprime texto vacío y el módulo se oculta.

MAX=15 # paquetes listados en el tooltip
VACIO='{"text": ""}'

calcular() {
	local repo aur estado lista n_repo n_aur

	# checkupdates: 0 = hay, 2 = no hay, otro = error (sin red, mirror caído...)
	repo=$(checkupdates 2>/dev/null)
	estado=$?
	((estado == 0 || estado == 2)) || { echo "$VACIO"; return; }

	aur=""
	command -v yay >/dev/null && aur=$(yay -Qua 2>/dev/null)

	# Una línea por paquete, sin la antigüedad que añade yay ("[6d]")
	lista=$(printf '%s\n%s\n' "$repo" "$aur" | sed -E 's/[[:space:]]+\[[^]]*\]$//' | sed '/^[[:space:]]*$/d')
	[[ -z "$lista" ]] && { echo "$VACIO"; return; }

	n_repo=$(sed '/^$/d' <<<"$repo" | wc -l)
	n_aur=$(sed '/^$/d' <<<"$aur" | wc -l)

	# jq arma el JSON y escapa el markup de Pango del tooltip
	jq -nc --arg lista "$lista" --argjson repo "$n_repo" --argjson aur "$n_aur" --argjson max "$MAX" '
		def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
		($lista | split("\n")) as $l
		| ($repo + $aur) as $total
		| {
			text: "<span size=\"118%\">󰚰</span> \($total)",
			tooltip: ([
				"<b>\($total) \(if $total == 1 then "actualización" else "actualizaciones" end)</b> (\($repo) repos, \($aur) AUR)",
				""
			] + ($l[:$max] | map(sub(" -> "; " → ") | esc))
			  + (if ($l | length) > $max then ["… y \(($l | length) - $max) más"] else [] end)
			  + ["", "Clic: actualizar con yay -Syu"]
			| join("\n")),
			class: "pendientes"
		}' || echo "$VACIO"
}

# Waybar lanza este script a la vez en cada monitor, y dos checkupdates simultáneos chocan
# en el bloqueo de su BD temporal ("Cannot fetch updates"). Se serializan con flock y el
# segundo reutiliza el resultado del primero si tiene menos de un minuto.
dir="${XDG_RUNTIME_DIR:-/tmp}"
cache="$dir/waybar-updates.json"
exec 9>"$dir/waybar-updates.lock"
flock -w 120 9 || { echo "$VACIO"; exit 0; }

if [[ -z $(find "$cache" -newermt '-60 seconds' 2>/dev/null) ]]; then
	calcular >"$cache.tmp" && mv -f "$cache.tmp" "$cache"
fi
cat "$cache"
