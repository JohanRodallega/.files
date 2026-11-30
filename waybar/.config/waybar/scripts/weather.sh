#!/bin/bash
# Clima para waybar (wttr.in).
# La ubicación se lee de ~/.config/weather/location (fuera del repo, para no publicarla),
# p. ej. "Bogota,Colombia". Si no existe, wttr.in la deduce por la IP.

location=""
[[ -r "$HOME/.config/weather/location" ]] && location=$(head -n1 "$HOME/.config/weather/location")

weather=$(curl -s --max-time 10 "wttr.in/${location// /+}?format=1")

echo "{\"text\":\"$weather\",\"tooltip\":\"Clima actual\"}"
