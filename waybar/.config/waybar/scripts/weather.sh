#!/bin/bash
# Clima para waybar (wttr.in, formato JSON j1): icono + temperatura y pronóstico en el tooltip.
# La ubicación se lee de ~/.config/weather/location (fuera del repo, para no publicarla),
# p. ej. "Bogota,Colombia". Si no existe, wttr.in la deduce por la IP.
# Ante cualquier fallo (sin red, timeout, respuesta que no es JSON) imprime texto vacío
# y waybar oculta el módulo en vez de mostrar el error.

ocultar() { echo '{"text": ""}'; exit 0; }

location=""
[[ -r "$HOME/.config/weather/location" ]] && location=$(head -n1 "$HOME/.config/weather/location")

datos=$(curl -sf --max-time 10 "https://wttr.in/${location// /+}?format=j1&lang=es") || ocultar
jq -e '.current_condition[0].temp_C' <<<"$datos" >/dev/null 2>&1 || ocultar

# ¿De noche? Compara la hora actual con el amanecer/atardecer del día (formato "05:46 AM")
IFS='|' read -r amanecer atardecer < <(jq -r '.weather[0].astronomy[0] | "\(.sunrise)|\(.sunset)"' <<<"$datos")
ahora=$(date +%H%M)
sale=$(LC_ALL=C date -d "$amanecer" +%H%M 2>/dev/null) || sale=0600
pone=$(LC_ALL=C date -d "$atardecer" +%H%M 2>/dev/null) || pone=1800
noche=false
((10#$ahora < 10#$sale || 10#$ahora >= 10#$pone)) && noche=true

# Icono Nerd Font (Material Design) según el código de tiempo de WWO que usa wttr.in
icono() {
	case "$1" in
	113) $noche && echo "󰖔" || echo "󰖙" ;;           # despejado
	116) $noche && echo "󰼱" || echo "󰖕" ;;           # parcialmente nublado
	119 | 122) echo "󰖐" ;;                           # nublado
	143 | 248 | 260) echo "󰖑" ;;                     # niebla
	200 | 386 | 389) echo "󰙾" ;;                     # tormenta
	392 | 395) echo "󰖓" ;;                           # tormenta con nieve
	299 | 302 | 305 | 308 | 356 | 359) echo "󰖖" ;;  # lluvia fuerte
	176 | 263 | 266 | 293 | 296 | 353) echo "󰖗" ;;  # lluvia ligera
	227 | 230 | 323 | 326 | 329 | 332 | 335 | 338 | 368 | 371) echo "󰖘" ;; # nieve
	*) echo "󰖗" ;;                                   # aguanieve, granizo y demás
	esac
}

codigo=$(jq -r '.current_condition[0].weatherCode' <<<"$datos")

# El tooltip es markup de Pango: se escapan &, < y > de los textos que vienen de la web
# Lugar: el del archivo de ubicación (la estación más cercana de wttr.in suele ser otro pueblo)
jq -c --arg icono "$(icono "$codigo")" --arg lugar "${location//,/, }" '
	def esc: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
	def desc: ((.lang_es // .weatherDesc)[0].value // "") | esc;
	.current_condition[0] as $c
	| (if $lugar != "" then $lugar else (.nearest_area[0] | "\(.areaName[0].value), \(.country[0].value)") end | esc) as $lugar
	| ["Hoy", "Mañana", "Pasado mañana"] as $dias
	| {
		text: "<span size=\"118%\">\($icono)</span> \($c.temp_C)°",
		tooltip: ([
			"<b>\($lugar)</b>",
			"\($c | desc) · \($c.temp_C)°C (sensación \($c.FeelsLikeC)°C)",
			"Humedad \($c.humidity)% · Viento \($c.windspeedKmph) km/h",
			""
		] + [.weather | to_entries[] | "\($dias[.key]): \(.value.mintempC)° – \(.value.maxtempC)°, \(.value.hourly[4] | desc)"]
		| join("\n")),
		class: "clima"
	}' <<<"$datos" 2>/dev/null || ocultar
