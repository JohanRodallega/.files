#!/bin/bash
# Menú de salida (wlogout) con los colores de pywal. Lo abre el botón de apagado de waybar.
#
# Los iconos son SVG de línea con «currentColor» (en ~/.config/wlogout/icons). GTK3 no puede
# recolorearlos desde el CSS, así que en cada apertura se escriben copias con el color ya puesto
# en ~/.cache/wal/wlogout: <icono>.svg (foreground) y <icono>-hover.svg (acento de wal-accent.sh).
# Regenerar siempre cuesta milisegundos y así nunca quedan con la paleta anterior.

# Segundo clic en el botón: cerrar el menú en vez de abrir otro
if pkill -x wlogout; then
	exit 0
fi

WAL="$HOME/.cache/wal"
SRC="$HOME/.config/wlogout/icons"
OUT="$WAL/wlogout"

[[ -f "$WAL/colors-waybar-accent.css" ]] || "$HOME/.config/scripts/wal-accent.sh"

fg=$(jq -r '.special.foreground' "$WAL/colors.json" 2>/dev/null)
accent=$(sed -n 's/^@define-color accent \(#[0-9a-fA-F]\{6\}\);.*/\1/p' "$WAL/colors-waybar-accent.css" 2>/dev/null)
# Sin paleta (pywal aún no se ha ejecutado): colores neutros para que el menú siga funcionando
[[ "$fg" =~ ^#[0-9a-fA-F]{6}$ ]] || fg="#d8d8d8"
[[ -n "$accent" ]] || accent="$fg"

mkdir -p "$OUT"
for svg in "$SRC"/*.svg; do
	name=$(basename "$svg" .svg)
	sed "s/currentColor/$fg/g" "$svg" >"$OUT/$name.svg"
	sed "s/currentColor/$accent/g" "$svg" >"$OUT/$name-hover.svg"
done

# Una fila de 5 botones centrada: los márgenes (px) dejan una franja de ~220 px de alto en una
# pantalla de 1920x1080 (las dos de este equipo). wlogout aplica los mismos en cada monitor.
exec wlogout -b 5 -c 18 -T 430 -B 430 -L 440 -R 440 "$@"
