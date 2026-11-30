#!/bin/bash
# Color de acento legible para la barra, calculado desde la paleta de pywal.
# Escribe ~/.cache/wal/colors-waybar-accent.css con «@define-color accent #rrggbb;»
# (lo importan waybar y swayosd). Lo llaman reload-theme.sh e install.sh tras cada wal.
#
# Por qué un script y no una plantilla de pywal: las plantillas de pywal16 solo admiten
# modificadores fijos (lighten/darken/saturate con un porcentaje); no pueden elegir el color
# según su contraste con el fondo, que cambia con cada wallpaper.
#
# Regla: de color1-6 y color9-14, el de mayor contraste WCAG con el background. Si ninguno
# llega a 4.5:1, se toma el más saturado y se aclara (u oscurece, con fondo claro) hasta llegar.
# El contraste se mide contra el fondo y contra la píldora de waybar (foreground al 8 % sobre
# el fondo, ver style.css), y cuenta el peor de los dos: es donde va el reloj.

COLORS="$HOME/.cache/wal/colors.json"
OUT="$HOME/.cache/wal/colors-waybar-accent.css"

[[ -f "$COLORS" ]] || { echo "wal-accent: falta $COLORS" >&2; exit 1; }

python3 -I - "$COLORS" "$OUT" <<'EOF'
import colorsys, json, sys

src, out = sys.argv[1], sys.argv[2]
with open(src) as f:
    pal = json.load(f)
bg = pal["special"]["background"]
fg = pal["special"]["foreground"]
cands = [pal["colors"][f"color{i}"] for i in (*range(1, 7), *range(9, 15))]
MIN = 4.5

def rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]

def lum(c):
    lin = [v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]

def contrast(a, b):
    la, lb = sorted((lum(a), lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)

def hexc(c):
    return "#" + "".join(f"{round(v * 255):02x}" for v in c)

bgc = rgb(bg)
pill = [b + (f - b) * 0.08 for b, f in zip(bgc, rgb(fg))]

def score(c):
    return min(contrast(c, bgc), contrast(c, pill))

best = max(cands, key=lambda h: score(rgb(h)))
acc = rgb(best)
if score(acc) < MIN:
    # el más saturado conserva mejor el "color" de la paleta al aclararlo
    acc = rgb(max(cands, key=lambda h: colorsys.rgb_to_hls(*rgb(h))[2]))
    # fondo oscuro -> mezclar hacia blanco; fondo claro -> hacia negro
    target = 1.0 if contrast([1, 1, 1], bgc) >= contrast([0, 0, 0], bgc) else 0.0
    base = acc
    for step in range(1, 101):
        t = step / 100
        acc = rgb(hexc([v + (target - v) * t for v in base]))  # redondeado, como se escribe
        if score(acc) >= MIN:
            break

with open(out, "w") as f:
    f.write("/* Generado por ~/.config/scripts/wal-accent.sh: acento con contraste >= 4.5:1\n"
            f"   sobre el fondo {bg} y la píldora ({score(acc):.2f}:1 el peor). No editar. */\n")
    f.write(f"@define-color accent {hexc(acc)};\n")
EOF
