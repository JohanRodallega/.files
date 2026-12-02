#!/bin/bash
# Textos de la pantalla de bloqueo (hyprlock los pide con cmd[update:...]).
# Va en un script aparte porque en hyprlock.conf "$" y "#" tienen otro significado.
# Uso: lock-info.sh battery | music

case "$1" in
battery)
    ps=/sys/class/power_supply
    bat=$(compgen -G "$ps/BAT*" | head -n1)   # la primera batería; sin batería no muestra nada
    [ -n "$bat" ] || exit 0
    cap=$(cat "$bat/capacity")
    if [ "$(cat "$ps"/AC*/online 2>/dev/null | head -n1)" = 1 ]; then
        icon=󰂄
    else
        # Icono según la carga (10 escalones)
        icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
        icon=${icons[$((cap / 10))]}
    fi
    echo "$icon  $cap%"
    ;;
music)
    # Solo lo que está sonando; en pausa o sin reproductor no muestra nada
    [ "$(playerctl status 2>/dev/null)" = Playing ] || exit 0
    artist=$(playerctl metadata artist 2>/dev/null)
    title=$(playerctl metadata title 2>/dev/null)
    text=${artist:+$artist — }$title
    [ ${#text} -gt 60 ] && text="${text:0:59}…"   # recorta por caracteres, no bytes
    shopt -u patsub_replacement 2>/dev/null   # que "&" no sea "lo encontrado" (bash 5.2)
    text=${text//&/&amp;}; text=${text//</&lt;}; text=${text//>/&gt;}   # escapar para pango
    echo "󰎆  $text"
    ;;
esac
