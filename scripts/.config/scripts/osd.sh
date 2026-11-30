#!/bin/bash
# Volumen y brillo con OSD (indicador en pantalla) como en KDE.
# Uso: osd.sh vol-up|vol-down|mute|mic-mute|bright-up|bright-down
# Con swayosd (y su servidor corriendo) lo hace swayosd-client, que cambia el valor y
# muestra el OSD. Si no, se usan wpctl/brightnessctl sin OSD (como antes).

paso=5

if command -v swayosd-client >/dev/null && pgrep -x swayosd-server >/dev/null; then
	case "$1" in
	vol-up) exec swayosd-client --output-volume "+$paso" --max-volume 100 ;;
	vol-down) exec swayosd-client --output-volume "-$paso" ;;
	mute) exec swayosd-client --output-volume mute-toggle ;;
	mic-mute) exec swayosd-client --input-volume mute-toggle ;;
	bright-up) exec swayosd-client --brightness "+$paso" ;;
	bright-down) exec swayosd-client --brightness "-$paso" ;;
	esac
else
	case "$1" in
	vol-up) exec wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ "$paso%+" ;;
	vol-down) exec wpctl set-volume @DEFAULT_AUDIO_SINK@ "$paso%-" ;;
	mute) exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
	mic-mute) exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
	bright-up) exec brightnessctl -e4 -n2 set "$paso%+" ;;
	bright-down) exec brightnessctl -e4 -n2 set "$paso%-" ;;
	esac
fi

echo "uso: osd.sh vol-up|vol-down|mute|mic-mute|bright-up|bright-down" >&2
exit 1
