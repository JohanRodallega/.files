#!/bin/bash
# Esquema de color de KDE/Qt a partir de la paleta de pywal (Dolphin, Ajustes, popups de Plasma...).
# Genera ~/.local/share/color-schemes/Pywal{A,B}.colors y lo aplica con plasma-apply-colorscheme.
# Lo llaman reload-theme.sh (tras wal-accent.sh) e install.sh.
#
# Por qué un script y no una plantilla de pywal: los colores derivados (fondos alternos, texto
# inactivo, selección, negativo/positivo) deben mantener contraste WCAG con fondos que cambian
# con cada wallpaper; las plantillas solo admiten modificadores fijos.
#
# Por qué dos nombres (PywalA/PywalB): plasma-apply-colorscheme no hace nada si el esquema
# activo ya tiene ese nombre, aunque el archivo haya cambiado. Se escribe el que NO está activo
# y se aplica ese, alternando.
#
# Ojo: ~/.config/kdeglobals es compartido con la sesión de Plasma: el esquema también se ve allí.
# Volver al esquema anterior: plasma-apply-colorscheme <Nombre> (p. ej. SweetMars o BreezeDark).

COLORS="$HOME/.cache/wal/colors.json"
ACCENT_CSS="$HOME/.cache/wal/colors-waybar-accent.css"
DIR="$HOME/.local/share/color-schemes"

[[ -f "$COLORS" ]] || { echo "wal-kde: falta $COLORS" >&2; exit 1; }

# Evita que dos cambios de wallpaper seguidos se pisen (reload-theme.sh lo lanza en segundo plano)
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/wal-kde.lock"
flock 9

actual="$(kreadconfig6 --file kdeglobals --group General --key ColorScheme 2>/dev/null)"
if [[ "$actual" == "PywalA" ]]; then nuevo="PywalB"; else nuevo="PywalA"; fi

mkdir -p "$DIR"
python3 -I - "$COLORS" "$ACCENT_CSS" "$DIR/$nuevo.colors" "$nuevo" <<'EOF' || exit 1
import colorsys, json, os, re, sys

src, accent_css, out, name = sys.argv[1:5]
with open(src) as f:
    pal = json.load(f)
bg_hex = pal["special"]["background"]
fg_hex = pal["special"]["foreground"]

def rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]

def rnd(c):  # redondeado a 8 bits, como se escribe
    return [round(min(max(v, 0), 1) * 255) / 255 for v in c]

def lum(c):
    lin = [v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]

def contrast(a, b):
    la, lb = sorted((lum(a), lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)

def mix(a, b, t):
    return rnd([x + (y - x) * t for x, y in zip(a, b)])

def ensure(c, others, minimo=4.5):
    """Aclara u oscurece c (hacia el extremo que más contrasta con others[0])
    hasta tener contraste >= minimo con todos los colores de others."""
    c = rnd(c)
    peor = lambda x: min(contrast(x, o) for o in others)
    if peor(c) >= minimo:
        return c
    target = [1.0] * 3 if contrast([1] * 3, others[0]) >= contrast([0] * 3, others[0]) else [0.0] * 3
    for step in range(1, 101):
        x = mix(c, target, step / 100)
        if peor(x) >= minimo:
            return x
    return x

def kde(c):
    return ",".join(str(round(v * 255)) for v in c)

bg, fg = rgb(bg_hex), rgb(fg_hex)

# Fondos: el de pywal y mezclas con el texto (como Breeze: vista < ventana < botón/cabecera)
view = rnd(bg)
view_alt = mix(bg, fg, 0.035)
window = mix(bg, fg, 0.06)
window_alt = mix(bg, fg, 0.09)
button = mix(bg, fg, 0.11)
fondos = [view, view_alt, window, window_alt, button]

fg_normal = ensure(fg, fondos, 7.0)
fg_inactive = ensure(mix(fg, bg, 0.35), fondos, 4.5)

# Acento: el mismo que la barra (wal-accent.sh), ajustado para >= 4.5:1 sobre todos los fondos
acc = None
try:
    with open(accent_css) as f:
        m = re.search(r"@define-color\s+accent\s+(#[0-9a-fA-F]{6})", f.read())
        acc = rgb(m.group(1)) if m else None
except OSError:
    pass
if acc is None:
    acc = rgb(pal["colors"]["color4"])
accent = ensure(acc, fondos, 4.5)

h, l, s = colorsys.rgb_to_hls(*accent)
visited = ensure(colorsys.hls_to_rgb((h + 0.8) % 1, l, s), fondos, 4.5)  # acento girado hacia violeta

# Estados (negativo, neutral, positivo): tonos de Breeze, ajustados al fondo
negative_b = rgb("#da4453")
neutral_b = rgb("#f67400")
positive_b = rgb("#27ae60")
negative, neutral, positive = (ensure(c, fondos, 4.5) for c in (negative_b, neutral_b, positive_b))

# Selección: fondo = acento; texto = el que más contraste (con fondo oscuro, el propio
# background, que ya tiene >= 4.5:1 con el acento). La alternativa (selección en ventana
# inactiva) es el acento desaturado, manteniendo el contraste con el texto.
sel_bg = accent
sel_fg = next((c for c in (view, fg_normal) if contrast(c, sel_bg) >= 4.5), None)
if sel_fg is None:  # ninguno de la paleta llega: el que más se acerque, llevado a blanco o negro
    sel_fg = ensure(max((view, fg_normal), key=lambda c: contrast(c, sel_bg)), [sel_bg], 4.5)
sel_alt = ensure(colorsys.hls_to_rgb(h, l, s * 0.45), [sel_fg], 4.5)
sel_bgs = [sel_bg, sel_alt]
sel_inactive = ensure(mix(sel_fg, sel_bg, 0.3), sel_bgs, 4.5)
sel_neg, sel_neu, sel_pos = (ensure(c, sel_bgs, 4.5) for c in (negative_b, neutral_b, positive_b))

# Fondo alterno de botón (Breeze: acento oscuro): acento hundido en el fondo con texto legible
t = 0.6
button_alt = mix(accent, bg, t)
while contrast(fg_normal, button_alt) < 4.5 and t < 1:
    t += 0.02
    button_alt = mix(accent, bg, t)

def grupo(nombre, bg_n, bg_a, extra=None):
    d = {
        "BackgroundAlternate": bg_a, "BackgroundNormal": bg_n,
        "DecorationFocus": accent, "DecorationHover": accent,
        "ForegroundActive": accent, "ForegroundInactive": fg_inactive,
        "ForegroundLink": accent, "ForegroundNegative": negative,
        "ForegroundNeutral": neutral, "ForegroundNormal": fg_normal,
        "ForegroundPositive": positive, "ForegroundVisited": visited,
    }
    d.update(extra or {})
    return f"[{nombre}]\n" + "".join(f"{k}={kde(v)}\n" for k, v in sorted(d.items())) + "\n"

texto = f"""# Generado por ~/.config/scripts/wal-kde.sh desde la paleta de pywal ({os.path.basename(pal.get("wallpaper", ""))}).
# No editar: se sobrescribe con cada cambio de wallpaper.

[ColorEffects:Disabled]
Color=56,56,56
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=true
Color=112,111,110
ColorAmount=0.025
ColorEffect=2
ContrastAmount=0.1
ContrastEffect=2
Enable=false
IntensityAmount=0
IntensityEffect=0

"""
texto += grupo("Colors:Button", button, button_alt)
texto += grupo("Colors:Complementary", window, window_alt)
texto += grupo("Colors:Header", button, window)
texto += grupo("Colors:Header][Inactive", window, button)
texto += grupo("Colors:Selection", sel_bg, sel_alt, {
    "ForegroundActive": sel_fg, "ForegroundInactive": sel_inactive,
    "ForegroundLink": sel_fg, "ForegroundNegative": sel_neg,
    "ForegroundNeutral": sel_neu, "ForegroundNormal": sel_fg,
    "ForegroundPositive": sel_pos, "ForegroundVisited": sel_fg,
})
texto += grupo("Colors:Tooltip", button, window)
texto += grupo("Colors:View", view, view_alt)
texto += grupo("Colors:Window", window, window_alt)
texto += f"""[General]
ColorScheme={name}
Name=Pywal ({name[-1]})
shadeSortColumn=true

[KDE]
contrast=4

[WM]
activeBackground={kde(button)}
activeBlend={kde(fg_normal)}
activeForeground={kde(fg_normal)}
inactiveBackground={kde(window)}
inactiveBlend={kde(fg_inactive)}
inactiveForeground={kde(fg_inactive)}
"""

tmp = out + ".tmp"
with open(tmp, "w") as f:
    f.write(texto)
os.replace(tmp, out)
EOF

# Sin Plasma instalado solo se deja el archivo generado
command -v plasma-apply-colorscheme >/dev/null || exit 0

# Un AccentColor fijado en kdeglobals (acento personalizado de Ajustes) se impone sobre los
# colores del esquema: se quita para que mande el acento de pywal.
if [[ -n "$(kreadconfig6 --file kdeglobals --group General --key AccentColor 2>/dev/null)" ]]; then
	kwriteconfig6 --file kdeglobals --group General --key AccentColor --delete
fi

# Escribe kdeglobals y avisa por D-Bus: las apps Qt/KDE abiertas cambian en vivo
plasma-apply-colorscheme "$nuevo" >/dev/null
